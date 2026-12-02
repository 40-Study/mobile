import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:retrofit/retrofit.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/parent/bloc/home/parent_home_bloc.dart';
import 'package:study/features/parent/bloc/home/parent_home_event.dart';
import 'package:study/features/parent/bloc/home/parent_home_state.dart';
import 'package:study/features/parent/bloc/learning/parent_learning_bloc.dart';
import 'package:study/features/parent/bloc/learning/parent_learning_event.dart';
import 'package:study/features/parent/bloc/learning/parent_learning_state.dart';
import 'package:study/features/parent/bloc/schedule/parent_schedule_bloc.dart';
import 'package:study/features/parent/bloc/schedule/parent_schedule_event.dart';
import 'package:study/features/parent/bloc/schedule/parent_schedule_state.dart';
import 'package:study/features/parent/data/models/models.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';
import 'package:study/features/parent/presentation/children/open_manage_children.dart';
import 'package:study/features/parent/repository/parent_home_repository.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';
import 'package:study/features/parent/repository/parent_schedule_repository.dart';

class _Auth extends Mock implements AuthRepository {}

class _Api extends Mock implements ParentHomeApiClient {}

class _HomeRepo extends Mock implements ParentHomeRepository {}

class _ScheduleRepo extends Mock implements ParentScheduleRepository {}

class _LearningRepo extends Mock implements ParentLearningRepository {}

class _ScheduleBloc extends MockBloc<ParentScheduleEvent, ParentScheduleState>
    implements ParentScheduleBloc {}

class _LearningBloc extends MockBloc<ParentLearningEvent, ParentLearningState>
    implements ParentLearningBloc {}

class _FakeLearningEvent extends Fake implements ParentLearningEvent {}

const _an = UserModel(id: 'c1', email: 'an@example.com', fullName: 'Nguyễn An');
const _binh = UserModel(
  id: 'c2',
  email: 'binh@example.com',
  fullName: 'Trần Bình',
);

