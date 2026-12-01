import 'dart:async';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/attendance/student_attendance_cubit.dart';
import 'package:study/features/student/data/models/student_attendance.dart';
import 'package:study/features/student/repository/student_records_repository.dart';

class _Repository extends Mock implements StudentRecordsRepository {}

const _item = StudentAttendance(
  id: 'a',
  sessionId: 's',
  status: StudentAttendanceStatus.present,
);
StudentAttendancePage _page(
  int page, {
  int total = 21,
  List<StudentAttendance> items = const [_item],
}) =>
    StudentAttendancePage(items: items, page: page, pageSize: 20, total: total);
void main() {
  group('StudentAttendanceCubit', () {
    late _Repository repository;
    setUp(() => repository = _Repository());
    blocTest<StudentAttendanceCubit, StudentAttendanceState>(
      'should emit loading and populated success',
      build: () {
        when(
          () => repository.getMyAttendances(page: 1),
        ).thenAnswer((_) async => Result.success(_page(1)));
        return StudentAttendanceCubit(repository);
      },
      act: (c) => c.load(),
      expect: () => [
        const StudentAttendanceState(
          status: StudentAttendanceLoadStatus.loading,
        ),
        const StudentAttendanceState(
          status: StudentAttendanceLoadStatus.success,
          items: [_item],
          page: 1,
          hasMore: true,
        ),
      ],
    );
    blocTest<StudentAttendanceCubit, StudentAttendanceState>(
      'should store failure and retry empty success',
      build: () {
        var calls = 0;
        when(() => repository.getMyAttendances(page: 1)).thenAnswer(
          (_) async => ++calls == 1
              ? const Result.failure(UnauthorizedFailure())
              : Result.success(_page(1, total: 0, items: [])),
        );
        return StudentAttendanceCubit(repository);
      },
      act: (c) async {
        await c.load();
        await c.load();
      },
      expect: () => [
        const StudentAttendanceState(
          status: StudentAttendanceLoadStatus.loading,
        ),
        const StudentAttendanceState(
          status: StudentAttendanceLoadStatus.failure,
          failure: UnauthorizedFailure(),
        ),
        const StudentAttendanceState(
          status: StudentAttendanceLoadStatus.loading,
        ),
        const StudentAttendanceState(
          status: StudentAttendanceLoadStatus.success,
          page: 1,
        ),
      ],
    );
    test('should guard load more, deduplicate and stop at last page', () async {
      final next = Completer<ApiResult<StudentAttendancePage>>();
      when(
        () => repository.getMyAttendances(page: 1),
      ).thenAnswer((_) async => Result.success(_page(1)));
      when(
        () => repository.getMyAttendances(page: 2),
      ).thenAnswer((_) => next.future);
      final cubit = StudentAttendanceCubit(repository);
      addTearDown(cubit.close);
      await cubit.load();
      final pending = cubit.loadMore();
      await cubit.loadMore();
      verify(() => repository.getMyAttendances(page: 2)).called(1);
      next.complete(Result.success(_page(2)));
      await pending;
      expect(cubit.state.items, [_item]);
      expect(cubit.state.hasMore, isFalse);
      await cubit.loadMore();
      verifyNever(() => repository.getMyAttendances(page: 3));
    });
    test('should retain rows after page failure and retry same page', () async {
      when(
        () => repository.getMyAttendances(page: 1),
      ).thenAnswer((_) async => Result.success(_page(1)));
      when(
        () => repository.getMyAttendances(page: 2),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      final cubit = StudentAttendanceCubit(repository);
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.loadMore();
      expect(cubit.state.items, [_item]);
      expect(cubit.state.page, 1);
      expect(cubit.state.failure, isA<NetworkFailure>());
      when(
        () => repository.getMyAttendances(page: 2),
      ).thenAnswer((_) async => Result.success(_page(2)));
      await cubit.loadMore();
      expect(cubit.state.page, 2);
      expect(cubit.state.failure, isNull);
    });
    test('should discard stale pages and ignore results after close', () async {
      final next = Completer<ApiResult<StudentAttendancePage>>();
      when(
        () => repository.getMyAttendances(page: 1),
      ).thenAnswer((_) async => Result.success(_page(1)));
      when(
        () => repository.getMyAttendances(page: 2),
      ).thenAnswer((_) => next.future);
      final cubit = StudentAttendanceCubit(repository);
      await cubit.load();
      final old = cubit.loadMore();
      await cubit.load();
      next.complete(Result.success(_page(2)));
      await old;
      expect(cubit.state.page, 1);
      await cubit.close();
      final pending = Completer<ApiResult<StudentAttendancePage>>();
      when(
        () => repository.getMyAttendances(page: 1),
      ).thenAnswer((_) => pending.future);
      final closed = StudentAttendanceCubit(repository);
      final load = closed.load();
      await closed.close();
      pending.complete(Result.success(_page(1)));
      await load;
    });
  });
}
