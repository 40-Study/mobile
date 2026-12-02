import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/groups/group_detail_cubit.dart';
import 'package:study/features/student/data/groups/group_models.dart';
import 'package:study/features/student/presentation/friends/community_ui.dart';
import 'package:study/features/student/presentation/groups/group_banned_screen.dart';
import 'package:study/features/student/presentation/groups/group_form_screen.dart';
import 'package:study/features/student/presentation/groups/group_invite_screen.dart';
import 'package:study/features/student/presentation/groups/group_members_screen.dart';
import 'package:study/features/student/presentation/groups/group_requests_screen.dart';
import 'package:study/features/student/presentation/groups/group_widgets.dart';
import 'package:study/features/student/presentation/groups/open_groups.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';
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
            body = const _DetailSkeleton();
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
            bottomNavigationBar: group == null
                ? null
                : _MembershipActions(deps: deps, state: state, group: group),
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
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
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
    final matches = _controller.text.trim() == widget.name.trim();
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          0,
          AppSpacing.xl,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.studentGroupDeleteConfirmTitle,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            TextField(
              key: const ValueKey('group-delete-name'),
              controller: _controller,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: l10n.studentGroupDeleteTypeName(widget.name),
                errorMaxLines: 3,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              key: const ValueKey('group-delete-ok'),
              style: communityConfirmStyle(context, destructive: true),
              onPressed: matches ? () => Navigator.of(context).pop(true) : null,
              child: Text(l10n.studentGroupDelete),
            ),
            const SizedBox(height: AppSpacing.xs),
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              child: Text(l10n.cancel),
            ),
          ],
        ),
      ),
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
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      children: [
        if (failure != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              0,
            ),
            child: CommunityNoteLine(
              icon: Icons.error_outline_rounded,
              color: cs.error,
              text:
                  '${l10n.studentGroupRefreshFailed} '
                  '${groupFailureText(l10n, failure)}',
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            0,
          ),
          child: Row(
            children: [
              CachedAvatar(url: group.avatarUrl, name: group.name, radius: 32),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(group.name, style: tt.titleLarge),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      groupMemberCountText(l10n, group),
                      key: const ValueKey('group-member-count'),
                      style: tt.bodyMedium?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // Quyền / loại / vai gộp thành dải số liệu ngang
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            0,
          ),
          child: AppStatStrip(
            stats: [
              AppStat(
                value: group.maxMembers > 0
                    ? '${group.memberCount}/${group.maxMembers}'
                    : '${group.memberCount}',
                label: l10n.studentGroupMembers,
              ),
              AppStat(
                value: groupPrivacyLabel(l10n, group.privacy),
                label: l10n.studentGroupFieldPrivacy,
              ),
              AppStat(
                value: groupTypeLabel(l10n, group.type),
                label: l10n.studentGroupFieldType,
              ),
              AppStat(
                value: role == null ? '—' : groupRoleLabel(l10n, role),
                label: l10n.studentGroupRoleLabel,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            0,
          ),
          child: CommunityNoteLine(
            icon: groupPrivacyIcon(group.privacy),
            text: groupPrivacyHint(l10n, group.privacy),
          ),
        ),
        CommunitySectionTitle(l10n.studentGroupAbout),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Text(
            group.description ?? l10n.studentGroupNoDescription,
            style: tt.bodyMedium?.copyWith(
              color: group.description == null ? cs.onSurfaceVariant : null,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        const CommunityRowDivider(),
        if (group.canSeeMembers)
          AppListRow(
            key: const ValueKey('group-view-members'),
            leading: const AppIconBadge(Icons.people_outline_rounded),
            title: l10n.studentGroupViewMembers,
            subtitle: groupMemberCountText(l10n, group),
            onTap: () =>
                _push(context, GroupMembersScreen(deps: deps, group: group)),
          )
        else
          AppListRow(
            leading: AppIconBadge(
              Icons.lock_outline_rounded,
              color: cs.onSurfaceVariant,
              background: cs.surfaceContainerHigh,
            ),
            title: l10n.studentGroupMembersHidden,
          ),
        // Nhóm PUBLIC vào thẳng, không có yêu cầu để duyệt
        if (role != null &&
            role.canReviewRequests &&
            group.privacy != GroupPrivacy.public) ...[
          const CommunityRowDivider(indent: 68),
          AppListRow(
            key: const ValueKey('group-view-requests'),
            leading: AppIconBadge(
              Icons.how_to_reg_outlined,
              color: context.tokens.streak,
              background: context.tokens.streakContainer,
            ),
            title: l10n.studentGroupRequests,
            onTap: () =>
                _push(context, GroupRequestsScreen(deps: deps, group: group)),
          ),
        ],
        const CommunityRowDivider(),
      ],
    );
  }
}

/// Skeleton đầu màn chi tiết khi tải lần đầu.
class _DetailSkeleton extends StatelessWidget {
  const _DetailSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppSkeleton(width: 64, height: 64, radius: AppRadius.full),
              SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppSkeleton(width: 180, height: 20),
                    SizedBox(height: AppSpacing.sm),
                    AppSkeleton(width: 100, height: 14),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.xl),
          AppSkeleton(height: 48),
          SizedBox(height: AppSpacing.xl),
          AppSkeleton(width: 120, height: 18),
          SizedBox(height: AppSpacing.md),
          AppSkeleton(height: 14),
          SizedBox(height: AppSpacing.sm),
          AppSkeleton(width: 220, height: 14),
        ],
      ),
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
    final cubit = context.read<GroupDetailCubit>();
    final busy = state.isBusy;
    final role = group.myRole;
    final running = state.running;

    Widget? top;
    final buttons = <Widget>[];
    if (role != null) {
      if (role == GroupRole.owner) {
        // Backend chặn chủ nhóm rời nhóm → không hiện nút, báo rõ
        top = CommunityNoteLine(
          key: const ValueKey('group-owner-note'),
          icon: Icons.workspace_premium_outlined,
          text: l10n.studentGroupOwnerNote,
        );
      } else {
        buttons.add(
          AppButton(
            key: const ValueKey('group-leave'),
            label: l10n.studentGroupLeave,
            icon: Icons.logout_rounded,
            variant: AppButtonVariant.secondary,
            loading: running == GroupMembershipAction.leave,
            onPressed: busy ? null : () => _leave(context),
          ),
        );
      }
      if (group.canOpenChat) {
        buttons.add(
          AppButton(
            key: const ValueKey('group-chat'),
            label: l10n.studentGroupChat,
            icon: Icons.chat_bubble_outline_rounded,
            onPressed: () => deps.openChat(context, group.conversationId!),
          ),
        );
      }
    } else if (group.hasPendingRequest) {
      top = CommunityNoteLine(
        key: const ValueKey('group-requested'),
        icon: Icons.schedule_rounded,
        text: l10n.studentGroupRequested,
      );
      buttons.add(
        AppButton(
          key: const ValueKey('group-cancel-request'),
          label: l10n.studentGroupCancelRequest,
          icon: Icons.close_rounded,
          variant: AppButtonVariant.secondary,
          loading: running == GroupMembershipAction.cancelRequest,
          onPressed: busy ? null : () => _cancelRequest(context),
        ),
      );
    } else if (group.isFull) {
      top = CommunityNoteBox(
        icon: Icons.block_outlined,
        text: l10n.studentGroupFullNote,
      );
    } else if (group.privacy == GroupPrivacy.public) {
      buttons.add(
        AppButton(
          key: const ValueKey('group-join'),
          label: l10n.studentGroupJoin,
          icon: Icons.group_add_outlined,
          loading: running == GroupMembershipAction.join,
          onPressed: busy ? null : cubit.join,
        ),
      );
    } else if (group.privacy == GroupPrivacy.private) {
      buttons.add(
        AppButton(
          key: const ValueKey('group-request'),
          label: l10n.studentGroupRequestJoin,
          icon: Icons.person_add_alt_outlined,
          loading: running == GroupMembershipAction.join,
          onPressed: busy ? null : () => _requestJoin(context),
        ),
      );
    }
    // SECRET với người ngoài: backend trả 404 nên không tới đây
    if (top == null && buttons.isEmpty) return const SizedBox.shrink();
    return CommunityFootBar(top: top, children: buttons);
  }
}
