import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_cubit.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/presentation/absence/child_absence_screen.dart';
import 'package:study/features/parent/presentation/attendance/child_attendance_screen.dart';
import 'package:study/features/parent/presentation/learning/progress/parent_progress_screen.dart';
import 'package:study/features/parent/presentation/insights/parent_insights_screen.dart';
import 'package:study/features/parent/presentation/insights/open_parent_insights.dart';
import 'package:study/features/parent/presentation/insights/tabs/insights_scores_tab.dart';
import 'package:study/features/parent/repository/absence/child_absence_repository.dart';
import 'package:study/features/parent/repository/attendance/child_attendance_repository.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';
import 'package:study/features/student/data/models/notification_destination.dart';
import 'package:study/features/student/presentation/notification/notification_navigation.dart';

const _a = '6a1f0c3e-2b4d-4e5f-8a9b-0c1d2e3f4a5b';
const _b = '7b2e1d4f-3c5a-4f6b-9a0c-1d2e3f4a5b6c';

// Mọi lời gọi repo treo ở trạng thái tải: test chỉ kiểm tra màn được mở
class _PendingRepo
    implements
        ChildAbsenceRepository,
        ChildAttendanceRepository,
        ParentLearningRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => Completer<Never>().future;
}

void main() {
  group('openNotificationDestination (parent)', _tests);
}

void _tests() {
  late ParentChildScopeCubit scope;

  setUp(() {
    final repo = _PendingRepo();
    diContainer
      ..registerSingleton<ChildAbsenceRepository>(repo)
      ..registerSingleton<ChildAttendanceRepository>(repo)
      ..registerSingleton<ParentLearningRepository>(repo);
    scope = ParentChildScopeCubit()
      ..childrenLoaded([
        FamilyScopeChild.sample(id: _a, name: 'An'),
        FamilyScopeChild.sample(id: _b, name: 'Bình'),
      ])
      ..childSelected(_a);
  });

  tearDown(() async {
    await scope.close();
    await diContainer.reset(dispose: false);
  });

  Future<void> open(
    WidgetTester tester,
    NotificationDestination destination,
  ) async {
    await tester.pumpWidget(
      BlocProvider.value(
        value: scope,
        child: MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () =>
                  openNotificationDestination(context, destination),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets(
    'published child grade selects notified child and opens existing scores tab',
    (tester) async {
      await open(tester, const NotificationParentGradesDestination(_b));
      expect(scope.state.selectedChildId, _b);
      final page = tester.widget<ParentInsightsScreen>(
        find.byType(ParentInsightsScreen),
      );
      expect(page.initialTab, ParentInsightsTab.scores);
      expect(page.childId, _b);
      expect(
        tester
            .widget<InsightsScoresTab>(find.byType(InsightsScoresTab))
            .childId,
        _b,
      );
    },
  );

  testWidgets(
    'published grade for unknown child does not open another child scores',
    (tester) async {
      await open(
        tester,
        const NotificationParentGradesDestination(
          '00000000-0000-0000-0000-000000000000',
        ),
      );
      expect(scope.state.selectedChildId, _a);
      expect(find.byType(ParentInsightsScreen), findsNothing);
    },
  );

  testWidgets(
    'should select notified child then open attendance for absent/late',
    (tester) async {
      await open(tester, const NotificationParentAttendanceDestination(_b));

      expect(scope.state.selectedChildId, _b);
      final screen = tester.widget<ChildAttendanceScreen>(
        find.byType(ChildAttendanceScreen),
      );
      expect(screen.childId, _b);
      expect(screen.childName, 'Bình');
    },
  );

  testWidgets('should open absence requests of data child when reviewed', (
    tester,
  ) async {
    await open(tester, const NotificationParentAbsenceDestination(_b));

    expect(scope.state.selectedChildId, _b);
    final screen = tester.widget<ChildAbsenceScreen>(
      find.byType(ChildAbsenceScreen),
    );
    expect(screen.childId, _b);
    expect(screen.childName, 'Bình');
  });

  testWidgets('should use current child when absence notice has no child id', (
    tester,
  ) async {
    await open(tester, const NotificationParentAbsenceDestination());

    expect(scope.state.selectedChildId, _a);
    expect(
      tester
          .widget<ChildAbsenceScreen>(find.byType(ChildAbsenceScreen))
          .childId,
      _a,
    );
  });

  testWidgets(
    'should open child progress instead of attendance for achievement',
    (tester) async {
      await open(tester, const NotificationParentProgressDestination(_b));

      expect(scope.state.selectedChildId, _b);
      expect(find.byType(ChildAttendanceScreen), findsNothing);
      expect(
        tester
            .widget<ParentProgressScreen>(find.byType(ParentProgressScreen))
            .initialChildId,
        _b,
      );
    },
  );
}
