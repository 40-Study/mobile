@Timeout(Duration(seconds: 120))
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/data/friends/friends_api_client.dart';
import 'package:study/features/student/data/friends/friends_realtime.dart';
import 'package:study/features/student/data/friends/friends_repository.dart';
import 'package:study/features/student/presentation/friends/friends_screen.dart';
import 'package:study/features/student/presentation/friends/open_friends.dart';
import 'package:study/l10n/app_localizations.dart';

import '../support/student_it_harness.dart';

Map<String, Object?> _user(String id, String name) => {
  'user_id': id,
  'user_name': 'u_$id',
  'full_name': name,
};

/// Backend bạn bè giả có state: list thay đổi theo action.
class _FriendsServer {
  _FriendsServer(this.backend) {
    backend
      ..on('GET', '/api/friends/summary', (_) {
        return (
          200,
          ok({
            'friends_count': friends.length,
            'incoming_requests': incoming.length,
            'outgoing_requests': outgoing.length,
          }),
        );
      })
      ..on('GET', '/api/friends', (r) {
        final kw = (r.queryParameters['keyword'] as String?)?.toLowerCase();
        final list = friends.entries
            .where((e) => kw == null || e.value.toLowerCase().contains(kw))
            .map(
              (e) => {
                'friendship_id': 'f${e.key}',
                'user': _user(e.key, e.value),
              },
            )
            .toList();
        return (
          200,
          ok({'friends': list, 'total_count': list.length, 'page': 1}),
        );
      })
      ..on('GET', '/api/friends/requests', (r) {
        final inc = r.queryParameters['direction'] == 'incoming';
        final src = inc ? incoming : outgoing;
        final list = src.entries
            .map((e) => {'id': e.key, 'user': _user('p${e.key}', e.value)})
            .toList();
        return (
          200,
          ok({'requests': list, 'total_count': list.length, 'page': 1}),
        );
      })
      ..on('POST', '/api/friends/requests/:id/accept', (r) async {
        await acceptGate?.future;
        final id = r.uri.pathSegments[3];
        final name = incoming.remove(id);
        if (name == null) return (409, err('FRIEND_REQUEST_NOT_PENDING'));
        friends['p$id'] = name;
        return (200, ok({'id': id, 'status': 'ACCEPTED'}));
      })
      ..on('POST', '/api/friends/requests/:id/decline', (r) {
        incoming.remove(r.uri.pathSegments[3]);
        return (200, ok({'id': r.uri.pathSegments[3], 'status': 'DECLINED'}));
      })
      ..on('DELETE', '/api/friends/requests/:id', (r) {
        outgoing.remove(r.uri.pathSegments[3]);
        return (200, ok(null));
      })
      ..on('DELETE', '/api/friends/:userId', (r) {
        friends.remove(r.uri.pathSegments[2]);
        return (200, ok(null));
      })
      ..on('GET', '/api/friends/blocks', (_) {
        final list = blocks.entries
            .map((e) => {'user': _user(e.key, e.value)})
            .toList();
        return (200, ok({'blocks': list, 'total_count': list.length}));
      })
      ..on('POST', '/api/friends/blocks', (r) {
        final id = (r.data as Map)['user_id'] as String;
        final name = friends.remove(id) ?? id;
        blocks[id] = name;
        return (201, ok(null));
      })
      ..on('DELETE', '/api/friends/blocks/:userId', (r) {
        blocks.remove(r.uri.pathSegments[3]);
        return (200, ok(null));
      })
      ..on('GET', '/api/friends/search', (r) {
        if (rateLimited) {
          return (429, {'error': 'Too many requests', 'retry_after': 30});
        }
        return (
          200,
          ok({
            'users': [
              if (r.queryParameters['q'] == 'Nguyễn')
                {
                  ..._user('a', friends['a'] ?? 'An Nguyễn'),
                  'relationship': friends.containsKey('a') ? 'FRIENDS' : 'NONE',
                }
              else
                {
                  ..._user('s1', 'Lan Anh'),
                  // Quan hệ theo state server để resync nền trả đúng
                  'relationship': blocks.containsKey('s1')
                      ? 'BLOCKED_BY_ME'
                      : outgoing.containsKey('out-s1')
                      ? 'PENDING_OUT'
                      : 'NONE',
                  if (outgoing.containsKey('out-s1')) 'request_id': 'out-s1',
                },
            ],
          }),
        );
      })
      ..on('POST', '/api/friends/requests', (r) {
        final id = (r.data as Map)['user_id'] as String;
        outgoing['out-$id'] = id;
        return (201, ok({'id': 'out-$id', 'status': 'PENDING'}));
      });
  }

