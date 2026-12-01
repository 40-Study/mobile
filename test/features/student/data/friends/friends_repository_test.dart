import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/friends/friend_errors.dart';
import 'package:study/features/student/data/friends/friend_models.dart';
import 'package:study/features/student/data/friends/friends_api_client.dart';
import 'package:study/features/student/data/friends/friends_repository.dart';

import '../../../../integration/student/support/student_it_harness.dart';

Map<String, Object?> _user(String id, {String? name}) => {
  'user_id': id,
  'user_name': 'u_$id',
  'full_name': ?name,
};

void main() {
  group('FriendsRepositoryImpl', () {
    late FakeBackend backend;
    late FriendsRepositoryImpl repo;

    setUp(() {
      backend = FakeBackend();
      final dio = fakeDio(backend);
      addTearDown(dio.close);
      repo = FriendsRepositoryImpl(FriendsApiClient(dio));
    });

    test('should send page/limit/trimmed keyword and parse friends', () async {
      backend.reply(
        'GET',
        '/api/friends',
        200,
        ok({
          'friends': [
            {
              'friendship_id': 'f1',
              'user': _user('a', name: 'An'),
              'since': '2026-01-01T00:00:00Z',
            },
            {'friendship_id': 'bad'},
          ],
          'total_count': 7,
          'page': 2,
          'limit': 20,
        }),
      );
      final result = await repo.listFriends(page: 2, keyword: '  An ');
      final page = result.valueOrNull!;
      expect(page.items.single.user.displayName, 'An');
      expect(page.total, 7);
      expect(page.page, 2);
      final q = backend.requests.single.queryParameters;
      expect(q['page'], 2);
      expect(q['limit'], friendPageSize);
      expect(q['keyword'], 'An');
    });

    test('should omit empty keyword', () async {
      backend.reply('GET', '/api/friends', 200, ok({'friends': <Object>[]}));
      await repo.listFriends(keyword: '   ');
      expect(
        backend.requests.single.queryParameters.containsKey('keyword'),
        isFalse,
      );
    });

    test('should fail when body has no friends list', () async {
      backend.reply('GET', '/api/friends', 200, ok({'foo': 1}));
      final result = await repo.listFriends();
      expect(result.errorOrNull, isA<UnknownFailure>());
    });

    test('should parse summary counts', () async {
      backend.reply(
        'GET',
        '/api/friends/summary',
        200,
        ok({
          'friends_count': 3,
          'incoming_requests': 2,
          'outgoing_requests': 1,
        }),
      );
      final s = (await repo.summary()).valueOrNull!;
      expect(
        s,
        const FriendSummary(
          friendsCount: 3,
          incomingRequests: 2,
          outgoingRequests: 1,
        ),
      );
    });

    for (final direction in FriendRequestDirection.values) {
      test('should list ${direction.name} requests with direction', () async {
        backend.reply(
          'GET',
          '/api/friends/requests',
          200,
          ok({
            'requests': [
              {'id': 'r1', 'direction': direction.apiValue, 'user': _user('a')},
              {'direction': 'x', 'user': _user('b')},
            ],
            'total_count': 1,
          }),
        );
        final page = (await repo.listRequests(direction)).valueOrNull!;
        expect(page.items.map((r) => r.id), ['r1']);
        expect(
          backend.requests.single.queryParameters['direction'],
          direction.apiValue,
        );
      });
    }

    test('should post user_id and parse pending send result', () async {
      backend.reply(
        'POST',
        '/api/friends/requests',
        201,
        ok({'id': 'r9', 'status': 'PENDING', 'user': _user('b')}),
      );
      final r = (await repo.sendRequest(' b ')).valueOrNull!;
      expect(r, const FriendSendResult(requestId: 'r9', accepted: false));
      expect(backend.requests.single.data, {'user_id': 'b'});
    });

    test('should mark auto-accepted send result', () async {
      backend.reply(
        'POST',
        '/api/friends/requests',
        200,
        ok({'id': 'r9', 'status': 'ACCEPTED', 'user': _user('b')}),
      );
      expect((await repo.sendRequest('b')).valueOrNull!.accepted, isTrue);
    });

    test('should call request/block endpoints with ids', () async {
      for (final (m, p) in [
        ('POST', '/api/friends/requests/r1/accept'),
        ('POST', '/api/friends/requests/r1/decline'),
        ('DELETE', '/api/friends/requests/r1'),
        ('POST', '/api/friends/blocks'),
        ('DELETE', '/api/friends/blocks/u1'),
        ('DELETE', '/api/friends/u1'),
      ]) {
        backend.reply(m, p, 200, ok(null));
      }
      expect((await repo.acceptRequest('r1')).isSuccess, isTrue);
      expect((await repo.declineRequest('r1')).isSuccess, isTrue);
      expect((await repo.cancelRequest('r1')).isSuccess, isTrue);
      expect((await repo.block('u1')).isSuccess, isTrue);
      expect((await repo.unblock('u1')).isSuccess, isTrue);
      expect((await repo.unfriend('u1')).isSuccess, isTrue);
      expect(backend.requests.map((r) => '${r.method} ${r.uri.path}'), [
        'POST /api/friends/requests/r1/accept',
        'POST /api/friends/requests/r1/decline',
        'DELETE /api/friends/requests/r1',
        'POST /api/friends/blocks',
        'DELETE /api/friends/blocks/u1',
        'DELETE /api/friends/u1',
      ]);
      expect(backend.requests[3].data, {'user_id': 'u1'});
    });

    test('should not call API for blank ids', () async {
      expect((await repo.acceptRequest(' ')).isFailure, isTrue);
      expect((await repo.unfriend('')).isFailure, isTrue);
      expect((await repo.relationship('')).isFailure, isTrue);
      expect((await repo.sendRequest('')).isFailure, isTrue);
      expect(backend.requests, isEmpty);
    });

    test('should reject short query without calling API', () async {
      final r = await repo.search(' ab ');
      expect(r.errorOrNull!.friendError, FriendErrorKind.queryTooShort);
      expect(backend.requests, isEmpty);
    });

    test('should search with trimmed query and parse relationships', () async {
      backend.reply(
        'GET',
        '/api/friends/search',
        200,
        ok({
          'users': [
            {..._user('a'), 'relationship': 'NONE'},
            {..._user('b'), 'relationship': 'PENDING_OUT', 'request_id': 'r2'},
            {..._user('c'), 'relationship': 'WEIRD'},
          ],
        }),
      );
      final users = (await repo.search('  Lan ')).valueOrNull!;
      expect(users, hasLength(2));
      expect(
        users[1].relationship,
        const FriendRelationship(
          status: FriendRelationStatus.pendingOut,
          requestId: 'r2',
        ),
      );
      expect(backend.requests.single.queryParameters['q'], 'Lan');
    });

    test('should parse every relationship status', () async {
      for (final (raw, status) in [
        ('NONE', FriendRelationStatus.none),
        ('FRIENDS', FriendRelationStatus.friends),
        ('PENDING_OUT', FriendRelationStatus.pendingOut),
        ('PENDING_IN', FriendRelationStatus.pendingIn),
        ('BLOCKED_BY_ME', FriendRelationStatus.blockedByMe),
        ('SELF', FriendRelationStatus.self),
      ]) {
        backend.reply(
          'GET',
          '/api/friends/relationship/:id',
          200,
          ok({'status': raw, 'request_id': 'r1'}),
        );
        final r = (await repo.relationship('u1')).valueOrNull!;
        expect(r.status, status);
      }
    });

    test('should fail on unknown relationship status', () async {
      backend.reply(
        'GET',
        '/api/friends/relationship/:id',
        200,
        ok({'status': 'BLOCKED_BY_THEM'}),
      );
      expect(
        (await repo.relationship('u1')).errorOrNull,
        isA<UnknownFailure>(),
      );
    });

    final errorCases = <(int, String, FriendErrorKind)>[
      (400, 'FRIEND_SELF_REQUEST', FriendErrorKind.selfRequest),
      (403, 'FRIEND_ROLE_NOT_ALLOWED', FriendErrorKind.roleNotAllowed),
      (403, 'FRIEND_REQUEST_NOT_ALLOWED', FriendErrorKind.requestNotAllowed),
      (404, 'FRIEND_USER_NOT_FOUND', FriendErrorKind.userNotFound),
      (404, 'FRIEND_REQUEST_NOT_FOUND', FriendErrorKind.requestNotFound),
      (404, 'FRIEND_NOT_FOUND', FriendErrorKind.notFriends),
      (409, 'FRIEND_ALREADY_FRIENDS', FriendErrorKind.alreadyFriends),
      (409, 'FRIEND_REQUEST_EXISTS', FriendErrorKind.requestExists),
      (409, 'FRIEND_REQUEST_NOT_PENDING', FriendErrorKind.requestNotPending),
      (409, 'FRIEND_REQUEST_COOLDOWN', FriendErrorKind.cooldown),
      (409, 'FRIEND_LIMIT_REACHED', FriendErrorKind.friendLimit),
      (429, 'FRIEND_DAILY_LIMIT_REACHED', FriendErrorKind.dailyLimit),
      (429, 'FRIEND_PENDING_LIMIT_REACHED', FriendErrorKind.pendingLimit),
      (500, 'ERR_INTERNAL', FriendErrorKind.unknown),
    ];
    for (final (status, code, kind) in errorCases) {
      test('should map HTTP $status $code to ${kind.name}', () async {
        backend.reply('POST', '/api/friends/requests', status, err(code));
        final failure = (await repo.sendRequest('b')).errorOrNull!;
        expect(failure, isA<ServerFailure>());
        expect((failure as ServerFailure).statusCode, status);
        expect(failure.friendError, kind);
      });
    }

    test('should map rate limiter 429 without code to rateLimited', () async {
      backend.reply('GET', '/api/friends/search', 429, {
        'error': 'Too many requests',
        'retry_after': 42,
      });
      final failure = (await repo.search('Lan')).errorOrNull!;
      expect(failure.code, friendRateLimitedCode);
      expect(failure.friendError, FriendErrorKind.rateLimited);
    });

    test('should map search ERR_VALIDATION to queryTooShort only', () async {
      backend
        ..reply('GET', '/api/friends/search', 400, err('ERR_VALIDATION'))
        ..reply('POST', '/api/friends/requests', 400, err('ERR_VALIDATION'));
      final search = (await repo.search('abc')).errorOrNull!;
      expect(search.friendError, FriendErrorKind.queryTooShort);
      final send = (await repo.sendRequest('b')).errorOrNull!;
      expect(send.friendError, FriendErrorKind.unknown);
    });

    test('should keep retry_after of cooldown', () async {
      backend.reply('POST', '/api/friends/requests', 409, {
        ...err('FRIEND_REQUEST_COOLDOWN'),
        'retry_after': 3600,
      });
      final failure = (await repo.sendRequest('b')).errorOrNull!;
      expect(failure.friendError, FriendErrorKind.cooldown);
      expect(failure.friendRetryAfter, 3600);
    });

    test('should map connection error to network', () async {
      backend.failNetwork('GET', '/api/friends/summary');
      final failure = (await repo.summary()).errorOrNull!;
      expect(failure, isA<NetworkFailure>());
      expect(failure.friendError, FriendErrorKind.network);
    });

    test('should flag stale relationship errors', () {
      const stale = ServerFailure(code: 'FRIEND_REQUEST_NOT_PENDING');
      const notStale = ServerFailure(code: 'FRIEND_DAILY_LIMIT_REACHED');
      expect(stale.isFriendStale, isTrue);
      expect(notStale.isFriendStale, isFalse);
    });
  });
}
