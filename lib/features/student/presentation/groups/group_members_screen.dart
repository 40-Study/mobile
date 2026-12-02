import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/groups/group_list_cubits.dart';
import 'package:study/features/student/bloc/groups/group_paged_cubit.dart';
import 'package:study/features/student/data/groups/group_models.dart';
import 'package:study/features/student/presentation/friends/community_ui.dart';
import 'package:study/features/student/presentation/groups/group_widgets.dart';
import 'package:study/features/student/presentation/groups/open_groups.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';
import 'package:study/widgets/cached_avatar.dart';

/// Được gỡ/cấm [target] không (web `canManageMember`): không với chính mình
/// và OWNER; ADMIN chỉ với MODERATOR/MEMBER.
bool canManageGroupMember(
  GroupRole? actor,
  GroupMember target,
  String? viewerId,
) {
  if (viewerId == null || target.userId == viewerId) return false;
  if (target.role == GroupRole.owner) return false;
  return switch (actor) {
    GroupRole.owner => true,
    GroupRole.admin => target.role != GroupRole.admin,
    _ => false,
  };
}

/// Vai gán được cho [target] (web `assignableRoles`): chỉ OWNER phong ADMIN.
List<GroupRole> assignableGroupRoles(
  GroupRole? actor,
  GroupMember target,
  String? viewerId,
) {
  if (!canManageGroupMember(actor, target, viewerId)) return const [];
  final roles = actor == GroupRole.owner
      ? const [GroupRole.admin, GroupRole.moderator, GroupRole.member]
      : const [GroupRole.moderator, GroupRole.member];
  return [
    for (final r in roles)
      if (r != target.role) r,
  ];
}

/// G3: thành viên nhóm (phân trang, vai); G4: gỡ / cấm cho OWNER/ADMIN.
class GroupMembersScreen extends StatelessWidget {
  const GroupMembersScreen({
    super.key,
    required this.deps,
    required this.group,
  });

  final GroupsDeps deps;
  final StudyGroup group;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GroupMembersCubit(deps.repository, group.id)..load(),
      child: _MembersView(deps: deps, group: group),
    );
  }
}

enum _MemberAction { role, remove, ban }

class _MembersView extends StatelessWidget {
  const _MembersView({required this.deps, required this.group});

  final GroupsDeps deps;
  final StudyGroup group;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<GroupMembersCubit>();
    return MultiBlocListener(
      listeners: [
        BlocListener<GroupMembersCubit, GroupPagedState<GroupMember>>(
          listenWhen: (a, b) =>
              a.actionSeq != b.actionSeq && b.actionFailure != null,
          listener: (context, s) => showGroupFailure(context, s.actionFailure!),
        ),
        BlocListener<GroupMembersCubit, GroupPagedState<GroupMember>>(
          listenWhen: (a, b) => a.changeSeq != b.changeSeq,
          listener: (context, s) =>
              showGroupSnack(context, switch (s.lastAction) {
                GroupItemAction.ban => l10n.studentGroupBannedToast,
                GroupItemAction.role => l10n.studentGroupRoleChangedToast,
                _ => l10n.studentGroupRemovedToast,
              }),
        ),
      ],
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.studentGroupMembers)),
        body: GroupPagedList<GroupMember>(
          cubit: cubit,
          empty: GroupMessageView(
            icon: Icons.people_outline_rounded,
            message: l10n.studentGroupMembersEmpty,
          ),
          itemBuilder: _memberTile,
        ),
      ),
    );
  }

  Widget _memberTile(BuildContext context, GroupMember member, bool busy) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final name = member.isAnonymous
        ? l10n.studentGroupAnonymousMember
        : member.displayName;
    final canOpenProfile =
        !member.isAnonymous && member.userId != deps.viewerId;
    final manage = canManageGroupMember(group.myRole, member, deps.viewerId);
    return InkWell(
      key: ValueKey('member-${member.userId}'),
      onTap: canOpenProfile
          ? () => deps.openProfile(context, member.userId)
          : null,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          manage || busy ? AppSpacing.xs : AppSpacing.lg,
          AppSpacing.md,
        ),
        child: Row(
          children: [
            CachedAvatar(url: member.avatarUrl, name: name, radius: 22),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: tt.titleSmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (member.userName.isNotEmpty && name != member.userName)
                    Text(
                      '@${member.userName}',
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  const SizedBox(height: AppSpacing.xs),
                  GroupChip(
                    label: groupRoleLabel(l10n, member.role),
                    tone: switch (member.role) {
                      GroupRole.owner => CommunityChipTone.warning,
                      GroupRole.member => CommunityChipTone.neutral,
                      _ => CommunityChipTone.primary,
                    },
                  ),
                ],
              ),
            ),
            if (busy)
              const Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            else if (manage)
              PopupMenuButton<_MemberAction>(
                key: ValueKey('member-menu-${member.userId}'),
                tooltip: l10n.studentGroupMemberActions,
                onSelected: (action) =>
                    _onAction(context, action, member, name),
                itemBuilder: (_) => [
                  if (assignableGroupRoles(
                    group.myRole,
                    member,
                    deps.viewerId,
                  ).isNotEmpty)
                    PopupMenuItem(
                      value: _MemberAction.role,
                      child: Text(l10n.studentGroupChangeRole),
                    ),
                  PopupMenuItem(
                    value: _MemberAction.remove,
                    child: Text(l10n.studentGroupRemove),
                  ),
                  PopupMenuItem(
                    value: _MemberAction.ban,
                    child: Text(
                      l10n.studentGroupBan,
                      style: TextStyle(color: cs.error),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _onAction(
    BuildContext context,
    _MemberAction action,
    GroupMember member,
    String name,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<GroupMembersCubit>();
    if (action == _MemberAction.role) {
      final roles = assignableGroupRoles(group.myRole, member, deps.viewerId);
      // Sheet chọn vai; vai hiện tại không nằm trong danh sách
      final role = await showModalBottomSheet<GroupRole>(
        context: context,
        showDragHandle: true,
        useSafeArea: true,
        builder: (ctx) => SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  0,
                  AppSpacing.xl,
                  AppSpacing.sm,
                ),
                child: Text(
                  l10n.studentGroupChangeRoleTitle,
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
              ),
              for (final (i, r) in roles.indexed) ...[
                if (i > 0) const CommunityRowDivider(),
                AppListRow(
                  key: ValueKey('member-role-${r.apiValue}'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                    vertical: AppSpacing.md,
                  ),
                  title: groupRoleLabel(l10n, r),
                  onTap: () => Navigator.of(ctx).pop(r),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        ),
      );
      if (role != null) await cubit.changeRole(member.userId, role);
      return;
    }
    final ban = action == _MemberAction.ban;
    final ok = await confirmGroupAction(
      context,
      title: ban ? l10n.studentGroupBanTitle : l10n.studentGroupRemoveTitle,
      message: ban
          ? l10n.studentGroupBanMessage(name)
          : l10n.studentGroupRemoveMessage(name),
      confirmLabel: ban ? l10n.studentGroupBan : l10n.studentGroupRemove,
      destructive: true,
    );
    if (ok == null) return;
    await (ban ? cubit.ban(member.userId) : cubit.remove(member.userId));
  }
}
