@Timeout(Duration(seconds: 180))
library;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/bloc/groups/group_invite_cubit.dart';
import 'package:study/features/student/data/friends/friend_models.dart';
import 'package:study/features/student/data/friends/friends_api_client.dart';
import 'package:study/features/student/data/friends/friends_repository.dart';
import 'package:study/features/student/data/groups/group_models.dart';
import 'package:study/features/student/data/groups/groups_api_client.dart';
import 'package:study/features/student/data/groups/groups_repository.dart';
import 'package:study/features/student/presentation/groups/group_detail_screen.dart';
import 'package:study/features/student/presentation/groups/group_form_screen.dart';
import 'package:study/features/student/presentation/groups/group_invite_screen.dart';
import 'package:study/features/student/presentation/groups/groups_screen.dart';
import 'package:study/features/student/presentation/groups/open_groups.dart';
import 'package:study/l10n/app_localizations.dart';

import '../support/student_it_harness.dart';

const _me = '00000000-0000-4000-8000-000000000099';
const _g1 = '00000000-0000-4000-8000-000000000001';
const _u4 = '00000000-0000-4000-8000-000000000002';
const _u5 = '00000000-0000-4000-8000-000000000003';
const _b1 = '00000000-0000-4000-8000-000000000004';
const _f1 = '00000000-0000-4000-8000-000000000005';

/// Backend nhóm giả cho G4: một nhóm `g1`, vai của người xem đổi theo test.
class _AdminServer {
  _AdminServer(this.backend) {
    backend
      ..on('GET', '/api/groups', (_) => (200, ok({'groups': <Object>[]})))
      ..on('GET', '/api/groups/me/joined', (_) {
        return (200, ok({'groups': <Object>[]}));
      })
      ..on('GET', '/api/groups/:slug', (r) {
        if (deleted || r.uri.pathSegments[2] != slug) {
          return (404, {'message': 'group not found'});
        }
        return (200, ok(json()));
      })
      ..on('POST', '/api/groups', (r) {
        final body = r.data as Map;
        name = body['name'] as String;
        privacy = body['privacy'] as String;
        maxMembers = body['max_members'] as int;
        slug = 'new-slug';
        members
          ..clear()
          ..[_me] = 'OWNER';
        return (201, ok(json()));
      })
      ..on('PUT', '/api/groups/:id', (r) {
        final body = r.data as Map;
        updates.add(Map.of(body));
        name = body['name'] as String? ?? name;
        privacy = body['privacy'] as String? ?? privacy;
        maxMembers = body['max_members'] as int? ?? maxMembers;
        return (200, ok(json()));
      })
      ..on('DELETE', '/api/groups/:id', (_) {
        deleted = true;
        return (200, {'message': 'Group deleted successfully'});
      })
      ..on('GET', '/api/groups/:id/members', (r) {
        final isBanned = r.queryParameters['status'] == 'BANNED';
        final source = isBanned
            ? {for (final b in banned) b: 'MEMBER'}
            : members;
        final list = source.entries
            .map(
              (e) => {
                'user_id': e.key,
                'user_name': 'user_${e.key}',
                'full_name': 'Tên ${e.key}',
                'role': e.value,
              },
            )
            .toList();
        return (200, ok({'members': list, 'total_count': list.length}));
      })
      ..on('PUT', '/api/groups/:id/members/:userId/role', (r) {
        members[r.uri.pathSegments[4]] = (r.data as Map)['role'] as String;
        return (200, {'message': 'ok'});
      })
      ..on('POST', '/api/groups/:id/members/:userId/unban', (r) {
        banned.remove(r.uri.pathSegments[4]);
        return (200, {'message': 'ok'});
      })
      ..on('POST', '/api/groups/:id/members/invite', (r) {
        final ids = ((r.data as Map)['user_ids'] as List).cast<String>();
        final invited = <String>[];
        final rejected = <Map<String, String>>[];
        for (final id in ids) {
          if (members.containsKey(id)) {
            rejected.add({'user_id': id, 'code': 'GROUP_ALREADY_MEMBER'});
          } else {
            members[id] = 'MEMBER';
            invited.add(id);
          }
        }
        return (200, ok({'invited': invited, 'rejected': rejected}));
      })
      ..on('GET', '/api/friends', (_) {
        final list = [
          for (final id in [_f1, _u5])
            {
              'friendship_id': 'fs-$id',
              'user': {
                'user_id': id,
                'user_name': 'n_$id',
                'full_name': 'Bạn $id',
              },
            },
        ];
        return (200, ok({'friends': list, 'total_count': list.length}));
      });
  }

