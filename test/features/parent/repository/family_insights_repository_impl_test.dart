import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/data/models/models.dart';
import 'package:study/features/parent/repository/family_insights_repository_impl.dart';

import '../support/fake_parent_api.dart';

Map<String, Object?> _insights({
  Object? avg = 80,
  int overdue = 0,
  Object? attendance = 90,
  String avgTrend = 'flat',
}) => {
  'period': 'week',
  'metrics': {
    'average_score': {'value': avg, 'previous': 80, 'trend': avgTrend},
    'submitted_count': {'value': 3},
    'overdue_count': {'value': overdue},
    'attendance_rate': {'value': attendance, 'previous': 90, 'trend': 'flat'},
  },
  'notes': const ['Ghi chú'],
};

FakeReply _children() => ok([
  {'id': 'a', 'username': 'a', 'full_name': 'An'},
  {'id': 'b', 'username': 'b', 'full_name': 'Bình'},
]);

void main() {
  group('FamilyInsightsRepositoryImpl', () {
    Future<List<FamilyInsightItem>> items(
      FamilyInsightsRepositoryImpl r,
    ) async => (await r.getInsights()).valueOrNull!;

    FamilyInsightsRepositoryImpl repoWith(
      FakeReply Function(RequestOptions o) handler,
    ) => FamilyInsightsRepositoryImpl(
      apiClient: fakeParentApi(FakeParentAdapter(handler)),
      enablePreviewFallback: false,
    );

    test(
      'getInsights should return empty list when preview disabled',
      () async {
        final repo = FamilyInsightsRepositoryImpl(enablePreviewFallback: false);
        expect(await items(repo), isEmpty);
      },
    );

    test('getInsights should return preview samples only in dev', () async {
      final repo = FamilyInsightsRepositoryImpl(enablePreviewFallback: true);
      final list = await items(repo);
      expect(list, isNotEmpty);
      expect(list.every((i) => i.isPreview), isTrue);
    });

    test(
      'getInsights should not return samples in QA/prod with no child',
      () async {
        final repo = repoWith((_) => ok(const <Object>[]));
        expect(await items(repo), isEmpty);
      },
    );

    test('getInsights should expose 4 web metrics per child card', () async {
      final repo = repoWith((o) {
        if (o.path == '/api/me/children') {
          return ok([
            {'id': 'a', 'username': 'a', 'full_name': 'An'},
          ]);
        }
        if (o.path.endsWith('/overview')) return error(500, 'X');
        return ok(_insights(avg: null, overdue: 1, attendance: 75.5));
      });

      final item = (await items(repo)).single;

      expect(item.childName, 'An');
      expect(item.metrics.map((m) => m.kind), [
        InsightMetricKind.averageScore,
        InsightMetricKind.submittedCount,
        InsightMetricKind.overdueCount,
        InsightMetricKind.attendanceRate,
      ]);
      expect(item.metrics[0].value, '—');
      expect(item.metrics[0].denied, isFalse);
      expect(item.metrics[1].value, '3');
      expect(item.metrics[2].value, '1');
      expect(item.metrics[3].value, '75.5%');
    });

    test('getInsights should skip child returning 403', () async {
      final repo = repoWith((o) {
        if (o.path == '/api/me/children') return _children();
        if (o.path.endsWith('/overview')) return ok({});
        if (o.path.contains('/b/')) return error(403, 'ERR_CHILD_NOT_LINKED');
        return ok(_insights());
      });

      expect((await items(repo)).map((i) => i.childId), ['a']);
    });

    test('getInsights should return ServerFailure on 500', () async {
      final repo = repoWith((o) {
        if (o.path == '/api/me/children') return _children();
        if (o.path.endsWith('/overview')) return ok({});
        return error(500, 'ERR_INTERNAL');
      });

      final failure = (await repo.getInsights()).errorOrNull;
      expect(failure, isA<ServerFailure>());
    });

    test('getInsights should return UnauthorizedFailure on 401', () async {
      final repo = repoWith((_) => error(401, 'ERR_UNAUTHORIZED'));
      expect(
        (await repo.getInsights()).errorOrNull,
        isA<UnauthorizedFailure>(),
      );
    });

    test(
      'getInsights should return NetworkFailure on connection error',
      () async {
        final adapter = FakeParentAdapter(
          (o) => throw DioException(
            requestOptions: o,
            type: DioExceptionType.connectionError,
          ),
        );
        final repo = FamilyInsightsRepositoryImpl(
          apiClient: fakeParentApi(adapter),
          enablePreviewFallback: false,
        );
        expect((await repo.getInsights()).errorOrNull, isA<NetworkFailure>());
      },
    );

    test(
      'getInsights should mark metrics denied by overview permissions',
      () async {
        final repo = repoWith((o) {
          if (o.path == '/api/me/children') {
            return ok([
              {'id': 'a', 'username': 'a', 'full_name': 'An'},
            ]);
          }
          if (o.path.endsWith('/overview')) {
            return ok({'can_view_grades': false, 'can_view_attendance': false});
          }
          return ok(_insights(avg: null, attendance: null, overdue: 1));
        });

        final item = (await items(repo)).single;
        expect(item.metrics[0].denied, isTrue);
        expect(item.metrics[3].denied, isTrue);
        expect(item.metrics[1].denied, isFalse);
      },
    );
  });

  group('FamilyInsightsRepositoryImpl.toInboxItem category', () {
    final child = FamilyScopeChild.sample(id: 'a', name: 'An');
    ParentChildInsightsModel model(Map<String, Object?> json) =>
        ParentChildInsightsModel.fromJson('a', json);

    test('should not flag attention only because nothing was submitted', () {
      final item = FamilyInsightsRepositoryImpl.toInboxItem(
        child,
        model({
          'period': 'week',
          'metrics': {
            'average_score': {'value': 80, 'trend': 'flat'},
            'submitted_count': {'value': 0},
            'overdue_count': {'value': 0},
            'attendance_rate': {'value': 95, 'trend': 'flat'},
          },
        }),
      );
      expect(item.category, isNot(FamilyInsightCategory.attention));
    });

    for (final (name, json) in [
      ('overdue', _insights(overdue: 2)),
      ('low attendance', _insights(attendance: 70)),
      ('score down', _insights(avgTrend: 'down')),
    ]) {
      test('should flag attention for $name', () {
        expect(
          FamilyInsightsRepositoryImpl.toInboxItem(child, model(json)).category,
          FamilyInsightCategory.attention,
        );
      });
    }
  });
}
