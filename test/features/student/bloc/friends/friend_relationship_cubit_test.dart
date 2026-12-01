import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/friends/friend_relationship_cubit.dart';
import 'package:study/features/student/data/friends/friend_models.dart';
import 'package:study/features/student/data/friends/friends_repository.dart';

class _Repo extends Mock implements FriendsRepository {}

const _ok = Result<void, Failure>.success(null);

FriendRelationship _rel(FriendRelationStatus s, [String? id]) =>
    FriendRelationship(status: s, requestId: id);

void main() {
  group('FriendRelationshipCubit', () {
    late _Repo repo;

    setUp(() => repo = _Repo());

    FriendRelationshipCubit build([FriendRelationship? initial]) {
      final c = FriendRelationshipCubit(repo, 'u1', initial: initial);
      addTearDown(c.close);
      return c;
    }

    test('should load relationship status', () async {
      when(() => repo.relationship('u1')).thenAnswer(
        (_) async => Result.success(_rel(FriendRelationStatus.pendingIn, 'r1')),
      );
      final c = build();
      await c.load();
      expect(c.state.status, FriendRelationshipStatus.ready);
      expect(c.state.relationship, _rel(FriendRelationStatus.pendingIn, 'r1'));
    });

    test('should hide for SELF', () async {
      when(() => repo.relationship('u1')).thenAnswer(
        (_) async => Result.success(_rel(FriendRelationStatus.self)),
      );
      final c = build();
      await c.load();
      expect(c.state.status, FriendRelationshipStatus.hidden);
    });

    for (final code in ['FRIEND_USER_NOT_FOUND', 'FRIEND_ROLE_NOT_ALLOWED']) {
      test('should hide when backend returns $code', () async {
        when(() => repo.relationship('u1')).thenAnswer(
          (_) async =>
              Result.failure(ServerFailure(statusCode: 404, code: code)),
        );
        final c = build();
        await c.load();
        expect(c.state.status, FriendRelationshipStatus.hidden);
      });
    }

    test('should show failure on network error', () async {
      when(
        () => repo.relationship('u1'),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      final c = build();
      await c.load();
      expect(c.state.status, FriendRelationshipStatus.failure);
    });

    test('should use initial relationship without calling API', () {
      final c = build(_rel(FriendRelationStatus.friends));
      expect(c.state.status, FriendRelationshipStatus.ready);
      verifyNever(() => repo.relationship(any()));
    });

    test('should become pending out with request id after send', () async {
      when(() => repo.sendRequest('u1')).thenAnswer(
        (_) async => const Result.success(
          FriendSendResult(requestId: 'r5', accepted: false),
        ),
      );
      final c = build(_rel(FriendRelationStatus.none));
      await c.sendRequest();
      expect(c.state.relationship, _rel(FriendRelationStatus.pendingOut, 'r5'));
      expect(c.state.busy, isFalse);
    });

    test('should become friends when send is auto-accepted', () async {
      when(() => repo.sendRequest('u1')).thenAnswer(
        (_) async => const Result.success(
          FriendSendResult(requestId: 'r5', accepted: true),
        ),
      );
      final c = build(_rel(FriendRelationStatus.none));
      await c.sendRequest();
      expect(c.state.relation, FriendRelationStatus.friends);
    });

    test('should send only once on repeated taps', () async {
      final gate = Completer<ApiResult<FriendSendResult>>();
      when(() => repo.sendRequest('u1')).thenAnswer((_) => gate.future);
      final c = build(_rel(FriendRelationStatus.none));
      final first = c.sendRequest();
      expect(c.state.busy, isTrue);
      await c.sendRequest();
      await c.block();
      gate.complete(
        const Result.success(FriendSendResult(requestId: 'r', accepted: false)),
      );
      await first;
      verify(() => repo.sendRequest('u1')).called(1);
      verifyNever(() => repo.block(any()));
    });

    test('should ignore actions not valid for current status', () async {
      final c = build(_rel(FriendRelationStatus.none));
      await c.unfriend();
      await c.acceptRequest();
      await c.unblock();
      verifyZeroInteractions(repo);
    });

    test('should run transitions for each action', () async {
      when(() => repo.cancelRequest('r1')).thenAnswer((_) async => _ok);
      when(() => repo.acceptRequest('r2')).thenAnswer((_) async => _ok);
      when(() => repo.declineRequest('r3')).thenAnswer((_) async => _ok);
      when(() => repo.unfriend('u1')).thenAnswer((_) async => _ok);
      when(() => repo.block('u1')).thenAnswer((_) async => _ok);
      when(() => repo.unblock('u1')).thenAnswer((_) async => _ok);

      final cancel = build(_rel(FriendRelationStatus.pendingOut, 'r1'));
      await cancel.cancelRequest();
      expect(cancel.state.relation, FriendRelationStatus.none);

      final accept = build(_rel(FriendRelationStatus.pendingIn, 'r2'));
      await accept.acceptRequest();
      expect(accept.state.relation, FriendRelationStatus.friends);

      final decline = build(_rel(FriendRelationStatus.pendingIn, 'r3'));
      await decline.declineRequest();
      expect(decline.state.relation, FriendRelationStatus.none);

      final friends = build(_rel(FriendRelationStatus.friends));
      await friends.unfriend();
      expect(friends.state.relation, FriendRelationStatus.none);

      final block = build(_rel(FriendRelationStatus.friends));
      await block.block();
      expect(block.state.relation, FriendRelationStatus.blockedByMe);
      await block.block();
      verify(() => repo.block('u1')).called(1);
      await block.unblock();
      expect(block.state.relation, FriendRelationStatus.none);
    });

    test('should not cancel without request id', () async {
      final c = build(_rel(FriendRelationStatus.pendingOut));
      await c.cancelRequest();
      verifyZeroInteractions(repo);
    });

    test('should report failure and reload on stale error', () async {
      when(() => repo.sendRequest('u1')).thenAnswer(
        (_) async => const Result.failure(
          ServerFailure(statusCode: 409, code: 'FRIEND_ALREADY_FRIENDS'),
        ),
      );
      when(() => repo.relationship('u1')).thenAnswer(
        (_) async => Result.success(_rel(FriendRelationStatus.friends)),
      );
      final c = build(_rel(FriendRelationStatus.none));
      await c.sendRequest();
      expect(c.state.actionSeq, 1);
      expect(c.state.actionFailure!.code, 'FRIEND_ALREADY_FRIENDS');
      await Future<void>.delayed(Duration.zero);
      expect(c.state.relation, FriendRelationStatus.friends);
      verify(() => repo.relationship('u1')).called(1);
    });

    test('should skip load while an action is running', () async {
      final gate = Completer<ApiResult<void>>();
      when(() => repo.unfriend('u1')).thenAnswer((_) => gate.future);
      final c = build(_rel(FriendRelationStatus.friends));
      final action = c.unfriend();
      await c.load();
      expect(c.state.busy, isTrue);
      verifyNever(() => repo.relationship(any()));
      gate.complete(_ok);
      await action;
      expect(c.state.relation, FriendRelationStatus.none);
    });

    test('should reload after request not allowed', () async {
      when(() => repo.sendRequest('u1')).thenAnswer(
        (_) async => const Result.failure(
          ServerFailure(statusCode: 403, code: 'FRIEND_REQUEST_NOT_ALLOWED'),
        ),
      );
      when(() => repo.relationship('u1')).thenAnswer(
        (_) async => Result.success(_rel(FriendRelationStatus.blockedByMe)),
      );
      final c = build(_rel(FriendRelationStatus.none));
      await c.sendRequest();
      await Future<void>.delayed(Duration.zero);
      expect(c.state.relation, FriendRelationStatus.blockedByMe);
    });

    test('should keep status on non-stale failure', () async {
      when(() => repo.sendRequest('u1')).thenAnswer(
        (_) async => const Result.failure(
          ServerFailure(statusCode: 409, code: 'FRIEND_REQUEST_COOLDOWN'),
        ),
      );
      final c = build(_rel(FriendRelationStatus.none));
      await c.sendRequest();
      expect(c.state.relation, FriendRelationStatus.none);
      expect(c.state.busy, isFalse);
      verifyNever(() => repo.relationship(any()));
    });
  });
}
