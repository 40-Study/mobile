import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:network_image_mock/network_image_mock.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/presentation/home/widgets/parent_home_header.dart';
import 'package:study/features/parent/presentation/parent_shell.dart';
import 'package:study/features/student/bloc/notification/notification_bloc.dart';
import 'package:study/features/student/bloc/notification/notification_event.dart';
import 'package:study/features/student/data/models/notification_model.dart';
import 'package:study/features/student/presentation/notification/notification_screen.dart';

import '../../../support/screen_fixtures.dart';

Badge _homeBell(WidgetTester tester) => tester.widget<Badge>(
  find.descendant(
    of: find.byType(ParentHomeHeader),
    matching: find.byType(Badge),
  ),
);

void main() {
  group('ParentShell', () {
    // Font thật như all_screens_test, tránh overflow giả của Ahem
    setUpAll(() async {
      final font = FontLoader('Roboto')
        ..addFont(rootBundle.load('google_fonts/Roboto-Medium.ttf'));
      await font.load();
    });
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

        await tester.tap(
          find.descendant(
            of: find.byType(ParentHomeHeader),
            matching: find.byIcon(Icons.notifications_outlined),
          ),
        );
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

          await tester.tap(
            find.descendant(
              of: find.byType(ParentHomeHeader),
              matching: find.byIcon(Icons.notifications_outlined),
            ),
          );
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
  });
}
