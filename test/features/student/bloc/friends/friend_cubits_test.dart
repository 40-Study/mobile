import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/friends/friend_lists_cubits.dart';
import 'package:study/features/student/bloc/friends/friend_paged_cubit.dart';
import 'package:study/features/student/bloc/friends/friend_search_cubit.dart';
import 'package:study/features/student/bloc/friends/friend_summary_cubit.dart';
import 'package:study/features/student/data/friends/friend_models.dart';
import 'package:study/features/student/data/friends/friends_repository.dart';

class _Repo extends Mock implements FriendsRepository {}

FriendUser _user(String id) => FriendUser(id: id, userName: 'u_$id');

FriendRequest _req(String id) => FriendRequest(id: id, user: _user('p$id'));

FriendItem _friend(String id) =>
    FriendItem(friendshipId: 'f$id', user: _user(id));

ApiResult<FriendPage<T>> _page<T>(
  List<T> items, {
  int total = 0,
  int page = 1,
}) => Result.success(
  FriendPage<T>(
    items: items,
    total: total == 0 ? items.length : total,
    page: page,
  ),
);

const _ok = Result<void, Failure>.success(null);
const _notPending = ServerFailure(
  statusCode: 409,
  code: 'FRIEND_REQUEST_NOT_PENDING',
);
const _limit = ServerFailure(
  statusCode: 429,
  code: 'FRIEND_DAILY_LIMIT_REACHED',
);

