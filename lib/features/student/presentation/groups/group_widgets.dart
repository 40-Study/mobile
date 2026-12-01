import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/bloc/groups/group_paged_cubit.dart';
import 'package:study/features/student/data/groups/group_errors.dart';
import 'package:study/features/student/data/groups/group_models.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/utils/network_failure_text.dart';
import 'package:study/widgets/cached_avatar.dart';

/// Map Failure → câu l10n theo mã lỗi nhóm.
String groupFailureText(AppLocalizations l10n, Failure failure) =>
    switch (failure.groupError) {
      GroupErrorKind.network => networkFailureText(
        l10n,
        failure as NetworkFailure,
      ),
      GroupErrorKind.session => l10n.studentSessionExpired,
      GroupErrorKind.notFound => l10n.studentGroupNotFound,
      GroupErrorKind.forbidden => l10n.studentGroupErrorForbidden,
      GroupErrorKind.notMember => l10n.studentGroupErrorNotMember,
      GroupErrorKind.alreadyMember => l10n.studentGroupErrorAlreadyMember,
      GroupErrorKind.banned => l10n.studentGroupErrorBanned,
      GroupErrorKind.full => l10n.studentGroupErrorFull,
      GroupErrorKind.requestExists => l10n.studentGroupErrorRequestExists,
      GroupErrorKind.ownerCannotLeave => l10n.studentGroupErrorOwnerLeave,
      GroupErrorKind.requestGone => l10n.studentGroupErrorRequestGone,
      GroupErrorKind.requestNotFound => l10n.studentGroupErrorRequestNotFound,
      GroupErrorKind.memberGone => l10n.studentGroupErrorMemberGone,
      GroupErrorKind.memberNotBanned => l10n.studentGroupErrorMemberNotBanned,
      GroupErrorKind.cannotTargetOwner => l10n.studentGroupErrorOwnerTarget,
      GroupErrorKind.validation => l10n.studentGroupErrorValidation,
      GroupErrorKind.inviteNotAllowed => l10n.studentGroupErrorInviteNotAllowed,
      GroupErrorKind.unknown => l10n.errorUnknown,
    };

void showGroupSnack(BuildContext context, String message) {
  ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

void showGroupFailure(BuildContext context, Failure failure) => showGroupSnack(
  context,
  groupFailureText(AppLocalizations.of(context)!, failure),
);

String groupRoleLabel(AppLocalizations l10n, GroupRole role) => switch (role) {
  GroupRole.owner => l10n.studentGroupRoleOwner,
  GroupRole.admin => l10n.studentGroupRoleAdmin,
  GroupRole.moderator => l10n.studentGroupRoleModerator,
  GroupRole.member => l10n.studentGroupRoleMember,
};

String groupPrivacyLabel(AppLocalizations l10n, GroupPrivacy p) => switch (p) {
  GroupPrivacy.public => l10n.studentGroupPrivacyPublic,
  GroupPrivacy.private => l10n.studentGroupPrivacyPrivate,
  GroupPrivacy.secret => l10n.studentGroupPrivacySecret,
};

String groupPrivacyHint(AppLocalizations l10n, GroupPrivacy p) => switch (p) {
  GroupPrivacy.public => l10n.studentGroupPrivacyPublicHint,
  GroupPrivacy.private => l10n.studentGroupPrivacyPrivateHint,
  GroupPrivacy.secret => l10n.studentGroupPrivacySecretHint,
};

String groupTypeLabel(AppLocalizations l10n, GroupType t) => switch (t) {
  GroupType.study => l10n.studentGroupTypeStudy,
  GroupType.classGroup => l10n.studentGroupTypeClass,
  GroupType.course => l10n.studentGroupTypeCourse,
  GroupType.custom => l10n.studentGroupTypeCustom,
};

/// Lý do từ chối mời theo `code` của backend.
String groupInviteRejectReason(AppLocalizations l10n, String code) =>
    switch (code) {
      'GROUP_ALREADY_MEMBER' => l10n.studentGroupRejectAlreadyMember,
      'GROUP_MEMBER_BANNED' => l10n.studentGroupRejectBanned,
      'GROUP_FULL' => l10n.studentGroupRejectFull,
      'GROUP_INVITE_NOT_ALLOWED' => l10n.studentGroupRejectNotAllowed,
      _ => l10n.studentGroupRejectUnknown,
    };

IconData groupPrivacyIcon(GroupPrivacy p) => switch (p) {
  GroupPrivacy.public => Icons.public_rounded,
  GroupPrivacy.private => Icons.lock_outline_rounded,
  GroupPrivacy.secret => Icons.visibility_off_outlined,
};

String groupMemberCountText(AppLocalizations l10n, StudyGroup g) =>
    g.maxMembers > 0
    ? l10n.studentGroupMemberCountMax(g.memberCount, g.maxMembers)
    : l10n.studentGroupMemberCount(g.memberCount);

/// Hộp xác nhận; [inputHint] khác null → kèm ô nhập tuỳ chọn.
/// Trả null khi huỷ, ngược lại là text đã nhập ('' nếu không có ô).
Future<String?> confirmGroupAction(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = false,
  String? inputHint,
  int maxLength = groupJoinMessageMaxLength,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _GroupConfirmDialog(
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      destructive: destructive,
      inputHint: inputHint,
      maxLength: maxLength,
    ),
  );
}

