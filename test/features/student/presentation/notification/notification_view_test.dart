import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_bloc.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_event.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_state.dart';
import 'package:study/features/student/bloc/notification/notification_bloc.dart';
import 'package:study/features/student/bloc/notification/notification_event.dart';
import 'package:study/features/student/data/models/notification_model.dart';
import 'package:study/features/student/presentation/family/family_link_screen.dart';
import 'package:study/features/student/presentation/notification/widgets/widgets.dart';
import 'package:study/features/student/repository/student_repository.dart';

class _StudentRepository extends Mock implements StudentRepository {}

class _AuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _CourseDetailBloc extends MockBloc<CourseDetailEvent, CourseDetailState>
    implements CourseDetailBloc {}

_AuthBloc _authAs(String role) {
  final auth = _AuthBloc();
  when(() => auth.state).thenReturn(
    AuthAuthenticated(
      user: const UserModel(id: 'u'),
      activeProfile: ProfileModel(id: 'p', roleName: role),
    ),
  );
  return auth;
}

final _items = [
  NotificationModel(
    id: 'a',
    title: 'Bảo trì hệ thống',
    body: 'Hệ thống bảo trì từ 22:00 đến 23:00 tối nay.',
    type: NotificationType.system,
    createdAt: DateTime.now(),
  ),
  NotificationModel(
    id: 'b',
    title: 'Thông báo cũ',
    body: 'Nội dung cũ',
    type: NotificationType.unknown,
    isRead: true,
    createdAt: DateTime.now(),
  ),
];