  final FakeBackend backend;
  final friends = <String, String>{'a': 'An Nguyễn', 'b': 'Bình Trần'};
  final incoming = <String, String>{'r1': 'Chi Lê', 'r2': 'Dũng Phạm'};
  final outgoing = <String, String>{'o1': 'Hà Vũ'};
  final blocks = <String, String>{'x': 'Xuân Mai'};
  var rateLimited = false;
  Completer<void>? acceptGate;
}

void background(WidgetTester tester) {
  for (final s in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(s);
  }
}

void foreground(WidgetTester tester) {
  for (final s in [
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(s);
  }
}

void main() {
  late FakeBackend backend;
  late _FriendsServer server;
  late FriendsRepository repo;

  setUp(() {
    backend = FakeBackend();
    server = _FriendsServer(backend);
    final dio = fakeDio(backend);
    addTearDown(() => dio.close(force: true));
    repo = FriendsRepositoryImpl(FriendsApiClient(dio));
  });

  Future<AppLocalizations> pumpScreen(
    WidgetTester tester, {
    FriendsTab tab = FriendsTab.friends,
    Locale locale = const Locale('vi'),
    Stream<FriendChange>? realtime,
    Duration? pollInterval,
  }) async {
    await tester.pumpWidget(
      studentApp(
        FriendsScreen(
          repository: repo,
          initialTab: tab,
          searchDebounce: const Duration(milliseconds: 300),
          keywordDebounce: const Duration(milliseconds: 300),
          realtimeChanges: realtime,
          pollInterval: pollInterval,
          resyncDebounce: Duration.zero,
          resyncMinGap: Duration.zero,
        ),
        locale: locale,
      ),
    );
    await tester.pumpAndSettle();
    return AppLocalizations.of(tester.element(find.byType(FriendsScreen)))!;
  }

  group('FriendsScreen', () {
    testWidgets('should list friends with summary and filter by keyword', (
      tester,
    ) async {
      final l10n = await pumpScreen(tester);
      expect(find.text(l10n.studentFriendsTabFriendsCount(2)), findsOneWidget);
      expect(find.text(l10n.studentFriendsTabRequestsCount(2)), findsOneWidget);
      expect(find.text('An Nguyễn'), findsOneWidget);
      expect(find.text('Bình Trần'), findsOneWidget);

      await tester.enterText(find.byKey(const ValueKey('friend-filter')), 'b');
      await tester.enterText(find.byKey(const ValueKey('friend-filter')), 'bì');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      final calls = backend.callsTo('GET', '/api/friends');
      expect(calls, hasLength(2));
      expect(calls.last.queryParameters['keyword'], 'bì');
      expect(find.text('An Nguyễn'), findsNothing);
      expect(find.text('Bình Trần'), findsOneWidget);
      expectNoRenderErrors(tester);
    });

    testWidgets('should unfriend after confirm and update summary', (
      tester,
    ) async {
      final l10n = await pumpScreen(tester);
      await tester.tap(find.byKey(const ValueKey('friend-menu-a')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.studentFriendUnfriend).last);
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(FilledButton, l10n.studentFriendUnfriend),
      );
      await tester.pumpAndSettle();
      expect(backend.callsTo('DELETE', '/api/friends/a'), hasLength(1));
      expect(find.text('An Nguyễn'), findsNothing);
      expect(find.text(l10n.studentFriendsTabFriendsCount(1)), findsOneWidget);
    });

    testWidgets('should block friend and show them in blocked tab', (
      tester,
    ) async {
      final l10n = await pumpScreen(tester);
      await tester.tap(find.byKey(const ValueKey('friend-menu-b')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.studentFriendBlock).last);
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(FilledButton, l10n.studentFriendBlock),
      );
      await tester.pumpAndSettle();
      expect(backend.callsTo('POST', '/api/friends/blocks').single.data, {
        'user_id': 'b',
      });
      await tester.tap(find.text(l10n.studentFriendsTabBlocked));
      await tester.pumpAndSettle();
      expect(find.text('Bình Trần'), findsOneWidget);
      expect(find.text('Xuân Mai'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('blocked-unblock-x')));
      await tester.pumpAndSettle();
      expect(backend.callsTo('DELETE', '/api/friends/blocks/x'), hasLength(1));
      expect(find.text('Xuân Mai'), findsNothing);
    });

    testWidgets('should accept once despite double tap and refresh friends', (
      tester,
    ) async {
      // Mở tab Bạn bè trước để list đã tải → accept phải làm mới list
      final l10n = await pumpScreen(tester);
      await tester.tap(find.text(l10n.studentFriendsTabRequestsCount(2)));
      await tester.pumpAndSettle();
      expect(find.text('Chi Lê'), findsOneWidget);
      final friendsCallsBefore = backend.callsTo('GET', '/api/friends').length;

      server.acceptGate = Completer<void>();
      final accept = find.byKey(const ValueKey('request-accept-r1'));
      // 2 lần tap trong cùng frame (trước khi nút kịp khoá)
      await tester.tap(accept);
      await tester.tap(accept);
      await tester.pump();
      // Nút đã khoá khi đang chạy
      expect(tester.widget<FilledButton>(accept).onPressed, isNull);
      server.acceptGate!.complete();
      await tester.pumpAndSettle();

      expect(
        backend.callsTo('POST', '/api/friends/requests/r1/accept'),
        hasLength(1),
      );
      expect(find.text('Chi Lê'), findsNothing);
      expect(find.text(l10n.studentFriendsTabRequestsCount(1)), findsOneWidget);
      expect(find.text(l10n.studentFriendsTabFriendsCount(3)), findsOneWidget);
      expect(
        backend.callsTo('GET', '/api/friends').length,
        greaterThan(friendsCallsBefore),
      );

      await tester.tap(find.byKey(const ValueKey('request-decline-r2')));
      await tester.pumpAndSettle();
      expect(
        backend.callsTo('POST', '/api/friends/requests/r2/decline'),
        hasLength(1),
      );
      expect(
        find.text(l10n.studentFriendRequestsIncomingEmpty),
        findsOneWidget,
      );
      expect(find.text(l10n.studentFriendsTabRequests), findsOneWidget);
    });

    testWidgets('should drop request already handled elsewhere', (
      tester,
    ) async {
      final l10n = await pumpScreen(tester, tab: FriendsTab.requests);
      server.incoming.remove('r1');
      await tester.tap(find.byKey(const ValueKey('request-accept-r1')));
      await tester.pumpAndSettle();
      expect(find.text('Chi Lê'), findsNothing);
      expect(find.text(l10n.studentFriendErrorRequestGone), findsOneWidget);
    });

    testWidgets('should cancel outgoing request', (tester) async {
      final l10n = await pumpScreen(tester, tab: FriendsTab.requests);
      await tester.tap(find.text(l10n.studentFriendRequestsOutgoing));
      await tester.pumpAndSettle();
      expect(find.text('Hà Vũ'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('request-cancel-o1')));
      await tester.pumpAndSettle();
      expect(
        backend.callsTo('DELETE', '/api/friends/requests/o1'),
        hasLength(1),
      );
      expect(
        find.text(l10n.studentFriendRequestsOutgoingEmpty),
        findsOneWidget,
      );
    });

    testWidgets('should search after debounce and send request', (
      tester,
    ) async {
      final l10n = await pumpScreen(tester, tab: FriendsTab.search);
      await tester.enterText(find.byKey(const ValueKey('friend-search')), 'La');
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(l10n.studentFriendSearchMinChars(3)), findsOneWidget);
      for (final q in ['Lan', 'Lan ', 'Lan A']) {
        await tester.enterText(find.byKey(const ValueKey('friend-search')), q);
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      final searches = backend.callsTo('GET', '/api/friends/search');
      expect(searches, hasLength(1));
      expect(searches.single.queryParameters['q'], 'Lan A');
      expect(find.text('Lan Anh'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('friend-rel-add')));
      await tester.pumpAndSettle();
      expect(backend.callsTo('POST', '/api/friends/requests').single.data, {
        'user_id': 's1',
      });
      expect(find.byKey(const ValueKey('friend-rel-cancel')), findsOneWidget);
      // Tóm tắt được tải lại sau action ở tab tìm kiếm
      expect(
        backend.callsTo('GET', '/api/friends/summary').length,
        greaterThanOrEqualTo(2),
      );
    });

    testWidgets('should explain rate limit and recover on retry', (
      tester,
    ) async {
      final l10n = await pumpScreen(tester, tab: FriendsTab.search);
      server.rateLimited = true;
      await tester.enterText(
        find.byKey(const ValueKey('friend-search')),
        'Lan',
      );
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      expect(find.text(l10n.studentFriendErrorRateLimited), findsOneWidget);
      server.rateLimited = false;
      await tester.tap(find.text(l10n.tryAgainButton));
      await tester.pumpAndSettle();
      expect(find.text('Lan Anh'), findsOneWidget);
    });

    testWidgets('should show error and retry when list fails', (tester) async {
      backend.reply('GET', '/api/friends', 500, err('ERR_INTERNAL'));
      final l10n = await pumpScreen(tester);
      expect(find.text(l10n.errorUnknown), findsOneWidget);
      server.backend.on(
        'GET',
        '/api/friends',
        (_) => (200, ok({'friends': <Object>[], 'total_count': 0})),
      );
      await tester.tap(find.text(l10n.tryAgainButton));
      await tester.pumpAndSettle();
      expect(find.text(l10n.studentFriendEmpty), findsOneWidget);
    });
  });

  group('FriendsScreen tab state', () {
    testWidgets('should keep search relationship after switching tabs', (
      tester,
    ) async {
      final l10n = await pumpScreen(tester, tab: FriendsTab.search);
      await tester.enterText(
        find.byKey(const ValueKey('friend-search')),
        'Lan',
      );
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('friend-rel-more')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('friend-rel-block')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(FilledButton, l10n.studentFriendBlock),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('friend-rel-unblock')), findsOneWidget);

      // Đóng dialog → resync nền chạy lại query 1 lần; đổi tab thì không
      final searches = backend.callsTo('GET', '/api/friends/search').length;
      await tester.tap(find.text(l10n.studentFriendsTabBlocked));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.studentFriendsTabSearch));
      await tester.pumpAndSettle();
      // Ô tìm còn chữ, kết quả vẫn là "đã chặn", không gọi search lại
      expect(find.widgetWithText(TextField, 'Lan'), findsOneWidget);
      expect(find.byKey(const ValueKey('friend-rel-unblock')), findsOneWidget);
      expect(find.byKey(const ValueKey('friend-rel-add')), findsNothing);
      expect(
        backend.callsTo('GET', '/api/friends/search'),
        hasLength(searches),
      );
    });

    testWidgets('should update search result after unfriend in friends tab', (
      tester,
    ) async {
      final l10n = await pumpScreen(tester, tab: FriendsTab.search);
      await tester.enterText(
        find.byKey(const ValueKey('friend-search')),
        'Nguyễn',
      );
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('friend-rel-friends')), findsOneWidget);

      await tester.tap(find.text(l10n.studentFriendsTabFriendsCount(2)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('friend-menu-a')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.studentFriendUnfriend).last);
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(FilledButton, l10n.studentFriendUnfriend),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text(l10n.studentFriendsTabSearch));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('friend-rel-add')), findsOneWidget);
      expect(find.byKey(const ValueKey('friend-rel-friends')), findsNothing);
    });

    testWidgets('should keep filter text and request segment across tabs', (
      tester,
    ) async {
      final l10n = await pumpScreen(tester);
      await tester.enterText(find.byKey(const ValueKey('friend-filter')), 'bì');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.studentFriendsTabRequestsCount(2)));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.studentFriendRequestsOutgoing));
      await tester.pumpAndSettle();
      expect(find.text('Hà Vũ'), findsOneWidget);

      await tester.tap(find.text(l10n.studentFriendsTabFriendsCount(2)));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextField, 'bì'), findsOneWidget);
      expect(find.text('An Nguyễn'), findsNothing);
      expect(find.text('Bình Trần'), findsOneWidget);

      await tester.tap(find.text(l10n.studentFriendsTabRequestsCount(2)));
      await tester.pumpAndSettle();
      expect(find.text('Hà Vũ'), findsOneWidget);
      expect(find.text('Chi Lê'), findsNothing);
    });
  });

  group('FriendsScreen live refresh', () {
    testWidgets('should refresh requests and summary on friend_request', (
      tester,
    ) async {
      final realtime = StreamController<FriendChange>.broadcast();
      addTearDown(realtime.close);
      final l10n = await pumpScreen(
        tester,
        tab: FriendsTab.requests,
        realtime: realtime.stream,
      );
      server.incoming['r3'] = 'Giang Hồ';
      realtime.add(const FriendChange(FriendChangeKind.requestReceived));
      await tester.pumpAndSettle();
      expect(find.text('Giang Hồ'), findsOneWidget);
      expect(find.text(l10n.studentFriendsTabRequestsCount(3)), findsOneWidget);
    });

    testWidgets('should refresh friends and outgoing on friend_accepted', (
      tester,
    ) async {
      final realtime = StreamController<FriendChange>.broadcast();
      addTearDown(realtime.close);
      final l10n = await pumpScreen(tester, realtime: realtime.stream);
      server.outgoing.remove('o1');
      server.friends['po1'] = 'Hà Vũ';
      realtime.add(
        const FriendChange(FriendChangeKind.requestAccepted, userId: 'po1'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Hà Vũ'), findsOneWidget);
      expect(find.text(l10n.studentFriendsTabFriendsCount(3)), findsOneWidget);
    });

    testWidgets('should poll open tabs while screen is open', (tester) async {
      final l10n = await pumpScreen(
        tester,
        pollInterval: const Duration(seconds: 60),
      );
      // Người kia huỷ kết bạn: backend không phát sự kiện
      server.friends.remove('a');
      await tester.pump(const Duration(seconds: 61));
      await tester.pumpAndSettle();
      expect(find.text('An Nguyễn'), findsNothing);
      expect(find.text(l10n.studentFriendsTabFriendsCount(1)), findsOneWidget);
      // Tab chưa mở không bị poll
      expect(backend.callsTo('GET', '/api/friends/blocks'), isEmpty);
      await tester.pumpWidget(const SizedBox());
      final after = backend.callsTo('GET', '/api/friends/summary').length;
      await tester.pump(const Duration(seconds: 61));
      // Rời màn → dừng poll
      expect(backend.callsTo('GET', '/api/friends/summary'), hasLength(after));
    });

    testWidgets('should resync on app resume', (tester) async {
      final l10n = await pumpScreen(tester);
      server.incoming['r3'] = 'Giang Hồ';
      background(tester);
      foreground(tester);
      await tester.pump();
      await tester.pumpAndSettle();
      expect(find.text(l10n.studentFriendsTabRequestsCount(3)), findsOneWidget);
    });

    testWidgets('should not poll while app is in background', (tester) async {
      await pumpScreen(tester, pollInterval: const Duration(seconds: 60));
      final before = backend.callsTo('GET', '/api/friends/summary').length;
      background(tester);
      await tester.pump(const Duration(seconds: 130));
      expect(backend.callsTo('GET', '/api/friends/summary'), hasLength(before));
      foreground(tester);
      await tester.pump();
      await tester.pumpAndSettle();
      // Quay lại → resync đúng 1 lần
      expect(
        backend.callsTo('GET', '/api/friends/summary'),
        hasLength(before + 1),
      );
    });

    testWidgets('should not poll while another route covers screen', (
      tester,
    ) async {
      await pumpScreen(tester, pollInterval: const Duration(seconds: 60));
      final nav = tester.state<NavigatorState>(find.byType(Navigator));
      unawaited(
        nav.push(
          MaterialPageRoute<void>(
            builder: (_) => const Scaffold(body: Text('X')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final before = backend.callsTo('GET', '/api/friends/summary').length;
      await tester.pump(const Duration(seconds: 130));
      expect(backend.callsTo('GET', '/api/friends/summary'), hasLength(before));
      nav.pop();
      await tester.pumpAndSettle();
      expect(
        backend.callsTo('GET', '/api/friends/summary'),
        hasLength(before + 1),
      );
    });

    testWidgets('should keep loaded pages on poll', (tester) async {
      for (var i = 0; i < 25; i++) {
        server.friends['m$i'] = 'Bạn số $i';
      }
      // Fake phân trang theo page/limit
      backend.on('GET', '/api/friends', (r) {
        final page = r.queryParameters['page'] as int;
        final all = server.friends.entries.toList();
        final slice = all
            .skip((page - 1) * 20)
            .take(20)
            .map(
              (e) => {
                'friendship_id': 'f${e.key}',
                'user': _user(e.key, e.value),
              },
            );
        return (
          200,
          ok({
            'friends': slice.toList(),
            'total_count': all.length,
            'page': page,
          }),
        );
      });
      final l10n = await pumpScreen(
        tester,
        pollInterval: const Duration(seconds: 60),
      );
      await tester.scrollUntilVisible(
        find.text(l10n.studentFriendLoadMore),
        300,
        scrollable: find
            .descendant(
              of: find.byType(RefreshIndicator),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.tap(find.text(l10n.studentFriendLoadMore));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 61));
      await tester.pumpAndSettle();
      // Vẫn còn item trang 2 sau poll, không hiện lại "Xem thêm"
      await tester.scrollUntilVisible(
        find.text('Bạn số 24'),
        300,
        scrollable: find
            .descendant(
              of: find.byType(RefreshIndicator),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(find.text('Bạn số 24'), findsOneWidget);
      expect(find.text(l10n.studentFriendLoadMore), findsNothing);
      expect(
        backend
            .callsTo('GET', '/api/friends')
            .where((r) => r.queryParameters['page'] == 1),
        hasLength(2),
      );
    });
  });

  group('FriendsScreen layout', () {
    for (final locale in const [Locale('vi'), Locale('en')]) {
      for (final entry in kStudentViewports.entries) {
        testWidgets('should render all tabs at ${entry.key} text scale 2 '
            '(${locale.languageCode})', (tester) async {
          setViewport(tester, entry.value, textScale: 2);
          for (final tab in FriendsTab.values) {
            await tester.pumpWidget(const SizedBox());
            await pumpScreen(tester, tab: tab, locale: locale);
            if (tab == FriendsTab.search) {
              await tester.enterText(
                find.byKey(const ValueKey('friend-search')),
                'Lan',
              );
              await tester.pump(const Duration(milliseconds: 350));
              await tester.pumpAndSettle();
              expect(find.text('Lan Anh'), findsOneWidget);
            }
            expectNoRenderErrors(tester);
          }
        });
      }
    }
  });
}
