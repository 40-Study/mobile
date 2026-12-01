import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/bloc/ai_report/child_ai_report_cubit.dart';
import 'package:study/features/parent/bloc/ai_report/child_ai_report_state.dart';
import 'package:study/features/parent/data/ai_report/child_ai_report_models.dart';
import 'package:study/features/parent/data/analytics/child_report_period.dart';
import 'package:study/features/parent/repository/ai_report/child_ai_report_repository.dart';

class _MockRepo extends Mock implements ChildAiReportRepository {}

ChildAiReport _report(ChildReportPeriod p, String summary) =>
    ChildAiReport.parse({
      'summary': summary,
      'risk_level': 'low',
      'source': 'rule_based',
    }, p);

void main() {
  late _MockRepo repo;

  setUpAll(() => registerFallbackValue(ChildReportPeriod.week));
  setUp(() => repo = _MockRepo());

  group('ChildAiReportCubit', () {
    blocTest<ChildAiReportCubit, ChildAiReportState>(
      'should emit failure without report when first load fails',
      setUp: () => when(() => repo.fetchReport(any(), any())).thenAnswer(
        (_) async => const Result.failure(ServerFailure(statusCode: 503)),
      ),
      build: () => ChildAiReportCubit(repo, 'c'),
      act: (c) => c.load(),
      expect: () => const [
        ChildAiReportState(status: ChildAiReportStatus.loading),
        ChildAiReportState(
          status: ChildAiReportStatus.failure,
          failure: ServerFailure(statusCode: 503),
        ),
      ],
    );

    blocTest<ChildAiReportCubit, ChildAiReportState>(
      'should clear old report when period changes',
      setUp: () =>
          when(() => repo.fetchReport('c', ChildReportPeriod.month)).thenAnswer(
            (_) async => Result.success(_report(ChildReportPeriod.month, 'M')),
          ),
      build: () => ChildAiReportCubit(repo, 'c'),
      seed: () => ChildAiReportState(
        status: ChildAiReportStatus.success,
        report: _report(ChildReportPeriod.week, 'W'),
      ),
      act: (c) => c.periodChanged(ChildReportPeriod.month),
      expect: () => [
        const ChildAiReportState(
          status: ChildAiReportStatus.success,
          period: ChildReportPeriod.month,
        ),
        const ChildAiReportState(
          status: ChildAiReportStatus.loading,
          period: ChildReportPeriod.month,
        ),
        ChildAiReportState(
          status: ChildAiReportStatus.success,
          period: ChildReportPeriod.month,
          report: _report(ChildReportPeriod.month, 'M'),
        ),
      ],
    );

    test('should ignore refresh while a request is in flight', () async {
      final gate = Completer<ApiResult<ChildAiReport>>();
      when(() => repo.fetchReport(any(), any())).thenAnswer((_) => gate.future);
      final cubit = ChildAiReportCubit(repo, 'c');

      unawaited(cubit.load());
      unawaited(cubit.load());
      gate.complete(Result.success(_report(ChildReportPeriod.week, 'W')));
      await pumpEventQueue();

      verify(() => repo.fetchReport(any(), any())).called(1);
      expect(cubit.state.report?.summary, 'W');
      await cubit.close();
    });
    test('should drop stale week report after switching to month', () async {
      final week = Completer<ApiResult<ChildAiReport>>();
      when(
        () => repo.fetchReport('c', ChildReportPeriod.week),
      ).thenAnswer((_) => week.future);
      when(() => repo.fetchReport('c', ChildReportPeriod.month)).thenAnswer(
        (_) async => Result.success(_report(ChildReportPeriod.month, 'M')),
      );
      final cubit = ChildAiReportCubit(repo, 'c');

      unawaited(cubit.load());
      await cubit.periodChanged(ChildReportPeriod.month);
      week.complete(Result.success(_report(ChildReportPeriod.week, 'W')));
      await pumpEventQueue();

      expect(cubit.state.period, ChildReportPeriod.month);
      expect(cubit.state.report?.summary, 'M');
      expect(cubit.state.status, ChildAiReportStatus.success);
      await cubit.close();
    });

    test('should not emit after close', () async {
      final gate = Completer<ApiResult<ChildAiReport>>();
      when(() => repo.fetchReport(any(), any())).thenAnswer((_) => gate.future);
      final cubit = ChildAiReportCubit(repo, 'c');

      unawaited(cubit.load());
      await cubit.close();
      gate.complete(Result.success(_report(ChildReportPeriod.week, 'W')));
      await pumpEventQueue();

      expect(cubit.state.status, ChildAiReportStatus.loading);
      expect(cubit.state.report, isNull);
    });
  });
}