void main() {
  setUpAll(() => registerFallbackValue(const CourseDetailRefreshed()));

  group('NotificationView', () {
    late _StudentRepository repo;

    setUp(() {
      repo = _StudentRepository();
      when(() => repo.getNotifications(page: any(named: 'page'))).thenAnswer(
        (_) async =>
            Result.success((items: _items, hasMore: false, unreadCount: 1)),
      );
      when(
        () => repo.getUnreadNotificationCount(),
      ).thenAnswer((_) async => const Result.success(1));
    });

    Future<void> pumpView(
      WidgetTester tester, {
      Locale locale = const Locale('vi'),
      AuthBloc? auth,
    }) async {
      final Widget view = BlocProvider(
        create: (_) => NotificationBloc(repo)..add(const NotificationStarted()),
        child: const NotificationView(),
      );
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: auth == null
              ? view
              : BlocProvider<AuthBloc>.value(value: auth, child: view),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('should keep item and show error when swipe delete fails', (
      tester,
    ) async {
      when(() => repo.deleteNotification('a')).thenAnswer(
        (_) async => const Result.failure(
          ServerFailure(message: 'Không thể xóa', statusCode: 500),
        ),
      );
      await pumpView(tester);

      await tester.drag(find.text('Bảo trì hệ thống'), const Offset(-600, 0));
      await tester.pumpAndSettle();

      expect(find.text('Bảo trì hệ thống'), findsOneWidget);
      // UI map Failure theo action, không show raw server message
      expect(find.text('Không thể xóa thông báo'), findsOneWidget);
      verify(() => repo.deleteNotification('a')).called(1);
    });

    testWidgets('should show English error when delete fails in en locale', (
      tester,
    ) async {
      when(() => repo.deleteNotification('a')).thenAnswer(
        (_) async => const Result.failure(
          ServerFailure(message: 'Không thể xóa', statusCode: 500),
        ),
      );
      await pumpView(tester, locale: const Locale('en'));

      await tester.drag(find.text('Bảo trì hệ thống'), const Offset(-600, 0));
      await tester.pumpAndSettle();

      expect(find.text('Could not delete notification'), findsOneWidget);
      expect(find.text('Không thể xóa thông báo'), findsNothing);
    });

    testWidgets('should show English not-found error on 404 in en locale', (
      tester,
    ) async {
      when(() => repo.deleteNotification('a')).thenAnswer(
        (_) async => const Result.failure(
          ServerFailure(message: 'not found', statusCode: 404),
        ),
      );
      await pumpView(tester, locale: const Locale('en'));

      await tester.drag(find.text('Bảo trì hệ thống'), const Offset(-600, 0));
      await tester.pumpAndSettle();

      expect(find.text('This notification no longer exists'), findsOneWidget);
    });

    testWidgets('should show English session error on 401 list in en locale', (
      tester,
    ) async {
      when(
        () => repo.getNotifications(page: any(named: 'page')),
      ).thenAnswer((_) async => const Result.failure(UnauthorizedFailure()));
      await pumpView(tester, locale: const Locale('en'));

      expect(find.text('Your session has expired'), findsOneWidget);
    });

    testWidgets('should remove item after server confirms swipe delete', (
      tester,
    ) async {
      final server = List.of(_items);
      when(() => repo.getNotifications(page: any(named: 'page'))).thenAnswer(
        (_) async => Result.success((
          items: List.of(server),
          hasMore: false,
          unreadCount: 0,
        )),
      );
      when(() => repo.deleteNotification('a')).thenAnswer((_) async {
        server.removeWhere((n) => n.id == 'a');
        return const Result.success(null);
      });
      await pumpView(tester);

      await tester.drag(find.text('Bảo trì hệ thống'), const Offset(-600, 0));
      await tester.pumpAndSettle();

      expect(find.text('Bảo trì hệ thống'), findsNothing);
      expect(find.text('Thông báo cũ'), findsOneWidget);
    });

    testWidgets(
      'should mark read and show full content for item without destination',
      (tester) async {
        when(
          () => repo.markNotificationRead('a'),
        ).thenAnswer((_) async => const Result.success(null));
        await pumpView(tester);

        await tester.tap(find.text('Bảo trì hệ thống'));
        await tester.pumpAndSettle();

        verify(() => repo.markNotificationRead('a')).called(1);
        // Sheet hiện title + content đầy đủ
        expect(find.byType(BottomSheet), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(BottomSheet),
            matching: find.text('Hệ thống bảo trì từ 22:00 đến 23:00 tối nay.'),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('should mark all read once and hide the action after success', (
      tester,
    ) async {
      var unread = 1;
      when(() => repo.getNotifications(page: any(named: 'page'))).thenAnswer(
        (_) async => Result.success((
          items: [
            for (final n in _items) n.copyWith(isRead: unread == 0 || n.isRead),
          ],
          hasMore: false,
          unreadCount: unread,
        )),
      );
      when(
        () => repo.getUnreadNotificationCount(),
      ).thenAnswer((_) async => Result.success(unread));
      final pending = Completer<ApiResult<void>>();
      when(
        () => repo.markAllNotificationsRead(),
      ).thenAnswer((_) => pending.future);
      await pumpView(tester);

      final readAll = find.byType(TextButton);
      expect(readAll, findsOneWidget);
      await tester.tap(readAll);
      await tester.pump();
      // Đang chờ server → nút bị khoá, tap lần 2 không gửi thêm
      expect(tester.widget<TextButton>(readAll).onPressed, isNull);
      await tester.tap(readAll, warnIfMissed: false);
      await tester.pump();

      unread = 0;
      pending.complete(const Result.success(null));
      await tester.pumpAndSettle();

      verify(() => repo.markAllNotificationsRead()).called(1);
      // Server báo 0 chưa đọc → ẩn nút đọc tất cả
      expect(find.byType(TextButton), findsNothing);
    });

    group('course notification', () {
      const courseId = '7b1d3c4e-2a5f-4b6c-8d9e-0f1a2b3c4d5e';
      late _CourseDetailBloc courseBloc;
      final courseNotice = NotificationModel(
        id: 'c',
        title: 'Bài học mới',
        body: 'Khoá Flutter có bài mới.',
        type: NotificationType.newLesson,
        createdAt: DateTime.now(),
        referenceType: 'course',
        referenceId: courseId,
      );

      setUp(() {
        courseBloc = _CourseDetailBloc();
        when(() => courseBloc.state).thenReturn(const CourseDetailInProgress());
        diContainer.registerFactory<CourseDetailBloc>(() => courseBloc);
        when(() => repo.getNotifications(page: any(named: 'page'))).thenAnswer(
          (_) async => Result.success((
            items: [courseNotice],
            hasMore: false,
            unreadCount: 1,
          )),
        );
        when(
          () => repo.markNotificationRead('c'),
        ).thenAnswer((_) async => const Result.success(null));
      });

      tearDown(() => diContainer.unregister<CourseDetailBloc>());

      testWidgets('should mark read and open the referenced course', (
        tester,
      ) async {
        await pumpView(tester, auth: _authAs('STUDENT'));

        await tester.tap(find.text('Bài học mới'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        verify(() => repo.markNotificationRead('c')).called(1);
        verify(
          () => courseBloc.add(
            const CourseDetailStarted(courseId, isEnrollment: false),
          ),
        ).called(1);
        expect(find.byType(BottomSheet), findsNothing);
      });

      testWidgets('should show content instead of course for parent role', (
        tester,
      ) async {
        await pumpView(tester, auth: _authAs('PARENT'));

        await tester.tap(find.text('Bài học mới'));
        await tester.pumpAndSettle();

        verifyNever(() => courseBloc.add(any()));
        expect(find.byType(BottomSheet), findsOneWidget);
      });
    });

    group('parent invitation', () {
      final invitation = NotificationModel(
        id: 'inv',
        title: 'Phụ huynh đã chấp nhận lời mời!',
        body: 'Mẹ đã chấp nhận làm phụ huynh của bạn.',
        type: NotificationType.parentInvitationAccepted,
        isRead: true,
        createdAt: DateTime.now(),
        referenceType: 'parent_invitation',
        referenceId: '0d7c2a52-1f3b-4a77-8c55-3e2f1a9b6c40',
      );

      setUp(() {
        when(() => repo.getNotifications(page: any(named: 'page'))).thenAnswer(
          (_) async => Result.success((
            items: [invitation],
            hasMore: false,
            unreadCount: 0,
          )),
        );
        when(
          () => repo.getIncomingLinkRequests(),
        ).thenAnswer((_) async => const Result.success([]));
        when(
          () => repo.getLinkedParents(),
        ).thenAnswer((_) async => const Result.success([]));
        diContainer.registerSingleton<StudentRepository>(repo);
      });

      tearDown(() => diContainer.unregister<StudentRepository>());

      testWidgets('should open family link screen for student', (tester) async {
        await pumpView(tester, auth: _authAs('STUDENT'));

        await tester.tap(find.text('Phụ huynh đã chấp nhận lời mời!'));
        await tester.pumpAndSettle();

        expect(find.byType(FamilyLinkScreen), findsOneWidget);
        verify(() => repo.getLinkedParents()).called(1);
      });

      testWidgets('should show content instead for parent role', (
        tester,
      ) async {
        await pumpView(tester, auth: _authAs('PARENT'));

        await tester.tap(find.text('Phụ huynh đã chấp nhận lời mời!'));
        await tester.pumpAndSettle();

        expect(find.byType(FamilyLinkScreen), findsNothing);
        expect(find.byType(BottomSheet), findsOneWidget);
      });
    });
  });
}
