import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_cubit.dart';
import 'package:study/features/parent/bloc/schedule/parent_schedule_bloc.dart';
import 'package:study/features/parent/bloc/schedule/parent_schedule_event.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/data/models/parent_schedule_session.dart';
import 'package:study/features/parent/presentation/absence/child_absence_screen.dart';
import 'package:study/features/parent/presentation/attendance/child_attendance_screen.dart';
import 'package:study/features/parent/presentation/learning/progress/parent_progress_screen.dart';
import 'package:study/features/parent/presentation/insights/parent_insights_screen.dart';
import 'package:study/features/parent/presentation/insights/open_parent_insights.dart';
import 'package:study/features/parent/presentation/insights/tabs/insights_scores_tab.dart';
import 'package:study/features/parent/presentation/schedule/parent_schedule_screen.dart';
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';
import 'package:study/features/parent/repository/absence/child_absence_repository.dart';
import 'package:study/features/parent/repository/attendance/child_attendance_repository.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';
import 'package:study/features/parent/repository/parent_schedule_repository.dart';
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

class _FamilyScheduleRepo implements ParentScheduleRepository {
  final requestedChildren = <String?>[];

  @override
  void invalidateCache() {}

  @override
  Future<List<FamilyScopeChild>> getChildren() async => [
    FamilyScopeChild.sample(id: _a, name: 'An'),
    FamilyScopeChild.sample(id: _b, name: 'Bình'),
  ];

  @override
  Future<List<ParentScheduleSession>> getSessionsForDate({
    String? childId,
    required DateTime date,
  }) async {
    requestedChildren.add(childId);
    return [];
  }

  @override
  Future<Map<DateTime, List<String>>> getEventsMapByMonth({
    String? childId,
    required DateTime month,
  }) async {
    requestedChildren.add(childId);
    return {};
  }

  @override
  Future<int> getSessionCountForWeek({
    String? childId,
    required DateTime anchorDate,
  }) async {
    requestedChildren.add(childId);
    return 0;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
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

  testWidgets('substitution notice keeps family scope despite current child', (
    tester,
  ) async {
    final repository = _FamilyScheduleRepo();
    diContainer.registerFactory<ParentScheduleBloc>(
      () => ParentScheduleBloc(repository),
    );
    scope.childSelected(_b);
    await open(tester, const NotificationParentFamilyScheduleDestination());
    await tester.pumpAndSettle();

    final screen = tester.widget<ParentScheduleScreen>(
      find.byType(ParentScheduleScreen),
    );
    expect(screen.allChildren, isTrue);
    expect(scope.state.selectedChildId, _b);
    expect(repository.requestedChildren, isNotEmpty);
    expect(repository.requestedChildren, everyElement(isNull));
    expect(find.byType(ParentChildChip), findsNothing);
    expect(
      tester
          .widget<Text>(find.byKey(const Key('parent_schedule_all_children')))
          .data,
      contains('2'),
    );

    // Changing the shell selection and refreshing must not silently narrow
    // the family schedule to either child.
    scope.childSelected(_a);
    final bloc = tester
        .element(find.byType(ParentScheduleScreen))
        .read<ParentScheduleBloc>();
    bloc.add(const ParentScheduleRefreshed());
    await tester.pumpAndSettle();
    expect(bloc.state.selectedChildId, isNull);
    expect(repository.requestedChildren, everyElement(isNull));
    expect(scope.state.selectedChildId, _a);
    await tester.pumpWidget(const SizedBox.shrink());
  });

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
