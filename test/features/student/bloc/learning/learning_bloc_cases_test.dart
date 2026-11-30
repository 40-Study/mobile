import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/course/data/models/enrollment_model.dart';
import 'package:study/features/student/bloc/learning/learning_bloc.dart';
import 'package:study/features/student/bloc/learning/learning_event.dart';
import 'package:study/features/student/bloc/learning/learning_state.dart';
import 'package:study/features/student/repository/student_repository.dart';

class _Repo extends Mock implements StudentRepository {}

EnrollmentModel _e(String id, double progress, {String title = ''}) =>
    EnrollmentModel(
      id: id,
      courseId: 'c-$id',
      progressPercentage: progress,
      course: CourseModel(
        id: 'c-$id',
        title: title.isEmpty ? 'Khoá $id' : title,
      ),
    );

void main() {
  group('LearningBloc', () {
    late _Repo repo;
    final list = [
      _e('zero', 0),
      _e('mid', 50, title: 'Toán Đại Số'),
      _e('almost', 99.9),
      _e('done', 100),
      _e('over', 120),
    ];
    const courses = [CourseModel(id: 'r1', title: 'Gợi ý')];

    setUp(() {
      repo = _Repo();
      when(
        () => repo.getActiveEnrollments(),
      ).thenAnswer((_) async => Result.success(list));
      when(
        () => repo.getAllCourses(),
      ).thenAnswer((_) async => const Result.success(courses));
    });

    test('initial state should be LearningInitial', () {
      expect(LearningBloc(repo).state, const LearningInitial());
    });

    blocTest<LearningBloc, LearningState>(
      'should emit in-progress then success with enrollments + courses',
      build: () => LearningBloc(repo),
      act: (b) => b.add(const LearningStarted()),
      expect: () => [
        const LearningInProgress(),
        LearningSuccess(enrollments: list, recommendedCourses: courses),
      ],
    );

    blocTest<LearningBloc, LearningState>(
      'should fall back to empty recommendations when courses fail',
      build: () {
        when(
          () => repo.getAllCourses(),
        ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
        return LearningBloc(repo);
      },
      act: (b) => b.add(const LearningStarted()),
      expect: () => [
        const LearningInProgress(),
        LearningSuccess(enrollments: list),
      ],
    );

    blocTest<LearningBloc, LearningState>(
      'should emit failure with server message when enrollments fail',
      build: () {
        when(() => repo.getActiveEnrollments()).thenAnswer(
          (_) async => const Result.failure(ServerFailure(message: 'Lỗi 500')),
        );
        return LearningBloc(repo);
      },
      act: (b) => b.add(const LearningStarted()),
      expect: () => [
        const LearningInProgress(),
        const LearningFailure('Lỗi 500'),
      ],
    );

    blocTest<LearningBloc, LearningState>(
      'should keep filter and search after refresh',
      build: () => LearningBloc(repo),
      seed: () => LearningSuccess(
        enrollments: list,
        filter: EnrollmentFilter.completed,
        searchQuery: 'x',
      ),
      act: (b) => b.add(const LearningRefreshed()),
      expect: () => [
        LearningSuccess(
          enrollments: list,
          recommendedCourses: courses,
          filter: EnrollmentFilter.completed,
          searchQuery: 'x',
        ),
      ],
    );

    blocTest<LearningBloc, LearningState>(
      'should ignore filter/search before data is loaded',
      build: () => LearningBloc(repo),
      act: (b) => b
        ..add(const LearningFilterChanged(EnrollmentFilter.completed))
        ..add(const LearningSearchChanged('a')),
      expect: () => <LearningState>[],
    );

    for (final (filter, ids) in [
      (EnrollmentFilter.all, ['zero', 'mid', 'almost', 'done', 'over']),
      (EnrollmentFilter.inProgress, ['mid', 'almost']),
      (EnrollmentFilter.completed, ['done', 'over']),
      (EnrollmentFilter.upcoming, ['zero']),
    ]) {
      test('filteredEnrollments should handle boundaries for $filter', () {
        final state = LearningSuccess(enrollments: list, filter: filter);
        expect(state.filteredEnrollments.map((e) => e.id), ids);
      });
    }

    test(
      'filteredEnrollments should search case-insensitive with diacritics',
      () {
        final state = LearningSuccess(
          enrollments: list,
          searchQuery: 'TOÁN đại',
        );
        expect(state.filteredEnrollments.map((e) => e.id), ['mid']);
        expect(
          LearningSuccess(
            enrollments: list,
            searchQuery: 'không có',
          ).filteredEnrollments,
          isEmpty,
        );
      },
    );

    test('filteredEnrollments should handle 0 and 1000 enrollments', () {
      expect(const LearningSuccess().filteredEnrollments, isEmpty);
      final many = [for (var i = 0; i < 1000; i++) _e('$i', i % 101)];
      final completed = LearningSuccess(
        enrollments: many,
        filter: EnrollmentFilter.completed,
      ).filteredEnrollments;
      expect(completed.every((e) => e.progressPercentage >= 100), isTrue);
      expect(completed, hasLength(9));
    });

    group('Concurrent refresh', () {
      Future<void> pumpEvents() => Future<void>.delayed(Duration.zero);

      test('should ignore slow failed refresh after newer success', () async {
        final bloc = LearningBloc(repo);
        addTearDown(bloc.close);
        bloc.add(const LearningStarted());
        await bloc.stream.firstWhere((s) => s is LearningSuccess);
        final slow = Completer<ApiResult<List<EnrollmentModel>>>();
        final fresh = [_e('new', 10)];
        var calls = 0;
        when(() => repo.getActiveEnrollments()).thenAnswer(
          (_) =>
              ++calls == 1 ? slow.future : Future.value(Result.success(fresh)),
        );
        bloc.add(const LearningRefreshed()); // A (chậm)
        await pumpEvents();
        bloc.add(const LearningRefreshed()); // B (thành công)
        await bloc.stream.firstWhere(
          (s) => s is LearningSuccess && s.enrollments == fresh,
        );
        slow.complete(const Result.failure(NetworkFailure()));
        await pumpEvents();
        final state = bloc.state as LearningSuccess;
        expect(state.enrollments, fresh);
        expect(state.refreshFailed, isFalse);
      });

      test('should keep filter changed while refresh fails', () async {
        final bloc = LearningBloc(repo);
        addTearDown(bloc.close);
        bloc.add(const LearningStarted());
        await bloc.stream.firstWhere((s) => s is LearningSuccess);
        final slow = Completer<ApiResult<List<EnrollmentModel>>>();
        when(() => repo.getActiveEnrollments()).thenAnswer((_) => slow.future);
        bloc.add(const LearningRefreshed());
        await pumpEvents();
        bloc.add(const LearningFilterChanged(EnrollmentFilter.completed));
        await pumpEvents();
        slow.complete(const Result.failure(NetworkFailure()));
        await bloc.stream.firstWhere(
          (s) => s is LearningSuccess && s.refreshFailed,
        );
        final state = bloc.state as LearningSuccess;
        expect(state.filter, EnrollmentFilter.completed);
        expect(state.enrollments, list);
      });
    });
  });
}