  final FakeBackend backend;
  var name = 'Nhóm quản trị';
  var slug = '$_g1-slug';
  var privacy = 'PRIVATE';
  var maxMembers = 50;
  var deleted = false;
  final members = <String, String>{_me: 'OWNER', _u4: 'ADMIN', _u5: 'MEMBER'};
  final banned = <String>{_b1};
  final updates = <Map<Object?, Object?>>[];

  Map<String, Object?> json() => {
    'id': _g1,
    'name': name,
    'slug': slug,
    'privacy': privacy,
    'type': 'STUDY_GROUP',
    'member_count': members.length,
    'max_members': maxMembers,
    'my_role': ?members[_me],
    if (members.containsKey(_me)) 'conversation': {'id': 'conv-$_g1'},
  };
}

void main() {
  late FakeBackend backend;
  late _AdminServer server;
  late GroupsDeps deps;

  setUp(() {
    backend = FakeBackend();
    server = _AdminServer(backend);
    final dio = fakeDio(backend);
    addTearDown(() => dio.close(force: true));
    deps = GroupsDeps(
      repository: GroupsRepositoryImpl(GroupsApiClient(dio)),
      friendsRepository: FriendsRepositoryImpl(FriendsApiClient(dio)),
      viewerId: _me,
      keywordDebounce: const Duration(milliseconds: 300),
      openChat: (_, _) async {},
      openProfile: (_, _) async {},
    );
  });

  /// Màn gốc có Scaffold để snackbar còn hiện sau khi pop.
  Future<AppLocalizations> pumpHost(
    WidgetTester tester,
    Widget Function(BuildContext) open, {
    Locale locale = const Locale('vi'),
  }) async {
    late AppLocalizations l10n;
    await tester.pumpWidget(
      studentApp(
        Builder(
          builder: (context) {
            l10n = AppLocalizations.of(context)!;
            return Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute<Object?>(builder: open)),
                child: const Text('open'),
              ),
            );
          },
        ),
        locale: locale,
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return l10n;
  }

  Future<AppLocalizations> pumpDetail(WidgetTester tester) =>
      pumpHost(tester, (_) => GroupDetailScreen(deps: deps, slug: server.slug));

  Future<void> openMenu(WidgetTester tester, String label) async {
    await tester.tap(find.byKey(const ValueKey('group-admin-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
  }

  group('Group admin menu', () {
    late AppLocalizations l10n;

    Future<Set<String>> menuItems(WidgetTester tester, String role) async {
      server.members[_me] = role;
      l10n = await pumpDetail(tester);
      final menu = find.byKey(const ValueKey('group-admin-menu'));
      if (menu.evaluate().isEmpty) return {};
      await tester.tap(menu);
      await tester.pumpAndSettle();
      return {
        for (final label in [
          l10n.studentGroupEdit,
          l10n.studentGroupInvite,
          l10n.studentGroupBanned,
          l10n.studentGroupDelete,
        ])
          if (find.text(label).evaluate().isNotEmpty) label,
      };
    }

    testWidgets('should show every action for owner', (tester) async {
      final items = await menuItems(tester, 'OWNER');
      expect(items, hasLength(4));
    });

    testWidgets('should hide delete for admin', (tester) async {
      final items = await menuItems(tester, 'ADMIN');
      expect(items, {
        l10n.studentGroupEdit,
        l10n.studentGroupInvite,
        l10n.studentGroupBanned,
      });
    });

    testWidgets('should only allow invite for moderator', (tester) async {
      final items = await menuItems(tester, 'MODERATOR');
      expect(items, {l10n.studentGroupInvite});
    });

    testWidgets('should hide menu for plain member', (tester) async {
      expect(await menuItems(tester, 'MEMBER'), isEmpty);
    });
  });

  group('GroupFormScreen', () {
    testWidgets('should create group from FAB and open its detail', (
      tester,
    ) async {
      server.members.clear();
      await tester.pumpWidget(studentApp(GroupsScreen(deps: deps)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('group-create')));
      await tester.pumpAndSettle();
      final l10n = AppLocalizations.of(
        tester.element(find.byType(GroupFormScreen)),
      )!;

      // Tên quá ngắn → báo lỗi, không gọi API
      await tester.enterText(
        find.byKey(const ValueKey('group-form-name')),
        'A',
      );
      await tester.tap(find.byKey(const ValueKey('group-form-submit')));
      await tester.pumpAndSettle();
      expect(
        find.text(l10n.studentGroupNameError(groupNameMin, groupNameMax)),
        findsOneWidget,
      );
      expect(backend.callsTo('POST', '/api/groups'), isEmpty);

      await tester.enterText(
        find.byKey(const ValueKey('group-form-name')),
        'Nhóm Hoá 11',
      );
      await tester.enterText(
        find.byKey(const ValueKey('group-form-max')),
        '30',
      );
      await tester.tap(find.byKey(const ValueKey('group-form-submit')));
      await tester.pumpAndSettle();
      final body = backend.callsTo('POST', '/api/groups').single.data as Map;
      expect(body['name'], 'Nhóm Hoá 11');
      expect(body['max_members'], 30);
      expect(body['type'], 'STUDY_GROUP');
      expect(find.byType(GroupDetailScreen), findsOneWidget);
      expect(find.byKey(const ValueKey('group-owner-note')), findsOneWidget);
    });

    testWidgets('should reject max members below member count on edit', (
      tester,
    ) async {
      final l10n = await pumpDetail(tester);
      await openMenu(tester, l10n.studentGroupEdit);
      await tester.enterText(find.byKey(const ValueKey('group-form-max')), '2');
      await tester.tap(find.byKey(const ValueKey('group-form-submit')));
      await tester.pumpAndSettle();
      expect(
        find.text(l10n.studentGroupMaxMembersBelowCount(3)),
        findsOneWidget,
      );
      expect(backend.callsTo('PUT', '/api/groups/$_g1'), isEmpty);

      await tester.enterText(
        find.byKey(const ValueKey('group-form-name')),
        'Tên mới',
      );
      await tester.enterText(
        find.byKey(const ValueKey('group-form-max')),
        '50',
      );
      await tester.tap(find.byKey(const ValueKey('group-form-submit')));
      await tester.pumpAndSettle();
      expect(server.updates.single, {'name': 'Tên mới'});
      expect(find.text(l10n.studentGroupUpdatedToast), findsOneWidget);
      expect(find.text('Tên mới'), findsWidgets);
    });
  });

  group('GroupDetailScreen delete', () {
    testWidgets('should delete only after two confirmations', (tester) async {
      final l10n = await pumpDetail(tester);
      await openMenu(tester, l10n.studentGroupDelete);
      await tester.tap(find.byKey(const ValueKey('group-confirm-ok')));
      await tester.pumpAndSettle();
      final ok = find.byKey(const ValueKey('group-delete-ok'));
      expect(tester.widget<FilledButton>(ok).onPressed, isNull);
      await tester.enterText(
        find.byKey(const ValueKey('group-delete-name')),
        'Nhóm sai',
      );
      await tester.pump();
      expect(tester.widget<FilledButton>(ok).onPressed, isNull);
      await tester.enterText(
        find.byKey(const ValueKey('group-delete-name')),
        server.name,
      );
      await tester.pump();
      await tester.tap(ok);
      await tester.pumpAndSettle();
      expect(backend.callsTo('DELETE', '/api/groups/$_g1'), hasLength(1));
      expect(find.byType(GroupDetailScreen), findsNothing);
      expect(find.text(l10n.studentGroupDeletedToast), findsOneWidget);
    });

    testWidgets('should not delete when cancelled at step one', (tester) async {
      final l10n = await pumpDetail(tester);
      await openMenu(tester, l10n.studentGroupDelete);
      await tester.tap(find.text(l10n.cancel));
      await tester.pumpAndSettle();
      expect(backend.callsTo('DELETE', '/api/groups/$_g1'), isEmpty);
      expect(find.byType(GroupDetailScreen), findsOneWidget);
    });
  });

  group('GroupInviteScreen', () {
    testWidgets('should invite selected friends and show reasons', (
      tester,
    ) async {
      final l10n = await pumpDetail(tester);
      await openMenu(tester, l10n.studentGroupInvite);
      expect(find.byType(GroupInviteScreen), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('invite-$_f1')));
      await tester.tap(find.byKey(const ValueKey('invite-$_u5')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('group-invite-submit')));
      await tester.pumpAndSettle();
      expect(find.text(l10n.studentGroupInvitedCount(1)), findsOneWidget);
      expect(
        find.text(
          l10n.studentGroupInviteRejectedLine(
            'Bạn $_u5',
            l10n.studentGroupRejectAlreadyMember,
          ),
        ),
        findsOneWidget,
      );
      expect(server.members[_f1], 'MEMBER');
    });
  });

  group('GroupInviteScreen limits', () {
    Map<String, Object?> friend(int i) => {
      'friendship_id': 'fs-$i',
      'user': {
        'user_id': '00000000-0000-4000-9000-${i.toString().padLeft(12, '0')}',
        'user_name': 'n_$i',
        'full_name': 'Bạn số $i',
      },
    };

    testWidgets('should lock unselected friends when limit is reached', (
      tester,
    ) async {
      backend.on('GET', '/api/friends', (_) {
        final list = [for (var i = 0; i < 20; i++) friend(i)];
        return (200, ok({'friends': list, 'total_count': 20}));
      });
      final screen = GroupInviteScreen(
        deps: deps,
        friends: deps.friendsRepository!,
        group: const StudyGroup(
          id: _g1,
          name: 'Nhóm',
          slug: 's',
          privacy: GroupPrivacy.private,
          myRole: GroupRole.owner,
        ),
      );
      await tester.pumpWidget(studentApp(screen));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('group-invite-limit-false')),
        findsOneWidget,
      );
      final cubit = tester
          .element(find.byType(CheckboxListTile).first)
          .read<GroupInviteCubit>();
      // Chọn đủ giới hạn (người ngoài list hiện tại)
      for (var i = 100; cubit.state.selected.length < groupInviteMax; i++) {
        cubit.toggle(FriendUser(id: 'x$i', userName: 'x'));
      }
      await tester.pump();
      await tester.pump();
      expect(
        find.byKey(const ValueKey('group-invite-limit-true')),
        findsOneWidget,
      );
      final tile = tester.widget<CheckboxListTile>(
        find.byType(CheckboxListTile).first,
      );
      expect(tile.onChanged, isNull);
    });

    testWidgets('should show load more error with retry', (tester) async {
      var failPage2 = true;
      backend.on('GET', '/api/friends', (r) {
        final page = r.queryParameters['page'] as int? ?? 1;
        if (page == 2 && failPage2) {
          return (500, {'message': 'boom'});
        }
        final list = [
          for (var i = (page - 1) * 20; i < page * 20 && i < 25; i++) friend(i),
        ];
        return (200, ok({'friends': list, 'total_count': 25}));
      });
      final l10n = await pumpDetail(tester);
      await openMenu(tester, l10n.studentGroupInvite);
      await tester.scrollUntilVisible(
        find.text(l10n.studentGroupLoadMore),
        300,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text(l10n.studentGroupLoadMore));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('group-invite-load-more-error')),
        findsOneWidget,
      );
      expect(find.byType(CheckboxListTile), findsWidgets);
      failPage2 = false;
      await tester.tap(find.text(l10n.tryAgainButton));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Bạn số 24'),
        300,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Bạn số 24'), findsOneWidget);
    });
  });

  group('Group members admin', () {
    testWidgets('should change member role', (tester) async {
      final l10n = await pumpDetail(tester);
      await tester.tap(find.byKey(const ValueKey('group-view-members')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('member-menu-$_u5')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.studentGroupChangeRole));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('member-role-ADMIN')));
      await tester.pumpAndSettle();
      expect(server.members[_u5], 'ADMIN');
      expect(find.text(l10n.studentGroupRoleChangedToast), findsOneWidget);
    });

    testWidgets('should list banned members and unban after confirm', (
      tester,
    ) async {
      final l10n = await pumpDetail(tester);
      await openMenu(tester, l10n.studentGroupBanned);
      expect(find.text('Tên $_b1'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('banned-unban-$_b1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('group-confirm-ok')));
      await tester.pumpAndSettle();
      expect(server.banned, isEmpty);
      expect(find.text(l10n.studentGroupBannedEmpty), findsOneWidget);
    });
  });

  group('Group admin layout', () {
    for (final entry in kStudentViewports.entries) {
      testWidgets('should render admin screens on ${entry.key} at 2x', (
        tester,
      ) async {
        setViewport(tester, entry.value, textScale: 2);
        final l10n = await pumpDetail(tester);
        expectNoRenderErrors(tester);
        for (final label in [
          l10n.studentGroupEdit,
          l10n.studentGroupInvite,
          l10n.studentGroupBanned,
        ]) {
          await openMenu(tester, label);
          expectNoRenderErrors(tester);
          tester.state<NavigatorState>(find.byType(Navigator)).pop();
          await tester.pumpAndSettle();
        }
        await tester.pumpWidget(
          studentApp(
            GroupFormScreen(repository: deps.repository),
            locale: const Locale('en'),
          ),
        );
        await tester.pumpAndSettle();
        expectNoRenderErrors(tester);
      });
    }
  });
}
