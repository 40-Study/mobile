import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/bloc/analytics/child_focus_cubit.dart';
import 'package:study/features/parent/bloc/analytics/child_focus_state.dart';
import 'package:study/features/parent/data/analytics/child_focus_models.dart';
import 'package:study/features/parent/data/analytics/child_report_period.dart';
import 'package:study/features/parent/repository/analytics/child_focus_repository.dart';

class _MockRepo extends Mock implements ChildFocusRepository {}

ChildFocusSeries _series(ChildReportPeriod p, int minutes) => ChildFocusSeries(
  period: p,
  points: [
    ChildFocusPoint(
      bucketStart: DateTime(2026, 11, 1),
      focusScore: 70,
      studyMinutes: minutes,
    ),
  ],
);

void main() {
  late _MockRepo repo;

  setUpAll(() => registerFallbackValue(ChildReportPeriod.week));
  setUp(() => repo = _MockRepo());

  group('ChildFocusCubit', () {
    test('initial state should be week/initial', () {
      expect(ChildFocusCubit(repo, 'c').state, const ChildFocusState());
    });

    blocTest<ChildFocusCubit, ChildFocusState>(
      'should emit loading then success on load',
      setUp: () =>
          when(() => repo.fetchFocus('c', ChildReportPeriod.week)).thenAnswer(
            (_) async => Result.success(_series(ChildReportPeriod.week, 10)),
          ),
      build: () => ChildFocusCubit(repo, 'c'),
      act: (c) => c.load(),
      expect: () => [
        const ChildFocusState(status: ChildFocusStatus.loading),
        ChildFocusState(
          status: ChildFocusStatus.success,
          data: _series(ChildReportPeriod.week, 10),
        ),
      ],
    );

    blocTest<ChildFocusCubit, ChildFocusState>(
      'should keep old data and store failure when refresh fails',
      setUp: () => when(
        () => repo.fetchFocus(any(), any()),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure())),
      build: () => ChildFocusCubit(repo, 'c'),
      seed: () => ChildFocusState(
        status: ChildFocusStatus.success,
        data: _series(ChildReportPeriod.week, 10),
      ),
      act: (c) => c.load(),
      expect: () => [
        ChildFocusState(
          status: ChildFocusStatus.loading,
          data: _series(ChildReportPeriod.week, 10),
        ),
        ChildFocusState(
          status: ChildFocusStatus.failure,
          data: _series(ChildReportPeriod.week, 10),
          failure: const NetworkFailure(),
        ),
      ],
    );

    test('should ignore duplicate load while loading', () async {
      final gate = Completer<ApiResult<ChildFocusSeries>>();
      when(() => repo.fetchFocus(any(), any())).thenAnswer((_) => gate.future);
      final cubit = ChildFocusCubit(repo, 'c');

      unawaited(cubit.load());
      unawaited(cubit.load());
      gate.complete(Result.success(_series(ChildReportPeriod.week, 1)));
      await pumpEventQueue();

      verify(() => repo.fetchFocus(any(), any())).called(1);
      await cubit.close();
    });

    test('should drop stale week response after switching to month', () async {
      final week = Completer<ApiResult<ChildFocusSeries>>();
      when(
        () => repo.fetchFocus('c', ChildReportPeriod.week),
      ).thenAnswer((_) => week.future);
      when(() => repo.fetchFocus('c', ChildReportPeriod.month)).thenAnswer(
        (_) async => Result.success(_series(ChildReportPeriod.month, 99)),
      );
      final cubit = ChildFocusCubit(repo, 'c');

      unawaited(cubit.load());
      await cubit.periodChanged(ChildReportPeriod.month);
      week.complete(Result.success(_series(ChildReportPeriod.week, 1)));
      await pumpEventQueue();

      expect(cubit.state.period, ChildReportPeriod.month);
      expect(cubit.state.data, _series(ChildReportPeriod.month, 99));
      expect(cubit.state.status, ChildFocusStatus.success);
      await cubit.close();
    });

    test('should not emit after close', () async {
      final gate = Completer<ApiResult<ChildFocusSeries>>();
      when(() => repo.fetchFocus(any(), any())).thenAnswer((_) => gate.future);
      final cubit = ChildFocusCubit(repo, 'c');

      unawaited(cubit.load());
      await cubit.close();
      gate.complete(Result.success(_series(ChildReportPeriod.week, 1)));
      await pumpEventQueue();

      expect(cubit.state.status, ChildFocusStatus.loading);
    });
  });
}
