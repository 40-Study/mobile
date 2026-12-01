import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/bloc/attendance/child_attendance_cubit.dart';
import 'package:study/features/parent/data/attendance/child_attendance_models.dart';
import 'package:study/features/parent/repository/attendance/child_attendance_repository.dart';

class _Repo extends Mock implements ChildAttendanceRepository {}

ChildAttendancePage _page(int page, List<String> ids, {int total = 30}) =>
    ChildAttendancePage(
      records: [
        for (final id in ids)
          ChildAttendanceRecord(id: id, status: ChildAttendanceStatus.present),
      ],
      stats: const ChildAttendanceStats(totalSessions: 30, presentCount: 30),
      total: total,
      page: page,
      pageSize: 20,
    );

void main() {
  group('ChildAttendanceCubit', () {
    late _Repo repo;

    setUp(() => repo = _Repo());

    test('should merge next page and stop when total reached', () async {
      when(
        () => repo.getAttendance('c1', page: 1),
      ).thenAnswer((_) async => Result.success(_page(1, ['a', 'b'])));
      when(
        () => repo.getAttendance('c1', page: 2),
      ).thenAnswer((_) async => Result.success(_page(2, ['b', 'c'], total: 3)));
      final cubit = ChildAttendanceCubit(repo, childId: 'c1');
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state.hasMore, isTrue);
      await cubit.loadMore();
      expect(cubit.state.records.map((r) => r.id), ['a', 'b', 'c']);
      expect(cubit.state.hasMore, isFalse);
      await cubit.loadMore();
      verify(() => repo.getAttendance('c1', page: 2)).called(1);
    });

    test('should keep records when loadMore fails', () async {
      when(
        () => repo.getAttendance('c1', page: 1),
      ).thenAnswer((_) async => Result.success(_page(1, ['a'])));
      when(
        () => repo.getAttendance('c1', page: 2),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      final cubit = ChildAttendanceCubit(repo, childId: 'c1');
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.loadMore();
      expect(cubit.state.status, ChildAttendanceLoadStatus.success);
      expect(cubit.state.records, hasLength(1));
      expect(cubit.state.failedOnLoadMore, isTrue);
      expect(cubit.state.failure, isA<NetworkFailure>());
    });

    test('should drop stale response from an older refresh', () async {
      final first = Completer<ApiResult<ChildAttendancePage>>();
      var calls = 0;
      when(() => repo.getAttendance('c1', page: 1)).thenAnswer(
        (_) => ++calls == 1
            ? first.future
            : Future.value(Result.success(_page(1, ['new']))),
      );
      final cubit = ChildAttendanceCubit(repo, childId: 'c1');
      addTearDown(cubit.close);
      final pending = cubit.load();
      await cubit.load();
      first.complete(Result.success(_page(1, ['old'])));
      await pending;
      expect(cubit.state.records.single.id, 'new');
    });
  });
}
