import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/groups/group_detail_cubit.dart';
import 'package:study/features/student/data/groups/group_models.dart';
import 'package:study/features/student/presentation/groups/group_banned_screen.dart';
import 'package:study/features/student/presentation/groups/group_form_screen.dart';
import 'package:study/features/student/presentation/groups/group_invite_screen.dart';
import 'package:study/features/student/presentation/groups/group_members_screen.dart';
import 'package:study/features/student/presentation/groups/group_requests_screen.dart';
import 'package:study/features/student/presentation/groups/group_widgets.dart';
import 'package:study/features/student/presentation/groups/open_groups.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/widgets/cached_avatar.dart';

/// G2 + G3: chi tiết nhóm, tham gia / xin vào / rời, chat nhóm, thành viên.
class GroupDetailScreen extends StatelessWidget {
  const GroupDetailScreen({super.key, required this.deps, required this.slug});

  final GroupsDeps deps;
  final String slug;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GroupDetailCubit(deps.repository, slug)..load(),
      child: _GroupDetailView(deps: deps),
    );
  }
}

class _GroupDetailView extends StatelessWidget {
  const _GroupDetailView({required this.deps});

  final GroupsDeps deps;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<GroupDetailCubit>();
    return MultiBlocListener(
      listeners: [
        // Rời nhóm SECRET → không còn quyền xem, đóng màn
        BlocListener<GroupDetailCubit, GroupDetailState>(
          listenWhen: (a, b) => !a.closed && b.closed,
          listener: (context, _) => Navigator.of(context).maybePop(),
        ),
        BlocListener<GroupDetailCubit, GroupDetailState>(
          listenWhen: (a, b) =>
              a.actionSeq != b.actionSeq && b.actionFailure != null,
          listener: (context, s) => showGroupFailure(context, s.actionFailure!),
        ),
        BlocListener<GroupDetailCubit, GroupDetailState>(
          listenWhen: (a, b) => a.outcomeSeq != b.outcomeSeq,
          listener: (context, s) =>
              showGroupSnack(context, switch (s.outcome!) {
                GroupMembershipOutcome.joined => l10n.studentGroupJoinedToast,
                GroupMembershipOutcome.requested =>
                  l10n.studentGroupRequestedToast,
                GroupMembershipOutcome.requestCancelled =>
                  l10n.studentGroupRequestCancelledToast,
                GroupMembershipOutcome.left => l10n.studentGroupLeftToast,
                GroupMembershipOutcome.deleted => l10n.studentGroupDeletedToast,
              }),
        ),
      ],
      child: BlocBuilder<GroupDetailCubit, GroupDetailState>(
        builder: (context, state) {
          final group = state.group;
          final failure = state.failure;
          final Widget body;
          if (group == null && state.closed) {
            body = const SizedBox.shrink();
          } else if (group == null && failure != null) {
            body = GroupFailureView(failure: failure, onRetry: cubit.load);
          } else if (group == null) {
            body = const Center(
              child: CircularProgressIndicator(strokeWidth: 2),
            );
          } else {
            body = RefreshIndicator(
              onRefresh: cubit.load,
              child: _GroupDetailBody(deps: deps, state: state, group: group),
            );
          }
          return Scaffold(
            appBar: AppBar(
              title: Text(
                group?.name ?? l10n.studentGroupsTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              actions: [
                if (group != null) _AdminMenu(deps: deps, group: group),
              ],
            ),
            body: body,
          );
        },
      ),
    );
  }
}

enum _AdminAction { edit, invite, banned, delete }

/// Menu quản trị theo vai (web `group-permissions.ts`); không quyền → ẩn.
class _AdminMenu extends StatelessWidget {
  const _AdminMenu({required this.deps, required this.group});

  final GroupsDeps deps;
  final StudyGroup group;