void main() {
  late _Repo repo;

  setUpAll(() => registerFallbackValue(FriendRequestDirection.incoming));
  setUp(() => repo = _Repo());

  group('FriendRequestsCubit', () {
    FriendRequestsCubit incoming() {
      when(
        () => repo.listRequests(
          FriendRequestDirection.incoming,
          page: any(named: 'page'),
        ),
      ).thenAnswer((_) async => _page([_req('1'), _req('2')]));
      return FriendRequestsCubit(repo, FriendRequestDirection.incoming);
    }

    test('should remove request and report accept after success', () async {
      when(() => repo.acceptRequest('1')).thenAnswer((_) async => _ok);
      final cubit = incoming();
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.accept('1');
      expect(cubit.state.items.map((r) => r.id), ['2']);
      expect(cubit.state.total, 1);
      expect(cubit.state.lastAction, FriendAction.accept);
      expect(cubit.state.changeSeq, 1);
      expect(cubit.state.busyIds, isEmpty);
    });

    test('should ignore repeated taps while accept is running', () async {
      final gate = Completer<ApiResult<void>>();
      when(() => repo.acceptRequest('1')).thenAnswer((_) => gate.future);
      final cubit = incoming();
      addTearDown(cubit.close);
      await cubit.load();
      final first = cubit.accept('1');
      expect(cubit.state.isBusy('1'), isTrue);
      await cubit.accept('1');
      await cubit.decline('1');
      gate.complete(_ok);
      await first;
      verify(() => repo.acceptRequest('1')).called(1);
      verifyNever(() => repo.declineRequest(any()));
    });

    test('should remove request on decline', () async {
      when(() => repo.declineRequest('2')).thenAnswer((_) async => _ok);
      final cubit = incoming();
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.decline('2');
      expect(cubit.state.items.map((r) => r.id), ['1']);
      expect(cubit.state.lastAction, FriendAction.decline);
    });

    test('should not cancel from incoming list', () async {
      final cubit = incoming();
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.cancel('1');
      verifyNever(() => repo.cancelRequest(any()));
      expect(cubit.state.items, hasLength(2));
    });

    test('should keep item and expose failure on non-stale error', () async {
      when(
        () => repo.acceptRequest('1'),
      ).thenAnswer((_) async => const Result.failure(_limit));
      final cubit = incoming();
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.accept('1');
      expect(cubit.state.items, hasLength(2));
      expect(cubit.state.actionFailure, _limit);
      expect(cubit.state.actionSeq, 1);
      expect(cubit.state.changeSeq, 0);
      expect(cubit.state.busyIds, isEmpty);
    });

    test('should drop stale request when server says not pending', () async {
      when(
        () => repo.acceptRequest('1'),
      ).thenAnswer((_) async => const Result.failure(_notPending));
      final cubit = incoming();
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.accept('1');
      expect(cubit.state.items.map((r) => r.id), ['2']);
      expect(cubit.state.actionFailure, _notPending);
    });

    test('should cancel outgoing request', () async {
      when(
        () => repo.listRequests(
          FriendRequestDirection.outgoing,
          page: any(named: 'page'),
        ),
      ).thenAnswer((_) async => _page([_req('9')]));
      when(() => repo.cancelRequest('9')).thenAnswer((_) async => _ok);
      final cubit = FriendRequestsCubit(repo, FriendRequestDirection.outgoing);
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.cancel('9');
      expect(cubit.state.items, isEmpty);
      expect(cubit.state.lastAction, FriendAction.cancel);
    });

    test('should drop older load response after refresh', () async {
      final slow = Completer<ApiResult<FriendPage<FriendRequest>>>();
      var calls = 0;
      when(
        () => repo.listRequests(
          FriendRequestDirection.incoming,
          page: any(named: 'page'),
        ),
      ).thenAnswer((_) {
        calls++;
        return calls == 1 ? slow.future : Future.value(_page([_req('new')]));
      });
      final cubit = FriendRequestsCubit(repo, FriendRequestDirection.incoming);
      addTearDown(cubit.close);
      final first = cubit.load();
      await cubit.refresh();
      slow.complete(_page([_req('old')]));
      await first;
      expect(cubit.state.items.map((r) => r.id), ['new']);
    });

    test('should dedupe items on load more', () async {
      when(
        () => repo.listRequests(FriendRequestDirection.incoming, page: 1),
      ).thenAnswer((_) async => _page([_req('1'), _req('2')], total: 3));
      when(
        () => repo.listRequests(FriendRequestDirection.incoming, page: 2),
      ).thenAnswer(
        (_) async => _page([_req('2'), _req('3')], total: 3, page: 2),
      );
      final cubit = FriendRequestsCubit(repo, FriendRequestDirection.incoming);
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state.hasMore, isTrue);
      await cubit.loadMore();
      expect(cubit.state.items.map((r) => r.id), ['1', '2', '3']);
      expect(cubit.state.hasMore, isFalse);
    });

    test('should merge page 1 on background refresh and keep page 2', () async {
      final p1 = List.generate(friendPageSize, (i) => _req('a$i'));
      final p2 = [_req('b0'), _req('b1')];
      var round = 0;
      when(
        () => repo.listRequests(FriendRequestDirection.incoming, page: 1),
      ).thenAnswer((_) async {
        round++;
        // Lần sau: có lời mời mới ở đầu, a0 đã bị huỷ
        return round == 1
            ? _page(p1, total: 22)
            : _page([_req('new'), ...p1.skip(1)], total: 22);
      });
      when(
        () => repo.listRequests(FriendRequestDirection.incoming, page: 2),
      ).thenAnswer((_) async => _page(p2, total: 22, page: 2));
      final cubit = FriendRequestsCubit(repo, FriendRequestDirection.incoming);
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.loadMore();
      final states = <FriendPagedState<FriendRequest>>[];
      final sub = cubit.stream.listen(states.add);
      addTearDown(sub.cancel);
      await cubit.refreshIfLoaded();
      await Future<void>.delayed(Duration.zero);
      final ids = cubit.state.items.map((r) => r.id).toList();
      expect(ids.first, 'new');
      expect(ids, isNot(contains('a0')));
      expect(ids.sublist(ids.length - 2), ['b0', 'b1']);
      expect(cubit.state.page, 2);
      expect(cubit.state.total, 22);
      // Không qua trạng thái loading (không spinner/nhảy cuộn)
      expect(states.map((s) => s.status), [FriendPagedStatus.success]);
    });

    test('should skip background refresh while loading more', () async {
      final more = Completer<ApiResult<FriendPage<FriendRequest>>>();
      when(
        () => repo.listRequests(FriendRequestDirection.incoming, page: 1),
      ).thenAnswer((_) async => _page([_req('1')], total: 2));
      when(
        () => repo.listRequests(FriendRequestDirection.incoming, page: 2),
      ).thenAnswer((_) => more.future);
      final cubit = FriendRequestsCubit(repo, FriendRequestDirection.incoming);
      addTearDown(cubit.close);
      await cubit.load();
      final loading = cubit.loadMore();
      await cubit.refreshIfLoaded();
      more.complete(_page([_req('2')], total: 2, page: 2));
      await loading;
      expect(cubit.state.items.map((r) => r.id), ['1', '2']);
      verify(
        () => repo.listRequests(FriendRequestDirection.incoming, page: 1),
      ).called(1);
    });

    test('should keep data silently when background refresh fails', () async {
      var round = 0;
      when(
        () => repo.listRequests(
          FriendRequestDirection.incoming,
          page: any(named: 'page'),
        ),
      ).thenAnswer((_) async {
        round++;
        return round == 1
            ? _page([_req('1')])
            : const Result.failure(NetworkFailure());
      });
      final cubit = FriendRequestsCubit(repo, FriendRequestDirection.incoming);
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.refreshIfLoaded();
      expect(cubit.state.failure, isNull);
      expect(cubit.state.items.map((r) => r.id), ['1']);
    });

    test('should skip refreshIfLoaded before first load', () async {
      final cubit = FriendRequestsCubit(repo, FriendRequestDirection.incoming);
      addTearDown(cubit.close);
      await cubit.refreshIfLoaded();
      verifyNever(() => repo.listRequests(any(), page: any(named: 'page')));
    });
  });

  group('FriendListCubit', () {
    blocTest<FriendListCubit, FriendPagedState<FriendItem>>(
      'should debounce keyword and load only the last one',
      setUp: () => when(
        () => repo.listFriends(
          page: any(named: 'page'),
          keyword: any(named: 'keyword'),
        ),
      ).thenAnswer((_) async => _page([_friend('a')])),
      build: () =>
          FriendListCubit(repo, debounce: const Duration(milliseconds: 20)),
      act: (c) => c
        ..keywordChanged('L')
        ..keywordChanged('La')
        ..keywordChanged(' Lan '),
      wait: const Duration(milliseconds: 60),
      verify: (c) {
        verify(() => repo.listFriends(page: 1, keyword: 'Lan')).called(1);
        verifyNoMoreInteractions(repo);
        expect(c.state.keyword, 'Lan');
      },
    );

    test('should remove friend after unfriend and block', () async {
      when(
        () => repo.listFriends(
          page: any(named: 'page'),
          keyword: any(named: 'keyword'),
        ),
      ).thenAnswer((_) async => _page([_friend('a'), _friend('b')]));
      when(() => repo.unfriend('a')).thenAnswer((_) async => _ok);
      when(() => repo.block('b')).thenAnswer((_) async => _ok);
      final cubit = FriendListCubit(repo);
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.unfriend('a');
      expect(cubit.state.lastAction, FriendAction.unfriend);
      await cubit.block('b');
      expect(cubit.state.items, isEmpty);
      expect(cubit.state.total, 0);
      expect(cubit.state.lastAction, FriendAction.block);
      expect(cubit.state.changeSeq, 2);
    });
  });

  group('BlockedUsersCubit', () {
    test('should remove user after unblock', () async {
      when(
        () => repo.listBlocks(page: any(named: 'page')),
      ).thenAnswer((_) async => _page([FriendBlock(user: _user('x'))]));
      when(() => repo.unblock('x')).thenAnswer((_) async => _ok);
      final cubit = BlockedUsersCubit(repo);
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.unblock('x');
      expect(cubit.state.items, isEmpty);
      expect(cubit.state.lastAction, FriendAction.unblock);
    });
  });

  group('FriendPagedCubit', () {
    test(
      'should not resurrect item removed during in-flight refresh',
      () async {
        final slow = Completer<ApiResult<FriendPage<FriendRequest>>>();
        var calls = 0;
        when(
          () => repo.listRequests(
            FriendRequestDirection.incoming,
            page: any(named: 'page'),
          ),
        ).thenAnswer((_) {
          calls++;
          return calls == 1
              ? Future.value(_page([_req('1'), _req('2')]))
              : slow.future;
        });
        when(() => repo.acceptRequest('1')).thenAnswer((_) async => _ok);
        final cubit = FriendRequestsCubit(
          repo,
          FriendRequestDirection.incoming,
        );
        addTearDown(cubit.close);
        await cubit.load();
        final refresh = cubit.refresh();
        await cubit.accept('1');
        // Response cũ vẫn còn item vừa chấp nhận
        slow.complete(_page([_req('1'), _req('2')]));
        await refresh;
        expect(cubit.state.items.map((r) => r.id), ['2']);
        expect(cubit.state.total, 1);
        expect(cubit.state.status, FriendPagedStatus.success);
      },
    );

    test('should expose acted item for cross-tab sync', () async {
      when(
        () => repo.listRequests(
          FriendRequestDirection.incoming,
          page: any(named: 'page'),
        ),
      ).thenAnswer((_) async => _page([_req('1')]));
      when(() => repo.declineRequest('1')).thenAnswer((_) async => _ok);
      final cubit = FriendRequestsCubit(repo, FriendRequestDirection.incoming);
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.decline('1');
      expect(cubit.state.lastActionItem, _req('1'));
    });

    test('should ignore action after close', () async {
      final cubit = FriendRequestsCubit(repo, FriendRequestDirection.incoming);
      await cubit.close();
      await cubit.accept('1');
      verifyNever(() => repo.acceptRequest(any()));
    });
  });

  group('FriendSummaryCubit', () {
    test('should keep previous summary when refresh fails', () async {
      var calls = 0;
      when(() => repo.summary()).thenAnswer((_) async {
        calls++;
        return calls == 1
            ? const Result.success(FriendSummary(friendsCount: 4))
            : const Result.failure(NetworkFailure());
      });
      final cubit = FriendSummaryCubit(repo);
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.load();
      expect(cubit.state.summary!.friendsCount, 4);
      expect(cubit.state.failure, isA<NetworkFailure>());
    });
  });

  group('FriendSearchCubit', () {
    const debounce = Duration(milliseconds: 20);
    final lan = FriendSearchUser(
      user: _user('lan'),
      relationship: const FriendRelationship(status: FriendRelationStatus.none),
    );

    test('should update relationship of a shown result', () async {
      when(
        () => repo.search(any()),
      ).thenAnswer((_) async => Result.success([lan]));
      final cubit = FriendSearchCubit(repo, debounce: debounce);
      addTearDown(cubit.close);
      cubit.queryChanged('lan');
      await Future<void>.delayed(const Duration(milliseconds: 40));
      const blocked = FriendRelationship(
        status: FriendRelationStatus.blockedByMe,
      );
      cubit
        ..updateRelationship('lan', blocked)
        ..updateRelationship('ghost', blocked);
      expect(cubit.state.results.single.relationship, blocked);
      expect(cubit.state.status, FriendSearchStatus.success);
    });

    test('should rerun current query silently and keep on failure', () async {
      final pending = FriendSearchUser(
        user: _user('lan'),
        relationship: const FriendRelationship(
          status: FriendRelationStatus.pendingIn,
          requestId: 'r1',
        ),
      );
      var round = 0;
      when(() => repo.search('lan')).thenAnswer((_) async {
        round++;
        return switch (round) {
          1 => Result.success([lan]),
          2 => Result.success([pending]),
          _ => const Result.failure(
            ServerFailure(statusCode: 429, code: 'FRIEND_RATE_LIMITED'),
          ),
        };
      });
      final cubit = FriendSearchCubit(repo, debounce: debounce);
      addTearDown(cubit.close);
      cubit.queryChanged('lan');
      await Future<void>.delayed(const Duration(milliseconds: 40));
      await cubit.refreshSilently();
      expect(cubit.state.results, [pending]);
      await cubit.refreshSilently();
      expect(cubit.state.status, FriendSearchStatus.success);
      expect(cubit.state.results, [pending]);
    });

    test('should not stack retry while a search is in flight', () async {
      final gate = Completer<ApiResult<List<FriendSearchUser>>>();
      when(() => repo.search('lan')).thenAnswer((_) => gate.future);
      final cubit = FriendSearchCubit(repo, debounce: Duration.zero);
      addTearDown(cubit.close);
      cubit.queryChanged('lan');
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await Future.wait([
        cubit.retry(),
        cubit.retry(),
      ]).timeout(const Duration(milliseconds: 50), onTimeout: () => []);
      gate.complete(Result.success([lan]));
      await Future<void>.delayed(Duration.zero);
      verify(() => repo.search('lan')).called(1);
    });

    test('should not call API for short queries', () async {
      final cubit = FriendSearchCubit(repo, debounce: debounce);
      addTearDown(cubit.close);
      cubit.queryChanged('ab');
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(cubit.state.status, FriendSearchStatus.idle);
      expect(cubit.state.isTooShort, isTrue);
      verifyNever(() => repo.search(any()));
    });

    test('should debounce typing into a single search', () async {
      when(
        () => repo.search(any()),
      ).thenAnswer((_) async => Result.success([lan]));
      final cubit = FriendSearchCubit(repo, debounce: debounce);
      addTearDown(cubit.close);
      cubit
        ..queryChanged('lan')
        ..queryChanged('lan ')
        ..queryChanged('lanh')
        ..queryChanged('lan');
      await Future<void>.delayed(const Duration(milliseconds: 60));
      verify(() => repo.search('lan')).called(1);
      verifyNoMoreInteractions(repo);
      expect(cubit.state.status, FriendSearchStatus.success);
      expect(cubit.state.results, [lan]);
    });

    test('should drop result of an older query', () async {
      final slow = Completer<ApiResult<List<FriendSearchUser>>>();
      when(() => repo.search('old')).thenAnswer((_) => slow.future);
      when(
        () => repo.search('new'),
      ).thenAnswer((_) async => Result.success([lan]));
      final cubit = FriendSearchCubit(repo, debounce: debounce);
      addTearDown(cubit.close);
      cubit.queryChanged('old');
      await Future<void>.delayed(const Duration(milliseconds: 40));
      cubit.queryChanged('new');
      await Future<void>.delayed(const Duration(milliseconds: 40));
      slow.complete(const Result.success([]));
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.query, 'new');
      expect(cubit.state.results, [lan]);
    });

    test('should expose rate limit failure and recover on retry', () async {
      var calls = 0;
      when(() => repo.search('lan')).thenAnswer((_) async {
        calls++;
        return calls == 1
            ? const Result.failure(
                ServerFailure(statusCode: 429, code: 'FRIEND_RATE_LIMITED'),
              )
            : Result.success([lan]);
      });
      final cubit = FriendSearchCubit(repo, debounce: debounce);
      addTearDown(cubit.close);
      cubit.queryChanged('lan');
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(cubit.state.status, FriendSearchStatus.failure);
      expect(cubit.state.failure!.code, 'FRIEND_RATE_LIMITED');
      await cubit.retry();
      expect(cubit.state.status, FriendSearchStatus.success);
    });
  });
}
