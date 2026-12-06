import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/courses/teacher_courses_cubit.dart';
import 'package:study/features/teacher/repository/teacher_course_repository.dart';

class _Courses extends Mock implements TeacherCourseRepository {}

TeacherCoursePage _page(String title, {int total = 1}) => TeacherCoursePage([
  {'id': title, 'title': title},
], total);

void main() {
  late _Courses courses;

  setUp(() => courses = _Courses());

  void stub(
    Future<ApiResult<TeacherCoursePage>> Function(Invocation call) answer,
  ) => when(
    () => courses.myCourses(
      status: any(named: 'status'),
      keyword: any(named: 'keyword'),
      page: any(named: 'page'),
    ),
  ).thenAnswer(answer);

  test('load uses empty filters and page 1', () async {
    stub((_) async => Result.success(_page('A')));
    final cubit = TeacherCoursesCubit(courses: courses);
    await cubit.load();
    verify(() => courses.myCourses(status: '', keyword: '', page: 1)).called(1);
    expect(cubit.state.load.data?.items.single['title'], 'A');
    expect(cubit.state.filtered, isFalse);
    await cubit.close();
  });

  test(
    'stale response of the previous filter never overwrites the new one',
    () async {
      final all = Completer<ApiResult<TeacherCoursePage>>();
      final drafts = Completer<ApiResult<TeacherCoursePage>>();
      stub(
        (call) => call.namedArguments[#status] == 'draft'
            ? drafts.future
            : all.future,
      );
      final cubit = TeacherCoursesCubit(courses: courses);
      final first = cubit.load();
      final second = cubit.setStatus('draft');
      expect(cubit.state.status, 'draft');
      expect(cubit.state.filtered, isTrue);
      // Bộ lọc mới về trước, bộ lọc cũ về muộn
      drafts.complete(Result.success(_page('Nháp')));
      await second;
      all.complete(Result.success(_page('Tất cả')));
      await first;
      expect(cubit.state.load.data?.items.single['title'], 'Nháp');
      expect(cubit.state.load.status, TeacherLoadStatus.success);
      await cubit.close();
    },
  );

  test('changing filter keeps the old list while loading', () async {
    final next = Completer<ApiResult<TeacherCoursePage>>();
    var calls = 0;
    stub(
      (_) =>
          calls++ == 0 ? Future.value(Result.success(_page('A'))) : next.future,
    );
    final cubit = TeacherCoursesCubit(courses: courses);
    await cubit.load();
    final pending = cubit.search('  java  ');
    expect(cubit.state.keyword, 'java');
    expect(cubit.state.load.isRefreshing, isTrue);
    expect(cubit.state.load.data?.items.single['title'], 'A');
    next.complete(Result.success(_page('Java')));
    await pending;
    expect(cubit.state.load.data?.items.single['title'], 'Java');
    await cubit.close();
  });

  test(
    'paging moves within bounds and filter change resets to page 1',
    () async {
      stub((_) async => Result.success(_page('A', total: 45)));
      final cubit = TeacherCoursesCubit(courses: courses);
      await cubit.load();
      expect(cubit.state.pageCount, 3);
      expect(cubit.state.hasPrevious, isFalse);
      await cubit.previousPage();
      expect(cubit.state.page, 1);
      await cubit.nextPage();
      await cubit.nextPage();
      expect(cubit.state.page, 3);
      expect(cubit.state.hasNext, isFalse);
      await cubit.nextPage();
      expect(cubit.state.page, 3);
      verify(
        () => courses.myCourses(status: '', keyword: '', page: 3),
      ).called(1);
      await cubit.setStatus('published');
      expect(cubit.state.page, 1);
      verify(
        () => courses.myCourses(status: 'published', keyword: '', page: 1),
      ).called(1);
      await cubit.clearFilters();
      expect(cubit.state.status, '');
      expect(cubit.state.keyword, '');
      await cubit.close();
    },
  );

  test('a failed refresh keeps data and exposes the failure', () async {
    var calls = 0;
    stub(
      (_) async => calls++ == 0
          ? Result.success(_page('A'))
          : const Result.failure(NetworkFailure()),
    );
    final cubit = TeacherCoursesCubit(courses: courses);
    await cubit.load();
    await cubit.refresh();
    expect(cubit.state.load.status, TeacherLoadStatus.failure);
    expect(cubit.state.load.failure, const NetworkFailure());
    expect(cubit.state.load.data?.items.single['title'], 'A');
    await cubit.close();
  });

  test('response arriving after close is ignored', () async {
    final pending = Completer<ApiResult<TeacherCoursePage>>();
    stub((_) => pending.future);
    final cubit = TeacherCoursesCubit(courses: courses);
    final load = cubit.load();
    await cubit.close();
    pending.complete(Result.success(_page('A')));
    await load;
    expect(cubit.state.load.hasData, isFalse);
  });
}
