import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/parent/bloc/home/parent_home_state.dart';
import 'package:study/features/parent/data/models/models.dart';
import 'package:study/features/parent/presentation/children/child_detail_screen.dart';

import '../../../../support/screen_fixtures.dart';

const _an = UserModel(id: 'c1', email: 'an@example.com', fullName: 'Nguyễn An');

ParentAlertItem _overdue(String childId) => ParentAlertItem(
  type: ParentAlertType.overdue,
  childId: childId,
  targetId: 'hw-$childId',
  childName: '',
  subjectName: 'Toán',
  detail: '',
  metaText: '',
  tagLabel: '',
  overdueNotice: (title: 'Bài', dueDate: '2026-11-30'),
);

final _children = [
  FamilyScopeChild.sample(id: 'c1', name: 'An'),
  FamilyScopeChild.sample(id: 'c2', name: 'Bình'),
];

void main() {
  group('ChildDetailStats', () {
    test('should take single-child numbers when home shows that child', () {
      final stats = ChildDetailStats.fromHome(
        ParentHomeSuccess(
          children: _children,
          selectedChildId: 'c1',
          attendanceRate: 92,
          analytics: const ParentAnalyticsData(
            childId: 'c1',
            childName: 'An',
            averageScore: 8.1,
          ),
          analyticsStatus: HomeSectionStatus.success,
          alerts: [_overdue('c1')],
          alertsStatus: HomeSectionStatus.success,
        ),
        'c1',
      );
      expect(stats?.attendanceRate, 92);
      expect(stats?.averageScore, 8.1);
      expect(stats?.overdueCount, 1);
    });

    test('should not reuse another child numbers', () {
      final stats = ChildDetailStats.fromHome(
        ParentHomeSuccess(
          children: _children,
          selectedChildId: 'c2',
          attendanceRate: 50,
          alerts: [_overdue('c2')],
          alertsStatus: HomeSectionStatus.success,
        ),
        'c1',
      );
      expect(stats, isNull);
    });

    test('should count per-child overdue in all-children mode', () {
      final stats = ChildDetailStats.fromHome(
        ParentHomeSuccess(
          children: _children,
          selectedChildId: null,
          analyticsList: const [
            ParentAnalyticsData(
              childId: 'c1',
              childName: 'An',
              averageScore: 7,
            ),
          ],
          analyticsStatus: HomeSectionStatus.success,
          alerts: [_overdue('c1'), _overdue('c2'), _overdue('c2')],
          alertsStatus: HomeSectionStatus.success,
        ),
        'c1',
      );
      expect(stats?.attendanceRate, isNull);
      expect(stats?.averageScore, 7);
      expect(stats?.overdueCount, 1);
    });
  });

  group('ChildDetailScreen', () {
    setUp(setUpScreenFixtures);
    tearDown(() => GetIt.instance.reset());

    testWidgets('should show summary block with available stats', (
      tester,
    ) async {
      await pumpScreenFixture(
        tester,
        const ChildDetailScreen(
          child: _an,
          stats: ChildDetailStats(attendanceRate: 92, overdueCount: 2),
        ),
      );
      expect(find.byKey(const Key('parent_summary_block')), findsOneWidget);
      expect(find.text('92%'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.byKey(const Key('child_detail_stat_score')), findsNothing);
    });

    for (final width in [360.0, 390.0]) {
      testWidgets('should not overflow at ${width.toInt()}px x2', (
        tester,
      ) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await pumpScreenFixture(
          tester,
          const ChildDetailScreen(
            child: _an,
            stats: ChildDetailStats(
              attendanceRate: 92,
              averageScore: 8.1,
              overdueCount: 1,
            ),
          ),
          size: Size(width, 800),
        );
        expect(tester.takeException(), isNull);
      });
    }
  });
}
