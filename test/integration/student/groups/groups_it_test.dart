@Timeout(Duration(seconds: 180))
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/data/groups/groups_api_client.dart';
import 'package:study/features/student/data/groups/groups_repository.dart';
import 'package:study/features/student/presentation/groups/group_detail_screen.dart';
import 'package:study/features/student/presentation/groups/groups_screen.dart';
import 'package:study/features/student/presentation/groups/open_groups.dart';
import 'package:study/l10n/app_localizations.dart';

import '../support/student_it_harness.dart';

const _me = '00000000-0000-4000-8000-000000000099';
const _pub = '00000000-0000-4000-8000-000000000001';
const _pri = '00000000-0000-4000-8000-000000000002';
const _own = '00000000-0000-4000-8000-000000000003';
const _sec = '00000000-0000-4000-8000-000000000004';
const _u1 = '00000000-0000-4000-8000-000000000005';
const _u2 = '00000000-0000-4000-8000-000000000006';
const _u3 = '00000000-0000-4000-8000-000000000007';
const _u4 = '00000000-0000-4000-8000-000000000008';
const _u5 = '00000000-0000-4000-8000-000000000009';
const _u6 = '00000000-0000-4000-8000-000000000010';
const _u7 = '00000000-0000-4000-8000-000000000011';
const _u8 = '00000000-0000-4000-8000-000000000012';
const _req1 = '00000000-0000-4000-8000-000000000013';
const _reqMe = '00000000-0000-4000-8000-000000000014';

class _FakeGroup {
  _FakeGroup(this.id, this.name, this.privacy, {this.description});

  final String id;
  final String name;
  final String privacy;
  final String? description;
  final members = <String, String>{}; // userId → role
  final requests = <String, String>{}; // requestId → userId
  int maxMembers = 50;

  String get slug => 'slug-$id';

  Map<String, Object?> json() {
    final role = members[_me];
    final pending = requests.entries.where((e) => e.value == _me).firstOrNull;
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'description': ?description,
      'privacy': privacy,
      'type': 'STUDY_GROUP',
      'member_count': members.length,
      'max_members': maxMembers,
      'my_role': ?role,
      if (role != null) 'conversation': {'id': 'conv-$id'},
      if (role == null && pending != null)
        'my_join_request': {'id': pending.key, 'status': 'PENDING'},
    };
  }
}

