import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/student/data/groups/group_models.dart';
import 'package:study/features/student/presentation/groups/group_members_screen.dart';
import 'package:study/features/student/presentation/groups/open_groups.dart';

AuthAuthenticated _authAs(String role) => AuthAuthenticated(
  user: const UserModel(id: 'me'),
  activeProfile: ProfileModel(id: 'p', roleName: role),
);

void main() {
  group('groupsAvailableFor', () {
    test('should allow only real student roles', () {
      expect(groupsAvailableFor(_authAs('STUDENT')), isTrue);
      expect(groupsAvailableFor(_authAs('ORG_STUDENT')), isTrue);
      for (final role in [
        'TEACHER',
        'PARENT',
        'ADMIN',
        'SYSTEM_ADMIN',
        'STUDENT_ADMIN',
        'ORG_ADMIN',
      ]) {
        expect(groupsAvailableFor(_authAs(role)), isFalse, reason: role);
      }
      expect(groupsAvailableFor(null), isFalse);
    });
  });

  group('canManageGroupMember', () {
    GroupMember m(String id, GroupRole role) =>
        GroupMember(userId: id, role: role);

    test('should follow owner/admin permission matrix', () {
      const a = GroupRole.admin;
      expect(canManageGroupMember(a, m('x', GroupRole.admin), 'me'), isFalse);
      expect(
        canManageGroupMember(a, m('x', GroupRole.moderator), 'me'),
        isTrue,
      );
      expect(canManageGroupMember(a, m('x', GroupRole.member), 'me'), isTrue);
      expect(
        canManageGroupMember(
          GroupRole.moderator,
          m('x', GroupRole.member),
          'me',
        ),
        isFalse,
      );
      expect(
        canManageGroupMember(GroupRole.owner, m('x', GroupRole.admin), 'me'),
        isTrue,
      );
      expect(
        canManageGroupMember(GroupRole.owner, m('x', GroupRole.owner), 'me'),
        isFalse,
      );
      expect(
        canManageGroupMember(GroupRole.owner, m('me', GroupRole.member), 'me'),
        isFalse,
      );
      expect(
        canManageGroupMember(null, m('x', GroupRole.member), 'me'),
        isFalse,
      );
      expect(
        canManageGroupMember(GroupRole.owner, m('x', GroupRole.member), null),
        isFalse,
      );
    });
  });

  group('assignableGroupRoles', () {
    GroupMember m(String id, GroupRole role) =>
        GroupMember(userId: id, role: role);

    test('should let only owner promote to admin', () {
      expect(
        assignableGroupRoles(GroupRole.owner, m('x', GroupRole.member), 'me'),
        [GroupRole.admin, GroupRole.moderator],
      );
      expect(
        assignableGroupRoles(GroupRole.admin, m('x', GroupRole.member), 'me'),
        [GroupRole.moderator],
      );
      expect(
        assignableGroupRoles(GroupRole.admin, m('x', GroupRole.admin), 'me'),
        isEmpty,
      );
      expect(
        assignableGroupRoles(
          GroupRole.moderator,
          m('x', GroupRole.member),
          'me',
        ),
        isEmpty,
      );
      expect(
        assignableGroupRoles(GroupRole.owner, m('me', GroupRole.admin), 'me'),
        isEmpty,
      );
    });
  });
}
