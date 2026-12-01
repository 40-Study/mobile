import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/bloc/schedule/parent_timetable_cubit.dart';
import 'package:study/features/parent/bloc/schedule/parent_timetable_state.dart';
import 'package:study/features/parent/data/models/parent_timetable_entry.dart';
import 'package:study/features/parent/repository/parent_schedule_timetable_repository.dart';

class _Repo extends Mock implements ParentScheduleTimetableRepository {}

const _a = ParentChildTimetable(childId: 'a');
const _b = ParentChildTimetable(
  childId: 'b',
  access: ParentTimetableAccess.permissionDenied,
);

void main() {
  group('ParentTimetableCubit', () {
    late _Repo repo;

    setUp(() => repo = _Repo());

    test('initial state should be initial', () {
      expect(
        ParentTimetableCubit(repo).state.status,
        ParentTimetableStatus.initial,
      );
    });

    blocTest<ParentTimetableCubit, ParentTimetableState>(
      'load should emit success with every child timetable',
      setUp: () {
        when(
          () => repo.getTimetable('a'),
        ).thenAnswer((_) async => const ApiResult.success(_a));
        when(
          () => repo.getTimetable('b'),
        ).thenAnswer((_) async => const ApiResult.success(_b));
      },
      build: () => ParentTimetableCubit(repo),
      act: (c) => c.load(['a', 'b']),
      expect: () => const [
        ParentTimetableState(
          status: ParentTimetableStatus.loading,
          childIds: ['a', 'b'],
        ),
        ParentTimetableState(
          status: ParentTimetableStatus.success,
          childIds: ['a', 'b'],
          timetables: [_a, _b],
        ),
      ],
    );

    blocTest<ParentTimetableCubit, ParentTimetableState>(
      'load should emit failure when one child fails',
      setUp: () {
        when(
          () => repo.getTimetable('a'),
        ).thenAnswer((_) async => const ApiResult.success(_a));
        when(
          () => repo.getTimetable('b'),
        ).thenAnswer((_) async => const ApiResult.failure(NetworkFailure()));
      },
      build: () => ParentTimetableCubit(repo),
      act: (c) => c.load(['a', 'b']),
      skip: 1,
      expect: () => const [
        ParentTimetableState(
          status: ParentTimetableStatus.failure,
          childIds: ['a', 'b'],
          failure: NetworkFailure(),
        ),
      ],
    );

    blocTest<ParentTimetableCubit, ParentTimetableState>(
      'load should emit empty success without calling API for no child',
      build: () => ParentTimetableCubit(repo),
      act: (c) => c.load(const []),
      skip: 1,
      expect: () => const [
        ParentTimetableState(status: ParentTimetableStatus.success),
      ],
      verify: (_) => verifyNever(() => repo.getTimetable(any())),
    );

    test('load should drop stale response after child changed', () async {
      final slow = Completer<ApiResult<ParentChildTimetable>>();
      when(() => repo.getTimetable('a')).thenAnswer((_) => slow.future);
      when(
        () => repo.getTimetable('b'),
      ).thenAnswer((_) async => const ApiResult.success(_b));
      final cubit = ParentTimetableCubit(repo);

      final first = cubit.load(['a']);
      await cubit.load(['b']);
      slow.complete(const ApiResult.success(_a));
      await first;

      expect(cubit.state.childIds, ['b']);
      expect(cubit.state.timetables, [_b]);
      await cubit.close();
    });
  });
}
