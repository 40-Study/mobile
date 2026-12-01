import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/student/data/friends/friend_models.dart';
import 'package:study/features/student/data/friends/friends_realtime.dart';
import 'package:study/features/student/data/friends/friends_repository.dart';
import 'package:study/features/student/presentation/friends/friend_requests_badge.dart';

import '../../../../integration/student/support/student_it_harness.dart';

class _Repo extends Mock implements FriendsRepository {}

class _Auth extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

void main() {
  group('FriendRequestsBadge', () {
    late _Repo repo;
    late int incoming;

    setUp(() {
      repo = _Repo();
      incoming = 2;
      when(() => repo.summary()).thenAnswer(
        (_) async => Result<FriendSummary, Failure>.success(
          FriendSummary(incomingRequests: incoming),
        ),
      );
    });

    Future<void> pump(
      WidgetTester tester, {
      Stream<FriendChange>? realtime,
      String? role,
    }) async {
      Widget child = Scaffold(
        body: FriendRequestsBadge(
          repository: repo,
          realtimeChanges: realtime,
          resyncDebounce: Duration.zero,
          resyncMinGap: Duration.zero,
          child: const Icon(Icons.people),
        ),
      );
      if (role != null) {
        final auth = _Auth();
        when(() => auth.state).thenReturn(
          AuthAuthenticated(
            user: const UserModel(id: 'me'),
            activeProfile: ProfileModel(id: 'p', roleName: role),
          ),
        );
        child = BlocProvider<AuthBloc>.value(value: auth, child: child);
      }
      await tester.pumpWidget(studentApp(child));
      await tester.pumpAndSettle();
    }

    testWidgets('should show incoming count and update on event', (
      tester,
    ) async {
      final realtime = StreamController<FriendChange>.broadcast();
      addTearDown(realtime.close);
      await pump(tester, realtime: realtime.stream, role: 'STUDENT');
      expect(find.text('2'), findsOneWidget);
      incoming = 120;
      realtime.add(const FriendChange(FriendChangeKind.requestReceived));
      await tester.pumpAndSettle();
      expect(find.text('99+'), findsOneWidget);
    });

    testWidgets('should hide label when no requests', (tester) async {
      incoming = 0;
      await pump(tester);
      final badge = tester.widget<Badge>(
        find.byKey(const ValueKey('friend-requests-badge')),
      );
      expect(badge.isLabelVisible, isFalse);
    });

    testWidgets('should refresh on app resume', (tester) async {
      await pump(tester);
      incoming = 5;
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      await tester.pumpAndSettle();
      expect(find.text('5'), findsOneWidget);
    });

    testWidgets('should render plain child for teacher without API', (
      tester,
    ) async {
      await pump(tester, role: 'TEACHER');
      expect(find.byIcon(Icons.people), findsOneWidget);
      expect(find.byType(Badge), findsNothing);
      verifyNever(() => repo.summary());
    });
  });
}