/// Backend nhóm giả có state: thành viên/yêu cầu đổi theo action.
class _GroupsServer {
  _GroupsServer(this.backend) {
    groups[_pub]!.members.addAll({_u1: 'OWNER', _u2: 'MEMBER'});
    groups[_pri]!.members.addAll({_u3: 'OWNER'});
    groups[_own]!
      ..members.addAll({_me: 'OWNER', _u4: 'ADMIN', _u5: 'MEMBER'})
      ..requests[_req1] = _u6;
    backend
      ..on('GET', '/api/groups', (r) {
        final kw = (r.queryParameters['keyword'] as String?)?.toLowerCase();
        final privacy = r.queryParameters['privacy'];
        final list = groups.values
            .where((g) => privacy == null || g.privacy == privacy)
            .where((g) => kw == null || g.name.toLowerCase().contains(kw))
            .map((g) => g.json())
            .toList();
        return (200, ok({'groups': list, 'total_count': list.length}));
      })
      ..on('GET', '/api/groups/me/joined', (_) {
        final list = groups.values
            .where((g) => g.members.containsKey(_me))
            .map((g) => g.json())
            .toList();
        return (200, ok({'groups': list, 'total_count': list.length}));
      })
      ..on('GET', '/api/groups/me/owned', (_) {
        final list = groups.values
            .where((g) => g.members[_me] == 'OWNER')
            .map((g) => g.json())
            .toList();
        return (200, ok({'groups': list, 'total_count': list.length}));
      })
      ..on('GET', '/api/groups/:slug', (r) {
        final slug = r.uri.pathSegments[2];
        final g = groups.values.where((g) => g.slug == slug).firstOrNull;
        if (g == null) return (404, {'message': 'group not found'});
        return (200, ok(g.json()));
      })
      ..on('POST', '/api/groups/:id/join', (r) {
        final g = groups[r.uri.pathSegments[2]]!;
        if (g.members.length >= g.maxMembers) {
          return (400, err('GROUP_FULL', 'group is full'));
        }
        if (g.privacy == 'PUBLIC') {
          g.members[_me] = 'MEMBER';
          return (200, ok({'status': 'joined'}));
        }
        joinMessages.add((r.data as Map)['message'] as String?);
        g.requests[_reqMe] = _me;
        return (200, ok({'status': 'pending', 'request_id': _reqMe}));
      })
      ..on('DELETE', '/api/groups/:id/join-request', (r) {
        final g = groups[r.uri.pathSegments[2]];
        final mine = g?.requests.entries
            .where((e) => e.value == _me)
            .firstOrNull;
        if (g == null || mine == null) {
          return (
            404,
            err('GROUP_JOIN_REQUEST_NOT_FOUND', 'join request not found'),
          );
        }
        g.requests.remove(mine.key);
        return (200, {'message': 'Join request cancelled'});
      })
      ..on('POST', '/api/groups/:id/leave', (r) {
        final g = groups[r.uri.pathSegments[2]]!;
        g.members.remove(_me);
        return (200, {'message': 'Left group successfully'});
      })
      ..on('GET', '/api/groups/:id/members', (r) {
        final g = groups[r.uri.pathSegments[2]]!;
        final list = g.members.entries
            .map(
              (e) => {
                'user_id': e.key,
                'user_name': 'user_${e.key}',
                'full_name': 'Tên ${e.key}',
                'role': e.value,
                'status': 'ACTIVE',
              },
            )
            .toList();
        return (200, ok({'members': list, 'total_count': list.length}));
      })
      ..on('DELETE', '/api/groups/:id/members/:userId', (r) {
        groups[r.uri.pathSegments[2]]!.members.remove(r.uri.pathSegments[4]);
        return (200, {'message': 'ok'});
      })
      ..on('GET', '/api/groups/:id/requests', (r) {
        final g = groups[r.uri.pathSegments[2]]!;
        final list = g.requests.entries
            .map(
              (e) => {
                'id': e.key,
                'group_id': g.id,
                'user_id': e.value,
                'user_name': 'user_${e.value}',
                'message': 'Cho em vào với',
                'status': 'PENDING',
              },
            )
            .toList();
        return (200, ok({'requests': list, 'total_count': list.length}));
      })
      ..on('POST', '/api/groups/:id/requests/:requestId/approve', (r) {
        final g = groups[r.uri.pathSegments[2]]!;
        final user = g.requests.remove(r.uri.pathSegments[4]);
        if (user == null) return (400, {'message': 'request is not pending'});
        g.members[user] = 'MEMBER';
        return (200, {'message': 'Join request approved'});
      });
  }

  final FakeBackend backend;
  final groups = <String, _FakeGroup>{
    _pub: _FakeGroup(
      _pub,
      'Nhóm Toán 12',
      'PUBLIC',
      description: 'Ôn thi THPT môn Toán',
    ),
    _pri: _FakeGroup(_pri, 'Nhóm Lý riêng', 'PRIVATE'),
    _own: _FakeGroup(_own, 'Nhóm của mình', 'PRIVATE'),
  };
  final joinMessages = <String?>[];
}

