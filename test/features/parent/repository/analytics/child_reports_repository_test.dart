import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/data/ai_report/child_ai_report_api.dart';
import 'package:study/features/parent/data/ai_report/child_ai_report_models.dart';
import 'package:study/features/parent/data/analytics/child_focus_api.dart';
import 'package:study/features/parent/data/analytics/child_report_period.dart';
import 'package:study/features/parent/repository/ai_report/child_ai_report_repository.dart';
import 'package:study/features/parent/repository/analytics/child_focus_repository.dart';

import '../../../../integration/student/support/student_it_harness.dart';

void main() {
  late FakeBackend backend;

  setUp(() => backend = FakeBackend());

  group('ChildFocusRepository', () {
    late ChildFocusRepository repo;
    setUp(() => repo = ChildFocusRepository(ChildFocusApi(fakeDio(backend))));

    test('should call focus route with period and parse series', () async {
      backend.reply(
        'GET',
        '/api/parent/children/:id/focus',
        200,
        ok({
          'period': 'month',
          'series': [
            {
              'bucket_start': '2026-11-10',
              'focus_score': 80.5,
              'study_minutes': 30,
            },
            {
              'bucket_start': '2026-11-03',
              'focus_score': null,
              'study_minutes': 0,
            },
            {'bucket_start': 'bad', 'focus_score': 10, 'study_minutes': 5},
          ],
        }),
      );

      final result = await repo.fetchFocus('c-1', ChildReportPeriod.month);

      final call = backend.callsTo('GET', '/api/parent/children/:id/focus');
      expect(call.single.uri.path, '/api/parent/children/c-1/focus');
      expect(call.single.queryParameters['period'], 'month');
      final series = result.valueOrNull!;
      expect(series.points.map((p) => p.bucketStart), [
        DateTime(2026, 11, 3),
        DateTime(2026, 11, 10),
      ]);
      expect(series.totalMinutes, 30);
      expect(series.averageFocus, 80.5);
      expect(series.isEmpty, isFalse);
    });

    test(
      'should be empty when all buckets have no minutes and score',
      () async {
        backend.reply(
          'GET',
          '/api/parent/children/:id/focus',
          200,
          ok({
            'period': 'week',
            'series': [
              {
                'bucket_start': '2026-11-03',
                'focus_score': null,
                'study_minutes': 0,
              },
            ],
          }),
        );

        final series = (await repo.fetchFocus(
          'c',
          ChildReportPeriod.week,
        )).valueOrNull!;

        expect(series.isEmpty, isTrue);
        expect(series.averageFocus, isNull);
      },
    );

    test('should map 403 not linked to ServerFailure with code', () async {
      backend.reply(
        'GET',
        '/api/parent/children/:id/focus',
        403,
        err('ERR_CHILD_NOT_LINKED'),
      );

      final result = await repo.fetchFocus('c', ChildReportPeriod.week);

      final f = result.errorOrNull! as ServerFailure;
      expect(f.statusCode, 403);
      expect(f.code, 'ERR_CHILD_NOT_LINKED');
    });

    test('should fail with UnknownFailure on malformed envelope', () async {
      backend.reply('GET', '/api/parent/children/:id/focus', 200, {'x': 1});

      final result = await repo.fetchFocus('c', ChildReportPeriod.week);

      expect(result.errorOrNull, isA<UnknownFailure>());
    });

    test('should map network error to NetworkFailure', () async {
      backend.failNetwork('GET', '/api/parent/children/:id/focus');

      final result = await repo.fetchFocus('c', ChildReportPeriod.week);

      expect(result.errorOrNull, isA<NetworkFailure>());
    });
  });

  group('ChildAiReportRepository', () {
    late ChildAiReportRepository repo;
    setUp(
      () => repo = ChildAiReportRepository(ChildAiReportApi(fakeDio(backend))),
    );

    test('should parse report fields and nullable metrics', () async {
      backend.reply(
        'GET',
        '/api/parent/children/:id/ai-report',
        200,
        ok({
          'summary': 'Tuần này con học đều.',
          'attendance': {'value': null, 'text': 'Chưa có buổi.'},
          'attitude': {'value': 75, 'text': 'Tốt'},
          'focus': {'value': 68.4, 'text': 'Khá'},
          'progress_vs_goal': {'value': 120, 'text': 'Vượt'},
          'risk_level': 'medium',
          'generated_at': '2026-11-30T03:00:00Z',
          'source': 'rule_based',
        }),
      );

      final result = await repo.fetchReport('c-2', ChildReportPeriod.week);

      final call = backend.callsTo('GET', '/api/parent/children/:id/ai-report');
      expect(call.single.queryParameters['period'], 'week');
      final r = result.valueOrNull!;
      expect(r.summary, 'Tuần này con học đều.');
      expect(r.attendance.value, isNull);
      expect(r.focus.value, 68.4);
      expect(r.risk, ChildReportRisk.medium);
      expect(r.generatedAt, DateTime.utc(2026, 11, 30, 3));
      expect(r.source, 'rule_based');
    });

    test('should map unknown risk and keep 503 as ServerFailure', () async {
      backend.reply(
        'GET',
        '/api/parent/children/:id/ai-report',
        503,
        err('SERVICE_UNAVAILABLE'),
      );

      final result = await repo.fetchReport('c', ChildReportPeriod.week);

      expect((result.errorOrNull! as ServerFailure).statusCode, 503);
      final parsed = ChildAiReport.parse({
        'risk_level': 'weird',
      }, ChildReportPeriod.week);
      expect(parsed.risk, ChildReportRisk.unknown);
      expect(parsed.generatedAt, isNull);
    });
  });
}
