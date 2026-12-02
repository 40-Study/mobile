import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:network_image_mock/network_image_mock.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_cubit.dart';
import 'package:study/features/parent/bloc/home/parent_home_bloc.dart';
import 'package:study/features/parent/bloc/home/parent_home_state.dart';
import 'package:study/features/parent/bloc/schedule/parent_schedule_bloc.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/presentation/home/parent_home_screen.dart';
import 'package:study/features/parent/presentation/parent_shell.dart';
import 'package:study/features/parent/presentation/widgets/parent_drawer.dart';
import 'package:study/features/parent/repository/parent_home_repository.dart';
import 'package:study/features/parent/repository/parent_schedule_repository.dart';
import 'package:study/features/student/bloc/notification/notification_bloc.dart';
import 'package:study/features/student/bloc/notification/notification_event.dart';
import 'package:study/features/student/data/models/notification_model.dart';
import 'package:study/features/student/presentation/notification/notification_screen.dart';

import '../../../support/screen_fixtures.dart';
import '../../../support/app_fonts.dart';

Badge _homeBell(WidgetTester tester) =>
    tester.widget<Badge>(find.byKey(const Key('parent_top_bar_bell_badge')));

final _bellButton = find.byKey(const Key('parent_top_bar_notifications'));

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  group('ParentShell', () {
    // Font thật như all_screens_test, tránh overflow giả của Ahem
    setUpAll(loadAppFonts);
    setUp(setUpScreenFixtures);
    tearDown(() async => GetIt.instance.reset());

    void stubUnread(int count) {
      when(
        () => student.getUnreadNotificationCount(),
      ).thenAnswer((_) async => Result.success(count));
    }

    testWidgets('should hide bell badge when server unread is 0', (
      tester,
    ) async {
      await mockNetworkImagesFor(() async {
        stubUnread(0);
        await pumpScreenFixture(tester, const ParentShell());

        expect(_homeBell(tester).isLabelVisible, isFalse);
        await disposeScreenFixture(tester);
      });
    });

    testWidgets('should show bell badge from server unread count', (
      tester,
    ) async {
      await mockNetworkImagesFor(() async {
        stubUnread(4);
        await pumpScreenFixture(tester, const ParentShell());

        expect(_homeBell(tester).isLabelVisible, isTrue);
        await disposeScreenFixture(tester);
      });
    });

    testWidgets('should refresh badge when app resumes', (tester) async {
      await mockNetworkImagesFor(() async {
        stubUnread(0);
        await pumpScreenFixture(tester, const ParentShell());
        expect(_homeBell(tester).isLabelVisible, isFalse);

        stubUnread(2);
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pump();
        await tester.pump();

        expect(_homeBell(tester).isLabelVisible, isTrue);
        await disposeScreenFixture(tester);
      });
    });

    testWidgets('should refresh badge after closing notification screen', (
      tester,
    ) async {
      await mockNetworkImagesFor(() async {
        stubUnread(3);
        await pumpScreenFixture(tester, const ParentShell());
        expect(_homeBell(tester).isLabelVisible, isTrue);

        await tester.tap(_bellButton);
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(find.byType(NotificationScreen), findsOneWidget);

        // User đã đọc hết trên NotificationScreen
        stubUnread(0);
        tester.state<NavigatorState>(find.byType(Navigator).last).pop();
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }

        expect(_homeBell(tester).isLabelVisible, isFalse);
        await disposeScreenFixture(tester);
      });
    });
    testWidgets(
      'should sync badge when delete confirms after notification screen closed',
      (tester) async {
        await mockNetworkImagesFor(() async {
          final mutations = StreamController<void>.broadcast();
          addTearDown(mutations.close);
          final deleteDone = Completer<void>();
          final unread = NotificationModel(
            id: 'n1',
            title: 'Bài tập mới',
            body: 'Nội dung',
            type: NotificationType.system,
            createdAt: DateTime.now(),
          );
          var serverUnread = 1;
          when(
            () => student.getUnreadNotificationCount(),
          ).thenAnswer((_) async => Result.success(serverUnread));
          when(
            () => student.getNotifications(page: any(named: 'page')),
          ).thenAnswer(
            (_) async => Result.success((
              items: serverUnread == 1 ? [unread] : <NotificationModel>[],
              hasMore: false,
              unreadCount: serverUnread,
            )),
          );
          when(
            () => student.notificationMutations,
          ).thenAnswer((_) => mutations.stream);
          // Giống repo thật: chỉ emit mutation sau khi server xác nhận DELETE
          when(() => student.deleteNotification('n1')).thenAnswer((_) async {
            await deleteDone.future;
            serverUnread = 0;
            mutations.add(null);
            return const Result.success(null);
          });

          await pumpScreenFixture(tester, const ParentShell());
          expect(_homeBell(tester).isLabelVisible, isTrue);

          await tester.tap(_bellButton);
          for (var i = 0; i < 10; i++) {
            await tester.pump(const Duration(milliseconds: 100));
          }
          tester
              .element(find.text('Bài tập mới'))
              .read<NotificationBloc>()
              .add(const NotificationDeleted('n1'));
          await tester.pump();

          // Rời màn khi DELETE còn chờ → refresh lúc pop vẫn thấy 1
          tester.state<NavigatorState>(find.byType(Navigator).last).pop();
          for (var i = 0; i < 10; i++) {
            await tester.pump(const Duration(milliseconds: 100));
          }
          expect(_homeBell(tester).isLabelVisible, isTrue);

          deleteDone.complete();
          for (var i = 0; i < 5; i++) {
            await tester.pump(const Duration(milliseconds: 100));
          }

          expect(_homeBell(tester).isLabelVisible, isFalse);
          await disposeScreenFixture(tester);
        });
      },
    );

    testWidgets('should label the last tab as account', (tester) async {
      await mockNetworkImagesFor(() async {
        stubUnread(0);
        await pumpScreenFixture(tester, const ParentShell());

        expect(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text('Tài khoản'),
          ),
          findsOneWidget,
        );
        expect(find.text('Hồ sơ'), findsNothing);
        await disposeScreenFixture(tester);
      });
    });

    testWidgets('should open parent drawer from the menu button', (
      tester,
    ) async {
      await mockNetworkImagesFor(() async {
        stubUnread(0);
        await pumpScreenFixture(tester, const ParentShell());

        await tester.tap(find.byKey(const Key('parent_top_bar_menu')));
        await _settle(tester);

        expect(find.byType(ParentDrawer), findsOneWidget);
        expect(find.text('THEO DÕI CON'), findsOneWidget);
        expect(
          find.byKey(const Key('parent_drawer_attendance')),
          findsOneWidget,
        );
        await disposeScreenFixture(tester);
      });
    });

    testWidgets(
      'should switch to learning tab from drawer manage children detail',
      (tester) async {
        await GetIt.instance.reset();
        await setUpScreenFixtures(itemCount: 1);
        await mockNetworkImagesFor(() async {
          stubUnread(0);
          await pumpScreenFixture(tester, const ParentShell());

          await tester.tap(find.byKey(const Key('parent_top_bar_menu')));
          await _settle(tester);
          await tester.tap(find.byKey(const Key('parent_drawer_children')));
          await _settle(tester);
          await tester.tap(find.byKey(const Key('child_card_child-0')));
          await _settle(tester);
          final learning = find.byKey(const Key('child_detail_learning'));
          await tester.scrollUntilVisible(
            learning,
            200,
            scrollable: find.byType(Scrollable).last,
          );
          await tester.tap(learning);
          await _settle(tester);

          // Về shell, tab Học tập đang chọn (không mở Phân tích)
          expect(find.byType(ParentShell), findsOneWidget);
          expect(
            tester
                .widget<NavigationBar>(find.byType(NavigationBar))
                .selectedIndex,
            ParentTab.learning.index,
          );
          await disposeScreenFixture(tester);
        });
      },
    );

    testWidgets('should share picked child between home and schedule blocs', (
      tester,
    ) async {
      await mockNetworkImagesFor(() async {
        stubUnread(0);
        final kids = [
          FamilyScopeChild.sample(id: 'c1', name: 'Minh', className: '9A'),
          FamilyScopeChild.sample(id: 'c2', name: 'Lan', className: '6B'),
        ];
        final home = GetIt.instance<ParentHomeRepository>();
        final schedule = GetIt.instance<ParentScheduleRepository>();
        when(home.getChildren).thenAnswer((_) async => kids);
        when(schedule.getChildren).thenAnswer((_) async => kids);

        await pumpScreenFixture(tester, const ParentShell());
        final ctx = tester.element(find.byType(ParentHomeScreen));
        final scheduleBloc = ctx.read<ParentScheduleBloc>();
        // Trang chủ mặc định xem cả nhà
        expect(find.text('Cả 2 con'), findsOneWidget);
        expect(ctx.read<ParentChildScopeCubit>().state.singleChildId, 'c1');
        await tester.tap(find.byKey(const Key('parent_child_bar')));
        await _settle(tester);
        await tester.tap(find.byKey(const Key('parent_child_option_c2')));
        await _settle(tester);

        final homeState = ctx.read<ParentHomeBloc>().state;
        expect(homeState, isA<ParentHomeSuccess>());
        expect((homeState as ParentHomeSuccess).selectedChildId, 'c2');
        expect(find.text('Lan'), findsWidgets);

        // Lịch học (PageView dựng lười) nhận con lẻ đang chọn khi mở tab
        await tester.tap(find.byKey(const Key('parent_nav_schedule')));
        await _settle(tester);
        expect(scheduleBloc.state.selectedChildId, 'c2');
        await disposeScreenFixture(tester);
      });
    });
  });
}