void main() {
  group('openManageChildren', () {
    late _Auth auth;
    late _Api api;
    late _HomeRepo homeRepo;
    late ParentHomeBloc homeBloc;
    late _ScheduleBloc scheduleBloc;
    late _LearningBloc learningBloc;
    late List<FamilyScopeChild> serverChildren;

    // Tab Lịch/Học tập đã load xong với list con [children]
    void stubTabChildren(List<FamilyScopeChild> children) {
      when(() => scheduleBloc.state).thenReturn(
        ParentScheduleState(
          status: ParentScheduleStatus.success,
          children: children,
          selectedDate: DateTime(2026),
          currentMonth: DateTime(2026),
        ),
      );
      when(() => learningBloc.state).thenReturn(
        ParentLearningState(
          status: ParentLearningStatus.success,
          children: children,
        ),
      );
    }

    setUpAll(() {
      registerFallbackValue(const ParentScheduleRefreshed());
      registerFallbackValue(_FakeLearningEvent());
    });

    setUp(() {
      auth = _Auth();
      api = _Api();
      homeRepo = _HomeRepo();
      scheduleBloc = _ScheduleBloc();
      learningBloc = _LearningBloc();
      GetIt.instance.registerSingleton<ParentHomeApiClient>(api);

      when(() => auth.getChildren()).thenAnswer((_) async => [_an, _binh]);
      serverChildren = [
        FamilyScopeChild.fromUserModel(_an),
        FamilyScopeChild.fromUserModel(_binh),
      ];
      when(
        () => homeRepo.getChildren(),
      ).thenAnswer((_) async => serverChildren);
      when(
        () => homeRepo.getAlerts(childId: any(named: 'childId')),
      ).thenAnswer((_) async => []);
      when(
        () => homeRepo.getSchedules(childId: any(named: 'childId')),
      ).thenAnswer((_) async => []);
      when(
        () => homeRepo.getAnalyticsList(childId: any(named: 'childId')),
      ).thenAnswer((_) async => []);
      stubTabChildren(serverChildren);
    });

    tearDown(() async {
      await homeBloc.close();
      await GetIt.instance.reset();
    });

    Future<void> pumpHost(
      WidgetTester tester, {
      ParentScheduleBloc? schedule,
      ParentLearningBloc? learning,
    }) async {
      // Tạo bloc trong zone của testWidgets để fake async flush được event
      homeBloc = ParentHomeBloc(homeRepo);
      await tester.pumpWidget(
        RepositoryProvider<AuthRepository>.value(
          value: auth,
          child: MultiBlocProvider(
            providers: [
              BlocProvider<ParentHomeBloc>.value(value: homeBloc),
              BlocProvider<ParentScheduleBloc>.value(
                value: schedule ?? scheduleBloc,
              ),
              BlocProvider<ParentLearningBloc>.value(
                value: learning ?? learningBloc,
              ),
            ],
            child: MaterialApp(
              locale: const Locale('vi'),
              supportedLocales: appSupportedLocales,
              localizationsDelegates: appLocalizationsDelegates,
              home: Builder(
                builder: (context) => Scaffold(
                  body: TextButton(
                    onPressed: () => openManageChildren(context),
                    child: const Text('open'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      // Home đang xem con An
      homeBloc.add(const ParentHomeStarted());
      await tester.pumpAndSettle();
      if (serverChildren.isNotEmpty) {
        homeBloc.add(const ParentHomeChildSelected('c1'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    Future<void> goBack(WidgetTester tester) async {
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
    }

    testWidgets('should reload shell tabs and drop unlinked child on return', (
      tester,
    ) async {
      when(() => api.unlinkChild('c1')).thenAnswer(
        (_) async => HttpResponse<dynamic>(
          null,
          Response<dynamic>(requestOptions: RequestOptions(), statusCode: 204),
        ),
      );
      await pumpHost(tester);
      expect((homeBloc.state as ParentHomeSuccess).selectedChildId, 'c1');

      // Server sau unlink chỉ còn Bình
      when(() => auth.getChildren()).thenAnswer((_) async => [_binh]);
      serverChildren = [FamilyScopeChild.fromUserModel(_binh)];
      // Huỷ liên kết nằm ở Chi tiết con
      await tester.tap(find.byKey(const Key('child_card_c1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('unlink_child_c1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('unlink_child_confirm')));
      await tester.pumpAndSettle();
      expect(find.text('Nguyễn An'), findsNothing);

      await goBack(tester);

      final home = homeBloc.state as ParentHomeSuccess;
      expect(home.children.map((c) => c.id), ['c2']);
      expect(home.selectedChildId, 'c2');
      verify(
        () => scheduleBloc.add(const ParentScheduleChildrenChanged()),
      ).called(1);
      verify(
        () => learningBloc.add(const ParentLearningChildrenChanged()),
      ).called(1);
    });

    testWidgets('should not reload tabs when children did not change', (
      tester,
    ) async {
      await pumpHost(tester);
      clearInteractions(homeRepo);

      await goBack(tester);

      verifyNever(() => homeRepo.getChildren());
      expect((homeBloc.state as ParentHomeSuccess).selectedChildId, 'c1');
      verifyNever(() => scheduleBloc.add(any()));
      verifyNever(() => learningBloc.add(any()));
    });

    testWidgets(
      'should sync tabs when child accepted on web before first manage load',
      (tester) async {
        // Shell load lúc chưa có con
        serverChildren = [];
        stubTabChildren(serverChildren);
        // Con accept trên web trước khi mở Quản lý con
        when(() => auth.getChildren()).thenAnswer((_) async => [_an]);
        await pumpHost(tester);
        expect(find.text('Nguyễn An'), findsOneWidget);
        serverChildren = [FamilyScopeChild.fromUserModel(_an)];

        await goBack(tester);

        final home = homeBloc.state as ParentHomeSuccess;
        expect(home.children.map((c) => c.id), ['c1']);
        verify(
          () => scheduleBloc.add(const ParentScheduleChildrenChanged()),
        ).called(1);
        verify(
          () => learningBloc.add(const ParentLearningChildrenChanged()),
        ).called(1);
      },
    );

    testWidgets('should keep route and sync shell when back during DELETE', (
      tester,
    ) async {
      final pending = Completer<HttpResponse<dynamic>>();
      when(() => api.unlinkChild('c1')).thenAnswer((_) => pending.future);
      await pumpHost(tester);

      // Huỷ liên kết nằm ở Chi tiết con
      await tester.tap(find.byKey(const Key('child_card_c1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('unlink_child_c1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('unlink_child_confirm')));
      await tester.pump();

      // Back khi DELETE đang chờ → Chi tiết con vẫn mở
      await tester.tap(find.byType(BackButton));
      await tester.pump();
      expect(find.byKey(const Key('unlink_child_c1')), findsOneWidget);

      when(() => auth.getChildren()).thenAnswer((_) async => [_binh]);
      serverChildren = [FamilyScopeChild.fromUserModel(_binh)];
      pending.complete(
        HttpResponse<dynamic>(
          null,
          Response<dynamic>(requestOptions: RequestOptions(), statusCode: 204),
        ),
      );
      await tester.pumpAndSettle();
      await goBack(tester);

      expect(find.text('Quản lý con'), findsNothing);
      final home = homeBloc.state as ParentHomeSuccess;
      expect(home.children.map((c) => c.id), ['c2']);
      verify(
        () => scheduleBloc.add(const ParentScheduleChildrenChanged()),
      ).called(1);
    });

    testWidgets('should move real schedule and learning blocs off unlinked '
        'child', (tester) async {
      final scheduleRepo = _ScheduleRepo();
      when(scheduleRepo.getChildren).thenAnswer((_) async => serverChildren);
      when(
        () => scheduleRepo.getSessionsForDate(
          childId: any(named: 'childId'),
          date: any(named: 'date'),
        ),
      ).thenAnswer((_) async => []);
      when(
        () => scheduleRepo.getEventsMapByMonth(
          childId: any(named: 'childId'),
          month: any(named: 'month'),
        ),
      ).thenAnswer((_) async => {});
      when(
        () => scheduleRepo.getSessionCountForWeek(
          childId: any(named: 'childId'),
          anchorDate: any(named: 'anchorDate'),
        ),
      ).thenAnswer((_) async => 0);
      final learningRepo = _LearningRepo();
      when(learningRepo.getChildren).thenAnswer((_) async => serverChildren);
      when(learningRepo.getAllLearningHubData).thenAnswer(
        (_) async => {
          for (final c in serverChildren)
            c.id: ParentLearningHubData(childId: c.id, childName: c.name),
        },
      );
      // Bloc thật, đang xem An ở cả 2 tab
      final schedule = ParentScheduleBloc(scheduleRepo)
        ..add(const ParentScheduleStarted(childId: 'c1'));
      final learning = ParentLearningBloc(learningRepo)
        ..add(const ParentLearningStarted());
      addTearDown(schedule.close);
      addTearDown(learning.close);
      when(() => api.unlinkChild('c1')).thenAnswer(
        (_) async => HttpResponse<dynamic>(
          null,
          Response<dynamic>(requestOptions: RequestOptions(), statusCode: 204),
        ),
      );
      await pumpHost(tester, schedule: schedule, learning: learning);
      expect(schedule.state.selectedChildId, 'c1');
      expect(learning.state.selectedChildId, 'c1');

      when(() => auth.getChildren()).thenAnswer((_) async => [_binh]);
      serverChildren = [FamilyScopeChild.fromUserModel(_binh)];
      // Huỷ liên kết nằm ở Chi tiết con
      await tester.tap(find.byKey(const Key('child_card_c1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('unlink_child_c1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('unlink_child_confirm')));
      await tester.pumpAndSettle();
      await goBack(tester);

      expect(schedule.state.status, ParentScheduleStatus.success);
      expect(schedule.state.children.map((c) => c.id), ['c2']);
      expect(schedule.state.selectedChildId, 'c2');
      verify(
        () => scheduleRepo.getSessionsForDate(
          childId: 'c2',
          date: any(named: 'date'),
        ),
        // Lịch tải cả ngày chọn lẫn phần còn lại của tuần
      ).called(greaterThanOrEqualTo(1));
      expect(learning.state.children.map((c) => c.id), ['c2']);
      expect(learning.state.selectedChildId, 'c2');
      expect(learning.state.hubData?.childId, 'c2');
    });
  });
}