  Future<void> _open(BuildContext context, Widget screen) async {
    final cubit = context.read<GroupDetailCubit>();
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<Object?>(builder: (_) => screen));
    if (!cubit.isClosed) await cubit.load();
  }

  Future<void> _delete(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<GroupDetailCubit>();
    // Bước 1: cảnh báo
    final step1 = await confirmGroupAction(
      context,
      title: l10n.studentGroupDeleteTitle,
      message: l10n.studentGroupDeleteMessage,
      confirmLabel: l10n.studentGroupDeleteContinue,
      destructive: true,
    );
    if (step1 == null || !context.mounted) return;
    // Bước 2: gõ đúng tên nhóm
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => _TypeNameDialog(name: group.name),
    );
    if (ok == true) await cubit.delete();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final role = group.myRole;
    if (role == null) return const SizedBox.shrink();
    final friends = deps.friendsRepository;
    final items = <PopupMenuEntry<_AdminAction>>[
      if (role.canAdminister)
        PopupMenuItem(
          value: _AdminAction.edit,
          child: Text(l10n.studentGroupEdit),
        ),
      if (role.canReviewRequests && friends != null)
        PopupMenuItem(
          value: _AdminAction.invite,
          child: Text(l10n.studentGroupInvite),
        ),
      if (role.canAdminister)
        PopupMenuItem(
          value: _AdminAction.banned,
          child: Text(l10n.studentGroupBanned),
        ),
      if (role == GroupRole.owner)
        PopupMenuItem(
          value: _AdminAction.delete,
          child: Text(
            l10n.studentGroupDelete,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
    ];
    if (items.isEmpty) return const SizedBox.shrink();
    return BlocSelector<GroupDetailCubit, GroupDetailState, bool>(
      selector: (s) => s.isBusy,
      builder: (context, busy) => PopupMenuButton<_AdminAction>(
        key: const ValueKey('group-admin-menu'),
        tooltip: l10n.studentGroupAdminMenu,
        enabled: !busy,
        onSelected: (action) => switch (action) {
          _AdminAction.edit => _open(
            context,
            GroupFormScreen(repository: deps.repository, editing: group),
          ),
          _AdminAction.invite => _open(
            context,
            GroupInviteScreen(deps: deps, friends: friends!, group: group),
          ),
          _AdminAction.banned => _open(
            context,
            GroupBannedScreen(deps: deps, group: group),
          ),
          _AdminAction.delete => _delete(context),
        },
        itemBuilder: (_) => items,
      ),
    );
  }
}

class _TypeNameDialog extends StatefulWidget {
  const _TypeNameDialog({required this.name});

  final String name;

  @override
  State<_TypeNameDialog> createState() => _TypeNameDialogState();
}

class _TypeNameDialogState extends State<_TypeNameDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final matches = _controller.text.trim() == widget.name.trim();
    return AlertDialog(
      title: Text(l10n.studentGroupDeleteConfirmTitle),
      scrollable: true,
      content: TextField(
        key: const ValueKey('group-delete-name'),
        controller: _controller,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          labelText: l10n.studentGroupDeleteTypeName(widget.name),
          errorMaxLines: 3,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const ValueKey('group-delete-ok'),
          style: FilledButton.styleFrom(
            backgroundColor: cs.error,
            foregroundColor: cs.onError,
          ),
          onPressed: matches ? () => Navigator.of(context).pop(true) : null,
          child: Text(l10n.studentGroupDelete),
        ),
      ],
    );
  }
}

class _GroupDetailBody extends StatelessWidget {
  const _GroupDetailBody({
    required this.deps,
    required this.state,
    required this.group,
  });

  final GroupsDeps deps;
  final GroupDetailState state;
  final StudyGroup group;

  Future<void> _push(BuildContext context, Widget screen) async {
    final cubit = context.read<GroupDetailCubit>();
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => screen));
    // Thành viên/yêu cầu có thể đổi → cập nhật số thành viên
    if (!cubit.isClosed) await cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final role = group.myRole;
    final failure = state.failure;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        if (failure != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              '${l10n.studentGroupRefreshFailed} '
              '${groupFailureText(l10n, failure)}',
              style: TextStyle(color: cs.error),
            ),
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CachedAvatar(url: group.avatarUrl, name: group.name, radius: 32),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(group.name, style: tt.titleLarge),
                  const SizedBox(height: 4),
                  Text(
                    groupMemberCountText(l10n, group),
                    key: const ValueKey('group-member-count'),
                    style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            GroupChip(
              icon: groupPrivacyIcon(group.privacy),
              label: groupPrivacyLabel(l10n, group.privacy),
            ),
            GroupChip(label: groupTypeLabel(l10n, group.type)),
            if (role != null) GroupChip(label: groupRoleLabel(l10n, role)),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          groupPrivacyHint(l10n, group.privacy),
          style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
        ),
        const SizedBox(height: 16),
        _MembershipActions(deps: deps, state: state, group: group),
        const SizedBox(height: 24),
        Text(l10n.studentGroupAbout, style: tt.titleMedium),
        const SizedBox(height: 8),
        Text(
          group.description ?? l10n.studentGroupNoDescription,
          style: group.description == null
              ? tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant)
              : tt.bodyMedium,
        ),
        const SizedBox(height: 16),
        const Divider(),
        if (group.canSeeMembers)
          ListTile(
            key: const ValueKey('group-view-members'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.people_outline_rounded),
            title: Text(l10n.studentGroupViewMembers),
            subtitle: Text(groupMemberCountText(l10n, group)),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () =>
                _push(context, GroupMembersScreen(deps: deps, group: group)),
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Icon(Icons.lock_outline_rounded, color: cs.onSurfaceVariant),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.studentGroupMembersHidden,
                    style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),
        // Nhóm PUBLIC vào thẳng, không có yêu cầu để duyệt
        if (role != null &&
            role.canReviewRequests &&
            group.privacy != GroupPrivacy.public)
          ListTile(
            key: const ValueKey('group-view-requests'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.how_to_reg_outlined),
            title: Text(l10n.studentGroupRequests),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () =>
                _push(context, GroupRequestsScreen(deps: deps, group: group)),
          ),
      ],
    );
  }
}