class _GroupConfirmDialog extends StatefulWidget {
  const _GroupConfirmDialog({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.destructive,
    required this.inputHint,
    required this.maxLength,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final bool destructive;
  final String? inputHint;
  final int maxLength;

  @override
  State<_GroupConfirmDialog> createState() => _GroupConfirmDialogState();
}

class _GroupConfirmDialogState extends State<_GroupConfirmDialog> {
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
    return AlertDialog(
      title: Text(widget.title),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.message.isNotEmpty) Text(widget.message),
          if (widget.inputHint != null) ...[
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('group-confirm-input'),
              controller: _controller,
              maxLength: widget.maxLength,
              minLines: 2,
              maxLines: 4,
              decoration: InputDecoration(hintText: widget.inputHint),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const ValueKey('group-confirm-ok'),
          style: widget.destructive
              ? FilledButton.styleFrom(
                  backgroundColor: cs.error,
                  foregroundColor: cs.onError,
                )
              : null,
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}

/// Nhãn nhỏ (quyền riêng tư / vai).
class GroupChip extends StatelessWidget {
  const GroupChip({super.key, required this.label, this.icon});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: cs.secondaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: cs.onSecondaryContainer),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              style: tt.labelSmall?.copyWith(color: cs.onSecondaryContainer),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// Một dòng nhóm trong danh sách.
class GroupTile extends StatelessWidget {
  const GroupTile({super.key, required this.group, required this.onTap});

  final StudyGroup group;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final role = group.myRole;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CachedAvatar(url: group.avatarUrl, name: group.name, radius: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    group.name,
                    style: tt.titleSmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (group.description != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      group.description!,
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      GroupChip(
                        icon: groupPrivacyIcon(group.privacy),
                        label: groupPrivacyLabel(l10n, group.privacy),
                      ),
                      if (role != null)
                        GroupChip(label: groupRoleLabel(l10n, role))
                      else if (group.hasPendingRequest)
                        GroupChip(
                          icon: Icons.schedule_rounded,
                          label: l10n.studentGroupRequested,
                        ),
                      Text(
                        groupMemberCountText(l10n, group),
                        style: tt.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lỗi toàn khối + nút thử lại, cuộn được để kéo làm mới.
class GroupFailureView extends StatelessWidget {
  const GroupFailureView({
    super.key,
    required this.failure,
    required this.onRetry,
  });

  final Failure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(24),
      children: [
        Icon(Icons.error_outline_rounded, size: 40, color: cs.error),
        const SizedBox(height: 12),
        Text(groupFailureText(l10n, failure), textAlign: TextAlign.center),
        const SizedBox(height: 12),
        Center(
          child: OutlinedButton(
            onPressed: onRetry,
            child: Text(l10n.tryAgainButton),
          ),
        ),
      ],
    );
  }
}

/// Thông điệp trống/gợi ý, cuộn được để kéo làm mới.
class GroupMessageView extends StatelessWidget {
  const GroupMessageView({
    super.key,
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(24),
      children: [
        Icon(icon, size: 40, color: cs.outline),
        const SizedBox(height: 12),
        Text(message, textAlign: TextAlign.center),
        if (actionLabel != null && onAction != null) ...[
          const SizedBox(height: 12),
          Center(
            child: FilledButton.tonal(
              onPressed: onAction,
              child: Text(actionLabel!),
            ),
          ),
        ],
      ],
    );
  }
}

/// Load lần đầu khi list được build.
class GroupAutoLoad extends StatefulWidget {
  const GroupAutoLoad({super.key, required this.cubit, required this.child});

  final GroupPagedCubit<dynamic> cubit;
  final Widget child;

  @override
  State<GroupAutoLoad> createState() => _GroupAutoLoadState();
}

class _GroupAutoLoadState extends State<GroupAutoLoad> {
  @override
  void initState() {
    super.initState();
    if (widget.cubit.state.status == GroupPagedStatus.initial) {
      widget.cubit.load();
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// List phân trang dùng chung: loading / lỗi / trống / data + xem thêm.
class GroupPagedList<T> extends StatelessWidget {
  const GroupPagedList({
    super.key,
    required this.cubit,
    required this.itemBuilder,
    required this.empty,
  });

  final GroupPagedCubit<T> cubit;
  final Widget Function(BuildContext context, T item, bool busy) itemBuilder;
  final Widget empty;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<GroupPagedCubit<T>, GroupPagedState<T>>(
      bloc: cubit,
      builder: (context, state) {
        final failure = state.failure;
        final Widget body;
        if (state.items.isEmpty &&
            (state.status == GroupPagedStatus.loading ||
                state.status == GroupPagedStatus.initial)) {
          body = ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: const [
              Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              ),
            ],
          );
        } else if (state.items.isEmpty && failure != null) {
          body = GroupFailureView(failure: failure, onRetry: cubit.load);
        } else if (state.items.isEmpty) {
          body = empty;
        } else {
          final loadMoreFailure = state.loadMoreFailure;
          body = ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            // Chừa chỗ cho FAB "Tạo nhóm"
            padding: const EdgeInsets.fromLTRB(0, 8, 0, 88),
            children: [
              // Làm mới lỗi nhưng còn data cũ
              if (failure != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Text(
                    '${l10n.studentGroupRefreshFailed} '
                    '${groupFailureText(l10n, failure)}',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              for (final item in state.items)
                itemBuilder(context, item, state.isBusy(cubit.idOf(item))),
              if (state.isLoadingMore)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              else if (loadMoreFailure != null) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    '${l10n.studentGroupLoadMoreFailed} '
                    '${groupFailureText(l10n, loadMoreFailure)}',
                    textAlign: TextAlign.center,
                  ),
                ),
                TextButton(
                  onPressed: cubit.loadMore,
                  child: Text(l10n.tryAgainButton),
                ),
              ] else if (state.hasMore)
                TextButton(
                  key: const ValueKey('group-load-more'),
                  onPressed: cubit.loadMore,
                  child: Text(l10n.studentGroupLoadMore),
                ),
            ],
          );
        }
        return RefreshIndicator(onRefresh: cubit.refresh, child: body);
      },
    );
  }
}
