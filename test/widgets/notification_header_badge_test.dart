import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/parent/presentation/home/widgets/parent_home_header.dart';
import 'package:study/features/parent/presentation/widgets/parent_app_header.dart';
import 'package:study/features/parent/presentation/widgets/parent_top_bar.dart';
import 'package:study/features/student/bloc/notification/notification_badge_cubit.dart';
import 'package:study/features/student/presentation/widgets/student_app_header.dart';
import 'package:study/widgets/app_header_bar.dart';
import 'package:study/widgets/role_app_header.dart';
import 'package:study/widgets/tab_screen_header.dart';

class _AuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _BadgeCubit extends MockCubit<int> implements NotificationBadgeCubit {}

Widget _withBadge(int unread, Widget child) {
  final badge = _BadgeCubit();
  whenListen(badge, const Stream<int>.empty(), initialState: unread);
  return BlocProvider<NotificationBadgeCubit>.value(value: badge, child: child);
}

Badge _bellBadge(WidgetTester tester) => tester.widget<Badge>(
  find.ancestor(
    of: find.byIcon(Icons.notifications_outlined),
    matching: find.byType(Badge),
  ),
);

Future<void> _pump(WidgetTester tester, Widget header) async {
  final auth = _AuthBloc();
  whenListen(
    auth,
    const Stream<AuthState>.empty(),
    initialState: AuthInitial(),
  );
  await tester.pumpWidget(
    BlocProvider<AuthBloc>.value(
      value: auth,
      // StudentAppHeader có MessagesHeaderButton → cần AppLocalizations
      child: MaterialApp(
        locale: const Locale('vi'),
        supportedLocales: appSupportedLocales,
        localizationsDelegates: appLocalizationsDelegates,
        home: Scaffold(body: header),
      ),
    ),
  );
}

void main() {
  group('RoleAppHeader', () {
    testWidgets('should hide badge by default (no fake unread)', (
      tester,
    ) async {
      await _pump(tester, const RoleAppHeader(title: 'T'));
      expect(_bellBadge(tester).isLabelVisible, isFalse);
    });

    testWidgets('should show badge when caller has server unread', (
      tester,
    ) async {
      await _pump(
        tester,
        const RoleAppHeader(title: 'T', hasUnreadNotifications: true),
      );
      expect(_bellBadge(tester).isLabelVisible, isTrue);
    });

    testWidgets('StudentAppHeader should forward unread flag', (tester) async {
      await _pump(tester, const StudentAppHeader(title: 'T'));
      expect(_bellBadge(tester).isLabelVisible, isFalse);
      await _pump(
        tester,
        const StudentAppHeader(title: 'T', hasUnreadNotifications: true),
      );
      expect(_bellBadge(tester).isLabelVisible, isTrue);
    });

    testWidgets('ParentAppHeader should forward unread flag', (tester) async {
      await _pump(tester, const ParentAppHeader(title: 'T'));
      expect(_bellBadge(tester).isLabelVisible, isFalse);
      await _pump(
        tester,
        const ParentAppHeader(title: 'T', hasUnreadNotifications: true),
      );
      expect(_bellBadge(tester).isLabelVisible, isTrue);
    });
  });

  group('ParentHomeHeader', () {
    testWidgets('should toggle badge by unread flag', (tester) async {
      await _pump(tester, const ParentHomeHeader());
      expect(_bellBadge(tester).isLabelVisible, isFalse);
      await _pump(tester, const ParentHomeHeader(hasUnreadNotifications: true));
      expect(_bellBadge(tester).isLabelVisible, isTrue);
    });
  });

  group('ParentTopBar', () {
    testWidgets('should hide dot without badge cubit or unread', (
      tester,
    ) async {
      await _pump(tester, const ParentTopBar(title: 'T'));
      expect(_bellBadge(tester).isLabelVisible, isFalse);
      await _pump(tester, _withBadge(0, const ParentTopBar(title: 'T')));
      expect(_bellBadge(tester).isLabelVisible, isFalse);
    });

    testWidgets('should show dot from NotificationBadgeCubit', (tester) async {
      await _pump(tester, _withBadge(3, const ParentTopBar(title: 'T')));
      expect(_bellBadge(tester).isLabelVisible, isTrue);
    });

    testWidgets('should use caller tap handler and hide search by default', (
      tester,
    ) async {
      var tapped = 0;
      await _pump(
        tester,
        ParentTopBar(title: 'T', onNotificationTap: () => tapped++),
      );
      await tester.tap(find.byIcon(Icons.notifications_outlined));
      expect(tapped, 1);
      expect(find.byKey(const Key('parent_top_bar_search')), findsNothing);
      // Không có nút Tin nhắn trên thanh phụ huynh
      expect(find.byIcon(Icons.chat_bubble_outline), findsNothing);
    });
  });

  group('AppHeaderBar', () {
    testWidgets('should toggle badge by unread flag', (tester) async {
      await _pump(tester, const AppHeaderBar(title: 'T'));
      expect(_bellBadge(tester).isLabelVisible, isFalse);
      await _pump(
        tester,
        const AppHeaderBar(title: 'T', hasUnreadNotifications: true),
      );
      expect(_bellBadge(tester).isLabelVisible, isTrue);
    });
  });

  group('TabScreenHeader', () {
    testWidgets('should hide badge when there is no unread', (tester) async {
      await _pump(tester, const TabScreenHeader(title: 'T', showSearch: false));
      expect(
        find.ancestor(
          of: find.byIcon(Icons.notifications_outlined),
          matching: find.byType(Badge),
        ),
        findsNothing,
      );
    });

    testWidgets('should show badge and use caller tap handler', (tester) async {
      var tapped = 0;
      await _pump(
        tester,
        TabScreenHeader(
          title: 'T',
          showSearch: false,
          hasUnreadNotifications: true,
          onNotificationTap: () => tapped++,
        ),
      );
      expect(_bellBadge(tester).isLabelVisible, isTrue);
      await tester.tap(find.byIcon(Icons.notifications_outlined));
      expect(tapped, 1);
    });
  });
}
