import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/groups/group_detail_cubit.dart';
import 'package:study/features/student/bloc/groups/group_form_cubit.dart';
import 'package:study/features/student/bloc/groups/group_invite_cubit.dart';
import 'package:study/features/student/bloc/groups/group_list_cubits.dart';
import 'package:study/features/student/bloc/groups/group_paged_cubit.dart';
import 'package:study/features/student/data/friends/friend_models.dart';
import 'package:study/features/student/data/friends/friends_repository.dart';
import 'package:study/features/student/data/groups/group_models.dart';
import 'package:study/features/student/data/groups/groups_repository.dart';

class _Repo extends Mock implements GroupsRepository {}

class _Friends extends Mock implements FriendsRepository {}

const _group = StudyGroup(
  id: 'g1',
  name: 'Nhóm',
  slug: 'nhom',
  privacy: GroupPrivacy.private,
  memberCount: 5,
  maxMembers: 50,
  myRole: GroupRole.owner,
);

const _ok = Result<void, Failure>.success(null);

FriendUser _friend(String id) => FriendUser(id: id, userName: 'u_$id');

void main() {
  late _Repo repo;

  setUpAll(() {
    registerFallbackValue(const GroupDraft(name: 'x'));
    registerFallbackValue(_group);
    registerFallbackValue(GroupRole.member);
  });
  setUp(() => repo = _Repo());

  group('validateGroupDraft', () {
    test('should enforce backend name and max member limits', () {
      expect(validateGroupDraft(const GroupDraft(name: ' a ')), {
        GroupFormError.nameLength,
      });
      expect(validateGroupDraft(GroupDraft(name: 'a' * (groupNameMax + 1))), {
        GroupFormError.nameLength,
      });
      expect(validateGroupDraft(const GroupDraft(name: 'ab')), isEmpty);
      expect(validateGroupDraft(const GroupDraft(name: 'ab', maxMembers: 1)), {
        GroupFormError.maxMembersRange,
      });
      expect(
        validateGroupDraft(const GroupDraft(name: 'ab', maxMembers: 1001)),
        {GroupFormError.maxMembersRange},
      );
      expect(
        validateGroupDraft(
          const GroupDraft(name: 'ab', maxMembers: 4),
          memberCount: 5,
        ),
        {GroupFormError.maxMembersBelowCount},
      );
    });
  });

  group('GroupFormCubit', () {
    test('should not call backend when draft is invalid', () async {
      final cubit = GroupFormCubit(repo);
      addTearDown(cubit.close);
      await cubit.submit(const GroupDraft(name: 'a'));
      expect(cubit.state.errors, {GroupFormError.nameLength});
      verifyNever(() => repo.createGroup(any()));
    });

    test('should create once even when submitted twice', () async {
      final gate = Completer<ApiResult<StudyGroup>>();
      when(() => repo.createGroup(any())).thenAnswer((_) => gate.future);
      final cubit = GroupFormCubit(repo);
      addTearDown(cubit.close);
      final first = cubit.submit(const GroupDraft(name: 'Nhóm A'));
      await cubit.submit(const GroupDraft(name: 'Nhóm A'));
      gate.complete(const Result.success(_group));
      await first;
      verify(() => repo.createGroup(any())).called(1);
      expect(cubit.state.status, GroupFormStatus.success);
      expect(cubit.state.result, _group);
    });

    test('should update editing group and keep failure', () async {
      when(() => repo.updateGroup(_group, any())).thenAnswer(
        (_) async => const Result.failure(
          ServerFailure(statusCode: 400, message: 'insufficient permissions'),
        ),
      );
      final cubit = GroupFormCubit(repo, editing: _group);
      addTearDown(cubit.close);
      await cubit.submit(const GroupDraft(name: 'Nhóm mới', maxMembers: 50));
      expect(cubit.state.status, GroupFormStatus.failure);
      expect(cubit.state.failureSeq, 1);
      verifyNever(() => repo.createGroup(any()));
    });
  });

  group('GroupDetailCubit delete', () {
    test('should delete as owner and close', () async {
      when(
        () => repo.getGroup(any()),
      ).thenAnswer((_) async => const Result.success(_group));
      when(() => repo.deleteGroup('g1')).thenAnswer((_) async => _ok);
      final cubit = GroupDetailCubit(repo, 'nhom');
      addTearDown(cubit.close);
      await cubit.load();
      await Future.wait([cubit.delete(), cubit.delete()]);
      verify(() => repo.deleteGroup('g1')).called(1);
      expect(cubit.state.closed, isTrue);
      expect(cubit.state.outcome, GroupMembershipOutcome.deleted);
    });

    test('should reload when delete is forbidden', () async {
      when(
        () => repo.getGroup(any()),
      ).thenAnswer((_) async => const Result.success(_group));
      when(() => repo.deleteGroup('g1')).thenAnswer(
        (_) async => const Result.failure(
          ServerFailure(statusCode: 400, message: 'insufficient permissions'),
        ),
      );
      final cubit = GroupDetailCubit(repo, 'nhom');
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.delete();
      verify(() => repo.getGroup(any())).called(2);
      expect(cubit.state.actionSeq, 1);
      expect(cubit.state.closed, isFalse);
      expect(cubit.state.running, isNull);
    });

    test('should not delete when viewer is not owner', () async {
      when(() => repo.getGroup(any())).thenAnswer(
        (_) async => const Result.success(
          StudyGroup(
            id: 'g1',
            name: 'Nhóm',
            slug: 'nhom',
            privacy: GroupPrivacy.public,
            myRole: GroupRole.admin,
          ),
        ),
      );
      final cubit = GroupDetailCubit(repo, 'nhom');
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.delete();
      verifyNever(() => repo.deleteGroup(any()));
    });
  });

  group('GroupMembersCubit role', () {
    test('should update member role in place', () async {
      when(() => repo.members('g1', page: any(named: 'page'))).thenAnswer(
        (_) async => const Result.success(
          GroupPage(
            items: [GroupMember(userId: 'a', role: GroupRole.member)],
            total: 1,
          ),
        ),
      );
      when(
        () => repo.updateRole('g1', 'a', GroupRole.moderator),
      ).thenAnswer((_) async => _ok);
      final cubit = GroupMembersCubit(repo, 'g1');
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.changeRole('a', GroupRole.member);
      verifyNever(() => repo.updateRole(any(), any(), any()));
      await cubit.changeRole('a', GroupRole.moderator);
      expect(cubit.state.items.single.role, GroupRole.moderator);
      expect(cubit.state.lastAction, GroupItemAction.role);
    });
  });

  group('GroupBannedCubit', () {
    test('should list banned and unban', () async {
      when(
        () => repo.members('g1', page: any(named: 'page'), banned: true),
      ).thenAnswer(
        (_) async => const Result.success(
          GroupPage(
            items: [GroupMember(userId: 'b', role: GroupRole.member)],
            total: 1,
          ),
        ),
      );
      when(() => repo.unbanMember('g1', 'b')).thenAnswer((_) async => _ok);
      final cubit = GroupBannedCubit(repo, 'g1');
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.unban('b');
      expect(cubit.state.items, isEmpty);
      expect(cubit.state.lastAction, GroupItemAction.unban);
    });
  });

  group('GroupInviteCubit', () {
    late _Friends friends;

    setUp(() {
      friends = _Friends();
      when(
        () => friends.listFriends(
          page: any(named: 'page'),
          keyword: any(named: 'keyword'),
        ),
      ).thenAnswer(
        (_) async => Result.success(
          FriendPage(
            items: [
              FriendItem(friendshipId: 'f1', user: _friend('a')),
              FriendItem(friendshipId: 'f2', user: _friend('b')),
            ],
            total: 2,
            page: 1,
          ),
        ),
      );
    });

    test('should invite selected friends once and keep names', () async {
      final gate = Completer<ApiResult<GroupInviteResult>>();
      when(() => repo.invite('g1', any())).thenAnswer((_) => gate.future);
      final cubit = GroupInviteCubit(repo, friends, 'g1');
      addTearDown(cubit.close);
      await cubit.load();
      cubit
        ..toggle(_friend('a'))
        ..toggle(_friend('b'))
        ..toggle(_friend('b'))
        ..toggle(_friend('b'));
      expect(cubit.state.selected.keys, ['a', 'b']);
      final submit = cubit.submit();
      await cubit.submit();
      gate.complete(
        const Result.success(
          GroupInviteResult(
            invited: ['a'],
            rejected: {'b': 'GROUP_ALREADY_MEMBER'},
          ),
        ),
      );
      await submit;
      verify(() => repo.invite('g1', ['a', 'b'])).called(1);
      expect(cubit.state.resultSeq, 1);
      expect(cubit.state.resultNames['b'], 'u_b');
      expect(cubit.state.selected, isEmpty);
    });

    test('should cap selection at invite max', () async {
      final cubit = GroupInviteCubit(repo, friends, 'g1');
      addTearDown(cubit.close);
      for (var i = 0; i < groupInviteMax + 3; i++) {
        cubit.toggle(_friend('u$i'));
      }
      expect(cubit.state.selected, hasLength(groupInviteMax));
      expect(cubit.state.isSelectionFull, isTrue);
      // Bỏ chọn vẫn được khi đã đủ
      cubit.toggle(_friend('u0'));
      expect(cubit.state.isSelectionFull, isFalse);
    });

    test('should keep list and expose load more failure', () async {
      when(
        () => friends.listFriends(page: 2, keyword: any(named: 'keyword')),
      ).thenAnswer(
        (_) async => const Result.failure(NetworkFailure('offline')),
      );
      when(
        () => friends.listFriends(keyword: any(named: 'keyword')),
      ).thenAnswer(
        (_) async => Result.success(
          FriendPage(
            items: [FriendItem(friendshipId: 'f1', user: _friend('a'))],
            total: 30,
            page: 1,
          ),
        ),
      );
      final cubit = GroupInviteCubit(repo, friends, 'g1');
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.loadMore();
      expect(cubit.state.friends, hasLength(1));
      expect(cubit.state.loadMoreFailure, isA<NetworkFailure>());
      expect(cubit.state.failure, isNull);
      expect(cubit.state.isLoadingMore, isFalse);
    });

    test('should search friends by keyword after debounce', () async {
      final cubit = GroupInviteCubit(
        repo,
        friends,
        'g1',
        debounce: const Duration(milliseconds: 10),
      );
      addTearDown(cubit.close);
      cubit.keywordChanged(' lan ');
      await Future<void>.delayed(const Duration(milliseconds: 40));
      verify(() => friends.listFriends(keyword: 'lan')).called(1);
    });
  });
}