void main() {
  late FakeBackend backend;
  late _GroupsServer server;
  late GroupsDeps deps;
  late List<String> openedChats;

  setUp(() {
    backend = FakeBackend();
    server = _GroupsServer(backend);
    final dio = fakeDio(backend);
    addTearDown(() => dio.close(force: true));
    openedChats = [];
    deps = GroupsDeps(
      repository: GroupsRepositoryImpl(GroupsApiClient(dio)),
      viewerId: _me,
      keywordDebounce: const Duration(milliseconds: 300),
      openChat: (_, id) async => openedChats.add(id),
      openProfile: (_, _) async {},
    );
  });

  Future<AppLocalizations> pump(
    WidgetTester tester,
    Widget screen, {
    Locale locale = const Locale('vi'),
  }) async {
    await tester.pumpWidget(studentApp(screen, locale: locale));
    await tester.pumpAndSettle();
    return AppLocalizations.of(tester.element(find.byWidget(screen)))!;
  }

  Future<AppLocalizations> pumpDetail(WidgetTester tester, String id) => pump(
    tester,
    GroupDetailScreen(deps: deps, slug: server.groups[id]!.slug),
  );

  group('GroupsScreen', () {
    testWidgets('should list groups and filter by keyword and privacy', (
      tester,
    ) async {
      final l10n = await pump(tester, GroupsScreen(deps: deps));
      expect(find.text('Nhóm Toán 12'), findsOneWidget);
      expect(find.text('Nhóm Lý riêng'), findsOneWidget);

      await tester.enterText(find.byKey(const ValueKey('group-search')), 't');
      await tester.enterText(
        find.byKey(const ValueKey('group-search')),
        'toán',
      );
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      final calls = backend.callsTo('GET', '/api/groups');
      expect(calls, hasLength(2));
      expect(calls.last.queryParameters['keyword'], 'toán');
      expect(find.text('Nhóm Lý riêng'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('group-filter-PRIVATE')));
      await tester.pumpAndSettle();
      expect(
        backend.callsTo('GET', '/api/groups').last.queryParameters['privacy'],
        'PRIVATE',
      );
      expect(find.text(l10n.studentGroupEmptyFiltered), findsOneWidget);
    });

    testWidgets('should keep search text after switching tabs', (tester) async {
      final l10n = await pump(tester, GroupsScreen(deps: deps));
      await tester.enterText(find.byKey(const ValueKey('group-search')), 'lý');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.studentGroupTabMine));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.studentGroupTabDiscover));
      await tester.pumpAndSettle();
      final field = tester.widget<EditableText>(
        find.descendant(
          of: find.byKey(const ValueKey('group-search')),
          matching: find.byType(EditableText),
        ),
      );
      expect(field.controller.text, 'lý');
      expect(find.text('Nhóm Lý riêng'), findsOneWidget);
    });

    testWidgets('should show joined and owned groups in my groups tab', (
      tester,
    ) async {
      final l10n = await pump(tester, GroupsScreen(deps: deps));
      await tester.tap(find.text(l10n.studentGroupTabMine));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('mine-$_own')), findsOneWidget);
      await tester.tap(find.text(l10n.studentGroupMineOwned));
      await tester.pumpAndSettle();
      expect(backend.callsTo('GET', '/api/groups/me/owned'), hasLength(1));
      expect(find.byKey(const ValueKey('mine-$_own')), findsOneWidget);
    });

    testWidgets('should refresh lists after joining from detail', (
      tester,
    ) async {
      final l10n = await pump(tester, GroupsScreen(deps: deps));
      await tester.tap(find.text('Nhóm Toán 12'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('group-join')));
      await tester.pumpAndSettle();
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      expect(backend.callsTo('GET', '/api/groups'), hasLength(2));
      expect(find.text(l10n.studentGroupRoleMember), findsWidgets);
    });

    for (final entry in kStudentViewports.entries) {
      testWidgets('should render without overflow on ${entry.key} at 2x', (
        tester,
      ) async {
        setViewport(tester, entry.value, textScale: 2);
        await pump(tester, GroupsScreen(deps: deps));
        expectNoRenderErrors(tester);
        await tester.tap(find.byType(Tab).last);
        await tester.pumpAndSettle();
        expectNoRenderErrors(tester);
      });
    }

    testWidgets('should render English labels', (tester) async {
      await pump(tester, GroupsScreen(deps: deps), locale: const Locale('en'));
      expect(find.text('Study groups'), findsOneWidget);
      expect(find.text('Discover'), findsOneWidget);
    });
  });

  group('GroupDetailScreen', () {
    testWidgets('should join public group then open group chat', (
      tester,
    ) async {
      final l10n = await pumpDetail(tester, _pub);
      expect(find.text('Ôn thi THPT môn Toán'), findsOneWidget);
      expect(find.text(l10n.studentGroupMemberCountMax(2, 50)), findsWidgets);
      expect(find.byKey(const ValueKey('group-chat')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('group-join')));
      await tester.pump();
      // Đang chạy → khoá nút
      await tester.tap(find.byKey(const ValueKey('group-join')));
      await tester.pumpAndSettle();
      expect(backend.callsTo('POST', '/api/groups/$_pub/join'), hasLength(1));
      expect(find.text(l10n.studentGroupJoinedToast), findsOneWidget);
      expect(find.text(l10n.studentGroupMemberCountMax(3, 50)), findsWidgets);

      await tester.tap(find.byKey(const ValueKey('group-chat')));
      await tester.pumpAndSettle();
      expect(openedChats, ['conv-$_pub']);
    });

    testWidgets('should send join request with message for private group', (
      tester,
    ) async {
      final l10n = await pumpDetail(tester, _pri);
      expect(find.text(l10n.studentGroupMembersHidden), findsOneWidget);
      expect(find.byKey(const ValueKey('group-view-members')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('group-request')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('group-confirm-input')),
        '  em học lớp 12 ',
      );
      await tester.tap(find.byKey(const ValueKey('group-confirm-ok')));
      await tester.pumpAndSettle();
      expect(server.joinMessages, ['em học lớp 12']);
      expect(find.byKey(const ValueKey('group-requested')), findsOneWidget);
      expect(find.byKey(const ValueKey('group-request')), findsNothing);
    });

    testWidgets('should cancel pending join request after confirm', (
      tester,
    ) async {
      server.groups[_pri]!.requests[_reqMe] = _me;
      final l10n = await pumpDetail(tester, _pri);
      expect(find.byKey(const ValueKey('group-requested')), findsOneWidget);

      // Huỷ dialog → không gọi API
      await tester.tap(find.byKey(const ValueKey('group-cancel-request')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.cancel));
      await tester.pumpAndSettle();
      expect(
        backend.callsTo('DELETE', '/api/groups/$_pri/join-request'),
        isEmpty,
      );

      await tester.tap(find.byKey(const ValueKey('group-cancel-request')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('group-confirm-ok')));
      await tester.pumpAndSettle();
      expect(
        backend.callsTo('DELETE', '/api/groups/$_pri/join-request'),
        hasLength(1),
      );
      expect(find.text(l10n.studentGroupRequestCancelledToast), findsOneWidget);
      expect(find.byKey(const ValueKey('group-requested')), findsNothing);
      expect(find.byKey(const ValueKey('group-request')), findsOneWidget);
    });

    testWidgets('should refresh state when request is already handled', (
      tester,
    ) async {
      server.groups[_pri]!.requests[_reqMe] = _me;
      final l10n = await pumpDetail(tester, _pri);
      // Chủ nhóm đã duyệt trong lúc màn đang mở
      server.groups[_pri]!
        ..requests.remove(_reqMe)
        ..members[_me] = 'MEMBER';

      await tester.tap(find.byKey(const ValueKey('group-cancel-request')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('group-confirm-ok')));
      await tester.pumpAndSettle();

      expect(find.text(l10n.studentGroupErrorRequestNotFound), findsOneWidget);
      expect(find.byKey(const ValueKey('group-cancel-request')), findsNothing);
      expect(find.byKey(const ValueKey('group-leave')), findsOneWidget);
    });

    testWidgets('should not request when dialog is cancelled', (tester) async {
      final l10n = await pumpDetail(tester, _pri);
      await tester.tap(find.byKey(const ValueKey('group-request')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.cancel));
      await tester.pumpAndSettle();
      expect(backend.callsTo('POST', '/api/groups/$_pri/join'), isEmpty);
    });

    testWidgets('should leave group only after confirm', (tester) async {
      server.groups[_pub]!.members[_me] = 'MEMBER';
      final l10n = await pumpDetail(tester, _pub);
      await tester.tap(find.byKey(const ValueKey('group-leave')));
      await tester.pumpAndSettle();
      expect(find.text(l10n.studentGroupLeaveTitle), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('group-confirm-ok')));
      await tester.pumpAndSettle();
      expect(backend.callsTo('POST', '/api/groups/$_pub/leave'), hasLength(1));
      expect(find.text(l10n.studentGroupLeftToast), findsOneWidget);
      expect(find.byKey(const ValueKey('group-join')), findsOneWidget);
      expect(find.byKey(const ValueKey('group-chat')), findsNothing);
    });

    testWidgets('should show owner note instead of leave button', (
      tester,
    ) async {
      await pumpDetail(tester, _own);
      expect(find.byKey(const ValueKey('group-owner-note')), findsOneWidget);
      expect(find.byKey(const ValueKey('group-leave')), findsNothing);
      expect(find.byKey(const ValueKey('group-chat')), findsOneWidget);
    });

    testWidgets('should map GROUP_FULL error to localized message', (
      tester,
    ) async {
      backend.reply(
        'POST',
        '/api/groups/$_pub/join',
        400,
        err('GROUP_FULL', 'group is full'),
      );
      final l10n = await pumpDetail(tester, _pub);
      await tester.tap(find.byKey(const ValueKey('group-join')));
      await tester.pumpAndSettle();
      expect(find.text(l10n.studentGroupErrorFull), findsOneWidget);
    });

    testWidgets('should show not found for missing group', (tester) async {
      final screen = GroupDetailScreen(deps: deps, slug: 'missing');
      final l10n = await pump(tester, screen);
      expect(find.text(l10n.studentGroupNotFound), findsOneWidget);
    });

    testWidgets('should list members with roles', (tester) async {
      final l10n = await pumpDetail(tester, _pub);
      await tester.tap(find.byKey(const ValueKey('group-view-members')));
      await tester.pumpAndSettle();
      expect(find.text('Tên $_u1'), findsOneWidget);
      expect(find.text(l10n.studentGroupRoleOwner), findsOneWidget);
      // Không phải quản trị → không có menu thao tác
      expect(find.byKey(const ValueKey('member-menu-$_u2')), findsNothing);
    });

    testWidgets('should let owner remove member after confirm', (tester) async {
      final l10n = await pumpDetail(tester, _own);
      await tester.tap(find.byKey(const ValueKey('group-view-members')));
      await tester.pumpAndSettle();
      // Không thao tác lên chính mình
      expect(find.byKey(const ValueKey('member-menu-$_me')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('member-menu-$_u5')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.studentGroupRemove).last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('group-confirm-ok')));
      await tester.pumpAndSettle();
      expect(
        backend.callsTo('DELETE', '/api/groups/$_own/members/$_u5'),
        hasLength(1),
      );
      expect(find.text('Tên $_u5'), findsNothing);
      expect(find.text(l10n.studentGroupRemovedToast), findsOneWidget);
    });

    testWidgets('should let owner approve join request', (tester) async {
      final l10n = await pumpDetail(tester, _own);
      await tester.tap(find.byKey(const ValueKey('group-view-requests')));
      await tester.pumpAndSettle();
      expect(find.text('Cho em vào với'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('request-approve-$_req1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('group-confirm-ok')));
      await tester.pumpAndSettle();
      expect(find.text(l10n.studentGroupApprovedToast), findsOneWidget);
      expect(find.text(l10n.studentGroupRequestsEmpty), findsOneWidget);
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      // Quay lại chi tiết → số thành viên cập nhật
      expect(find.text(l10n.studentGroupMemberCountMax(4, 50)), findsWidgets);
    });

    testWidgets('should hide manage menu on other admins for admin viewer', (
      tester,
    ) async {
      server.groups[_pri]!.members.addAll({_me: 'ADMIN', _u7: 'ADMIN'});
      server.groups[_pri]!.members[_u8] = 'MEMBER';
      await pumpDetail(tester, _pri);
      // ADMIN nhóm PRIVATE vẫn duyệt yêu cầu
      expect(find.byKey(const ValueKey('group-view-requests')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('group-view-members')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('member-menu-$_u7')), findsNothing);
      expect(find.byKey(const ValueKey('member-menu-$_u3')), findsNothing);
      expect(find.byKey(const ValueKey('member-menu-$_u8')), findsOneWidget);
    });

    testWidgets(
      'should hide requests entry for plain member and public group',
      (tester) async {
        server.groups[_pri]!.members[_me] = 'MEMBER';
        await pumpDetail(tester, _pri);
        expect(find.byKey(const ValueKey('group-view-requests')), findsNothing);
        server.groups[_pub]!.members[_me] = 'OWNER';
        await pumpDetail(tester, _pub);
        expect(find.byKey(const ValueKey('group-view-requests')), findsNothing);
      },
    );

    testWidgets('should close detail after leaving a secret group', (
      tester,
    ) async {
      final g = _FakeGroup(_sec, 'Nhóm bí mật', 'SECRET');
      g.members[_me] = 'MEMBER';
      server.groups[_sec] = g;
      // SECRET: người ngoài nhận 404
      backend.on('GET', '/api/groups/slug-$_sec', (_) {
        if (!g.members.containsKey(_me)) {
          return (404, {'message': 'group not found'});
        }
        return (200, ok(g.json()));
      });
      late AppLocalizations l10n;
      await tester.pumpWidget(
        studentApp(
          Builder(
            builder: (context) {
              l10n = AppLocalizations.of(context)!;
              return Scaffold(
                body: TextButton(
                  onPressed: () => pushGroupDetail(context, deps, g.slug),
                  child: const Text('open'),
                ),
              );
            },
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('group-leave')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('group-confirm-ok')));
      await tester.pumpAndSettle();
      expect(find.byType(GroupDetailScreen), findsNothing);
      expect(find.text(l10n.studentGroupNotFound), findsNothing);
      expect(find.text(l10n.studentGroupLeftToast), findsOneWidget);
    });

    for (final entry in kStudentViewports.entries) {
      testWidgets('should render detail on ${entry.key} at 2x', (tester) async {
        setViewport(tester, entry.value, textScale: 2);
        await pumpDetail(tester, _own);
        expectNoRenderErrors(tester);
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey('group-view-members')),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('group-view-members')));
        await tester.pumpAndSettle();
        expectNoRenderErrors(tester);
      });
    }
  });
}
