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
import 'package:study/features/student/presentation/friends/friend_relationship_button.dart';
import 'package:study/features/student/presentation/friends/open_friends.dart';
import 'package:study/l10n/app_localizations.dart';

import '../../../../integration/student/support/student_it_harness.dart';

class _Repo extends Mock implements FriendsRepository {}

class _Auth extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

const _ok = Result<void, Failure>.success(null);

AuthAuthenticated _authAs(String role, {String id = 'me'}) => AuthAuthenticated(
  user: UserModel(id: id),
  activeProfile: ProfileModel(id: 'p', roleName: role),
);

const _keys = [
  'friend-rel-add',
  'friend-rel-cancel',
  'friend-rel-accept',
  'friend-rel-decline',
  'friend-rel-friends',
  'friend-rel-message',
  'friend-rel-unblock',
  'friend-rel-more',
];

void main() {
  group('FriendRelationshipButton', () {
    late _Repo repo;

    setUp(() => repo = _Repo());

    Future<void> pump(
      WidgetTester tester, {
      FriendRelationship? initial,
      VoidCallback? onMessageTap,
      AuthState? auth,
      Locale locale = const Locale('vi'),
    }) async {
      Widget child = Scaffold(
        body: Center(
          child: FriendRelationshipButton(
            // Key theo initial để pump lại tạo cubit mới
            key: ValueKey('rel-$initial'),
            userId: 'u1',
            displayName: 'Lan',
            initialRelationship: initial,
            onMessageTap: onMessageTap,
            repository: repo,
          ),
        ),
      );
      if (auth != null) {
        final bloc = _Auth();
        when(() => bloc.state).thenReturn(auth);
        child = BlocProvider<AuthBloc>.value(value: bloc, child: child);
      }
      await tester.pumpWidget(studentApp(child, locale: locale));
      await tester.pumpAndSettle();
    }

    void expectOnly(List<String> visible) {
      for (final k in _keys) {
        expect(
          find.byKey(ValueKey(k)),
          visible.contains(k) ? findsOneWidget : findsNothing,
          reason: k,
        );
      }
    }

    final cases = <(FriendRelationStatus, String?, List<String>)>[
      (FriendRelationStatus.none, null, ['friend-rel-add', 'friend-rel-more']),
      (
        FriendRelationStatus.pendingOut,
        'r1',
        ['friend-rel-cancel', 'friend-rel-more'],
      ),
      (
        FriendRelationStatus.pendingIn,
        'r1',
        ['friend-rel-accept', 'friend-rel-decline', 'friend-rel-more'],
      ),
      (
        FriendRelationStatus.friends,
        null,
        ['friend-rel-friends', 'friend-rel-message'],
      ),
      (FriendRelationStatus.blockedByMe, null, ['friend-rel-unblock']),
      (FriendRelationStatus.self, null, []),
    ];
    for (final (status, id, visible) in cases) {
      testWidgets('should render ${status.name} buttons', (tester) async {
        await pump(
          tester,
          initial: FriendRelationship(status: status, requestId: id),
          onMessageTap: () {},
        );
        expectOnly(visible);
        verifyZeroInteractions(repo);
      });
    }

    testWidgets('should hide message button without callback', (tester) async {
      await pump(
        tester,
        initial: const FriendRelationship(status: FriendRelationStatus.friends),
      );
      expectOnly(['friend-rel-friends']);
    });

    testWidgets('should call onMessageTap', (tester) async {
      var taps = 0;
      await pump(
        tester,
        initial: const FriendRelationship(status: FriendRelationStatus.friends),
        onMessageTap: () => taps++,
      );
      await tester.tap(find.byKey(const ValueKey('friend-rel-message')));
      expect(taps, 1);
    });

    testWidgets('should load status from API then send request', (
      tester,
    ) async {
      when(() => repo.relationship('u1')).thenAnswer(
        (_) async => const Result.success(
          FriendRelationship(status: FriendRelationStatus.none),
        ),
      );
      when(() => repo.sendRequest('u1')).thenAnswer(
        (_) async => const Result.success(
          FriendSendResult(requestId: 'r7', accepted: false),
        ),
      );
      await pump(tester);
      expectOnly(['friend-rel-add', 'friend-rel-more']);
      await tester.tap(find.byKey(const ValueKey('friend-rel-add')));
      await tester.pumpAndSettle();
      expectOnly(['friend-rel-cancel', 'friend-rel-more']);
      verify(() => repo.sendRequest('u1')).called(1);
    });

    testWidgets('should report onChanged only for user actions', (
      tester,
    ) async {
      final changes = StreamController<FriendChange>.broadcast();
      addTearDown(changes.close);
      final reported = <FriendRelationship>[];
      var serverStatus = FriendRelationStatus.none;
      when(() => repo.relationship('u1')).thenAnswer(
        (_) async => Result.success(FriendRelationship(status: serverStatus)),
      );
      when(() => repo.sendRequest('u1')).thenAnswer(
        (_) async => const Result.success(
          FriendSendResult(requestId: 'r7', accepted: false),
        ),
      );
      await tester.pumpWidget(
        studentApp(
          Scaffold(
            body: FriendRelationshipButton(
              userId: 'u1',
              repository: repo,
              changes: changes.stream,
              onChanged: reported.add,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      // Reload do realtime → không báo ra ngoài
      serverStatus = FriendRelationStatus.pendingIn;
      changes.add(const FriendChange(FriendChangeKind.requestReceived));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('friend-rel-accept')), findsOneWidget);
      expect(reported, isEmpty);
      serverStatus = FriendRelationStatus.none;
      changes.add(const FriendChange(FriendChangeKind.resync));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('friend-rel-add')));
      await tester.pumpAndSettle();
      expect(reported, const [
        FriendRelationship(
          status: FriendRelationStatus.pendingOut,
          requestId: 'r7',
        ),
      ]);
    });

    testWidgets('should hide when user is not a student', (tester) async {
      when(() => repo.relationship('u1')).thenAnswer(
        (_) async => const Result.failure(
          ServerFailure(statusCode: 404, code: 'FRIEND_USER_NOT_FOUND'),
        ),
      );
      await pump(tester);
      expectOnly([]);
      expect(find.byKey(const ValueKey('friend-rel-retry')), findsNothing);
    });

    testWidgets('should retry after network failure', (tester) async {
      var calls = 0;
      when(() => repo.relationship('u1')).thenAnswer((_) async {
        calls++;
        return calls == 1
            ? const Result.failure(NetworkFailure())
            : const Result.success(
                FriendRelationship(status: FriendRelationStatus.blockedByMe),
              );
      });
      await pump(tester);
      await tester.tap(find.byKey(const ValueKey('friend-rel-retry')));
      await tester.pumpAndSettle();
      expectOnly(['friend-rel-unblock']);
    });

    testWidgets('should unfriend after confirming from friends menu', (
      tester,
    ) async {
      when(() => repo.unfriend('u1')).thenAnswer((_) async => _ok);
      await pump(
        tester,
        initial: const FriendRelationship(status: FriendRelationStatus.friends),
      );
      final l10n = AppLocalizations.of(
        tester.element(find.byType(FriendRelationshipButton)),
      )!;
      await tester.tap(find.byKey(const ValueKey('friend-rel-friends')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('friend-rel-unfriend')));
      await tester.pumpAndSettle();
      expect(
        find.text(l10n.studentFriendUnfriendMessage('Lan')),
        findsOneWidget,
      );
      // Huỷ dialog → không gọi API
      await tester.tap(find.text(l10n.cancel));
      await tester.pumpAndSettle();
      verifyNever(() => repo.unfriend(any()));

      await tester.tap(find.byKey(const ValueKey('friend-rel-friends')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('friend-rel-unfriend')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(FilledButton, l10n.studentFriendUnfriend),
      );
      await tester.pumpAndSettle();
      verify(() => repo.unfriend('u1')).called(1);
      expectOnly(['friend-rel-add', 'friend-rel-more']);
    });

    testWidgets('should block from overflow menu after confirm', (
      tester,
    ) async {
      when(() => repo.block('u1')).thenAnswer((_) async => _ok);
      await pump(
        tester,
        initial: const FriendRelationship(status: FriendRelationStatus.none),
      );
      final l10n = AppLocalizations.of(
        tester.element(find.byType(FriendRelationshipButton)),
      )!;
      await tester.tap(find.byKey(const ValueKey('friend-rel-more')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('friend-rel-block')));
      await tester.pumpAndSettle();
      expect(find.text(l10n.studentFriendBlockTitle), findsOneWidget);
      await tester.tap(
        find.widgetWithText(FilledButton, l10n.studentFriendBlock),
      );
      await tester.pumpAndSettle();
      verify(() => repo.block('u1')).called(1);
      expectOnly(['friend-rel-unblock']);
    });

    testWidgets('should show snackbar on action failure', (tester) async {
      when(() => repo.acceptRequest('r1')).thenAnswer(
        (_) async => const Result.failure(
          ServerFailure(statusCode: 409, code: 'FRIEND_LIMIT_REACHED'),
        ),
      );
      await pump(
        tester,
        initial: const FriendRelationship(
          status: FriendRelationStatus.pendingIn,
          requestId: 'r1',
        ),
      );
      final l10n = AppLocalizations.of(
        tester.element(find.byType(FriendRelationshipButton)),
      )!;
      await tester.tap(find.byKey(const ValueKey('friend-rel-accept')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text(l10n.studentFriendErrorLimit), findsOneWidget);
      expectOnly([
        'friend-rel-accept',
        'friend-rel-decline',
        'friend-rel-more',
      ]);
    });

    for (final role in ['TEACHER', 'PARENT', 'SYSTEM_ADMIN']) {
      testWidgets('should hide for $role without calling API', (tester) async {
        await pump(tester, auth: _authAs(role));
        expectOnly([]);
        verifyZeroInteractions(repo);
      });
    }

    testWidgets('should hide on own profile', (tester) async {
      await pump(tester, auth: _authAs('STUDENT', id: 'u1'));
      expectOnly([]);
      verifyZeroInteractions(repo);
    });

    for (final locale in const [Locale('vi'), Locale('en')]) {
      testWidgets('should fit 320px at text scale 2 (${locale.languageCode})', (
        tester,
      ) async {
        setViewport(tester, const Size(320, 568), textScale: 2);
        for (final status in FriendRelationStatus.values) {
          await pump(
            tester,
            locale: locale,
            initial: FriendRelationship(status: status, requestId: 'r1'),
            onMessageTap: () {},
          );
          expectNoRenderErrors(tester);
        }
      });
    }
  });

  group('friendsAvailableFor', () {
    test('should allow only student roles', () {
      expect(friendsAvailableFor(_authAs('STUDENT')), isTrue);
      // Khớp web canUseFriends: chỉ đúng STUDENT
      expect(friendsAvailableFor(_authAs('QA3_STUDENT')), isFalse);
      expect(friendsAvailableFor(_authAs('student')), isTrue);
      expect(friendsAvailableFor(_authAs('TEACHER')), isFalse);
      expect(friendsAvailableFor(_authAs('PARENT')), isFalse);
      expect(friendsAvailableFor(_authAs('SYSTEM_ADMIN')), isFalse);
      expect(friendsAvailableFor(AuthUnauthenticated()), isFalse);
      expect(friendsAvailableFor(null), isFalse);
    });
  });
}
