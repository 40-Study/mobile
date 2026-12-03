import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/groups/group_list_cubits.dart';
import 'package:study/features/student/bloc/groups/group_paged_cubit.dart';
import 'package:study/features/student/data/groups/group_models.dart';
import 'package:study/features/student/presentation/groups/group_widgets.dart';
import 'package:study/features/student/presentation/groups/open_groups.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/widgets/cached_avatar.dart';

/// G4: yêu cầu tham gia đang chờ (OWNER/ADMIN/MODERATOR, nhóm cần duyệt).
class GroupRequestsScreen extends StatelessWidget {
  const GroupRequestsScreen({
    super.key,
    required this.deps,
    required this.group,
  });

  final GroupsDeps deps;
  final StudyGroup group;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GroupRequestsCubit(deps.repository, group.id)..load(),
      child: const _RequestsView(),
    );
  }
}

class _RequestsView extends StatelessWidget {
  const _RequestsView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<GroupRequestsCubit>();
    return MultiBlocListener(
      listeners: [
        BlocListener<GroupRequestsCubit, GroupPagedState<GroupJoinRequest>>(
          listenWhen: (a, b) =>
              a.actionSeq != b.actionSeq && b.actionFailure != null,
          listener: (context, s) => showGroupFailure(context, s.actionFailure!),
        ),
        BlocListener<GroupRequestsCubit, GroupPagedState<GroupJoinRequest>>(
          listenWhen: (a, b) => a.changeSeq != b.changeSeq,
          listener: (context, s) => showGroupSnack(
            context,
            s.lastAction == GroupItemAction.approve
                ? l10n.studentGroupApprovedToast
                : l10n.studentGroupRejectedToast,
          ),
        ),
      ],
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.studentGroupRequests)),
        body: GroupPagedList<GroupJoinRequest>(
          cubit: cubit,
          empty: GroupMessageView(
            icon: Icons.how_to_reg_outlined,
            message: l10n.studentGroupRequestsEmpty,
          ),
          itemBuilder: (context, request, busy) =>
              _RequestTile(request: request, busy: busy),
        ),
      ),
    );
  }
}

class _RequestTile extends StatelessWidget {
  const _RequestTile({required this.request, required this.busy});

  final GroupJoinRequest request;
  final bool busy;

  String _name(AppLocalizations l10n) => request.userName.isEmpty
      ? l10n.studentGroupAnonymousMember
      : request.userName;

  Future<void> _approve(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<GroupRequestsCubit>();
    final ok = await confirmGroupAction(
      context,
      title: l10n.studentGroupApproveTitle,
      message: l10n.studentGroupApproveMessage(_name(l10n)),
      confirmLabel: l10n.studentGroupApprove,
    );
    if (ok == null) return;
    await cubit.approve(request.id);
  }

  Future<void> _reject(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<GroupRequestsCubit>();
    final reason = await confirmGroupAction(
      context,
      title: l10n.studentGroupRejectTitle,
      message: l10n.studentGroupRejectMessage(_name(l10n)),
      confirmLabel: l10n.studentGroupReject,
      destructive: true,
      inputHint: l10n.studentGroupRejectReasonHint,
    );
    if (reason == null) return;
    await cubit.reject(request.id, reason: reason);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final name = _name(l10n);
    final tokens = context.tokens;
    return Padding(
      key: ValueKey('request-${request.id}'),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CachedAvatar(url: request.avatarUrl, name: name, radius: 22),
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
                if (request.message != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      request.message!,
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ),
                const SizedBox(height: AppSpacing.sm),
                // Nút ngay dưới tên để không tràn ở màn hẹp/chữ to
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    FilledButton.icon(
                      key: ValueKey('request-approve-${request.id}'),
                      style: FilledButton.styleFrom(
                        backgroundColor: tokens.success,
                        foregroundColor: tokens.onSuccess,
                      ),
                      onPressed: busy ? null : () => _approve(context),
                      icon: const Icon(Icons.check_rounded),
                      label: Text(l10n.studentGroupApprove),
                    ),
                    OutlinedButton(
                      key: ValueKey('request-reject-${request.id}'),
                      onPressed: busy ? null : () => _reject(context),
                      child: Text(l10n.studentGroupReject),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