class _MembershipActions extends StatelessWidget {
  const _MembershipActions({
    required this.deps,
    required this.state,
    required this.group,
  });

  final GroupsDeps deps;
  final GroupDetailState state;
  final StudyGroup group;

  Future<void> _requestJoin(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<GroupDetailCubit>();
    final message = await confirmGroupAction(
      context,
      title: l10n.studentGroupRequestTitle,
      message: groupPrivacyHint(l10n, group.privacy),
      confirmLabel: l10n.studentGroupRequestSend,
      inputHint: l10n.studentGroupRequestMessageHint,
    );
    if (message == null) return;
    await cubit.join(message: message);
  }

  Future<void> _cancelRequest(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<GroupDetailCubit>();
    final ok = await confirmGroupAction(
      context,
      title: l10n.studentGroupCancelRequestTitle,
      message: l10n.studentGroupCancelRequestMessage(group.name),
      confirmLabel: l10n.studentGroupCancelRequest,
      destructive: true,
    );
    if (ok == null) return;
    await cubit.cancelRequest();
  }

  Future<void> _leave(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<GroupDetailCubit>();
    final ok = await confirmGroupAction(
      context,
      title: l10n.studentGroupLeaveTitle,
      message: l10n.studentGroupLeaveMessage(group.name),
      confirmLabel: l10n.studentGroupLeave,
      destructive: true,
    );
    if (ok == null) return;
    await cubit.leave();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final cubit = context.read<GroupDetailCubit>();
    final busy = state.isBusy;
    final role = group.myRole;
    const spinner = SizedBox.square(
      dimension: 18,
      child: CircularProgressIndicator(strokeWidth: 2),
    );

    Widget note(IconData icon, String text, {Key? key}) => Row(
      key: key,
      children: [
        Icon(icon, size: 20, color: cs.onSurfaceVariant),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
          ),
        ),
      ],
    );

    final children = <Widget>[];
    if (role != null) {
      if (group.canOpenChat) {
        children.add(
          FilledButton.icon(
            key: const ValueKey('group-chat'),
            onPressed: () => deps.openChat(context, group.conversationId!),
            icon: const Icon(Icons.chat_bubble_outline_rounded),
            label: Text(l10n.studentGroupChat),
          ),
        );
      }
      if (role == GroupRole.owner) {
        // Backend chặn chủ nhóm rời nhóm → không hiện nút, báo rõ
        children.add(
          note(
            Icons.workspace_premium_outlined,
            l10n.studentGroupOwnerNote,
            key: const ValueKey('group-owner-note'),
          ),
        );
      } else {
        children.add(
          OutlinedButton.icon(
            key: const ValueKey('group-leave'),
            onPressed: busy ? null : () => _leave(context),
            icon: state.running == GroupMembershipAction.leave
                ? spinner
                : const Icon(Icons.logout_rounded),
            label: Text(l10n.studentGroupLeave),
          ),
        );
      }
    } else if (group.hasPendingRequest) {
      children.addAll([
        note(
          Icons.schedule_rounded,
          l10n.studentGroupRequested,
          key: const ValueKey('group-requested'),
        ),
        OutlinedButton.icon(
          key: const ValueKey('group-cancel-request'),
          onPressed: busy ? null : () => _cancelRequest(context),
          icon: state.running == GroupMembershipAction.cancelRequest
              ? spinner
              : const Icon(Icons.close_rounded),
          label: Text(l10n.studentGroupCancelRequest),
        ),
      ]);
    } else if (group.isFull) {
      children.add(note(Icons.block_outlined, l10n.studentGroupFullNote));
    } else if (group.privacy == GroupPrivacy.public) {
      children.add(
        FilledButton.icon(
          key: const ValueKey('group-join'),
          onPressed: busy ? null : cubit.join,
          icon: state.running == GroupMembershipAction.join
              ? spinner
              : const Icon(Icons.group_add_outlined),
          label: Text(l10n.studentGroupJoin),
        ),
      );
    } else if (group.privacy == GroupPrivacy.private) {
      children.add(
        FilledButton.icon(
          key: const ValueKey('group-request'),
          onPressed: busy ? null : () => _requestJoin(context),
          icon: state.running == GroupMembershipAction.join
              ? spinner
              : const Icon(Icons.person_add_alt_outlined),
          label: Text(l10n.studentGroupRequestJoin),
        ),
      );
    }
    // SECRET với người ngoài: backend trả 404 nên không tới đây
    if (children.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: children,
    );
  }
}
