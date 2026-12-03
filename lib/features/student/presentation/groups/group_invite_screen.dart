import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/groups/group_invite_cubit.dart';
import 'package:study/features/student/data/friends/friends_repository.dart';
import 'package:study/features/student/data/groups/group_models.dart';
import 'package:study/features/student/presentation/friends/community_ui.dart';
import 'package:study/features/student/presentation/groups/group_widgets.dart';
import 'package:study/features/student/presentation/groups/open_groups.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';
import 'package:study/widgets/cached_avatar.dart';

/// G4: chọn nhiều bạn bè để mời vào nhóm (OWNER/ADMIN/MODERATOR).
class GroupInviteScreen extends StatelessWidget {
  const GroupInviteScreen({
    super.key,
    required this.deps,
    required this.friends,
    required this.group,
  });

  final GroupsDeps deps;
  final FriendsRepository friends;
  final StudyGroup group;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GroupInviteCubit(
        deps.repository,
        friends,
        group.id,
        debounce: deps.keywordDebounce,
      )..load(),
      child: const _InviteView(),
    );
  }
}

class _InviteView extends StatelessWidget {
  const _InviteView();

  Future<void> _showResult(BuildContext context, GroupInviteState s) {
    final l10n = AppLocalizations.of(context)!;
    final result = s.result!;
    // Kết quả mời hiện sheet đáy
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (ctx) {
        final tt = Theme.of(ctx).textTheme;
        final cs = Theme.of(ctx).colorScheme;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            0,
            AppSpacing.xl,
            AppSpacing.lg,
          ),
          child: Column(
            key: const ValueKey('group-invite-result'),
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.studentGroupInviteResultTitle, style: tt.titleLarge),
              const SizedBox(height: AppSpacing.md),
              if (result.invited.isNotEmpty)
                CommunityNoteLine(
                  icon: Icons.check_circle_outline_rounded,
                  color: ctx.tokens.success,
                  text: l10n.studentGroupInvitedCount(result.invited.length),
                ),
              for (final e in result.rejected.entries)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: CommunityNoteLine(
                    icon: Icons.error_outline_rounded,
                    color: cs.error,
                    text: l10n.studentGroupInviteRejectedLine(
                      s.resultNames[e.key] ?? l10n.studentGroupAnonymousMember,
                      groupInviteRejectReason(l10n, e.value),
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                style: communityConfirmStyle(ctx),
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(l10n.studentGroupInviteDone),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<GroupInviteCubit>();
    return MultiBlocListener(
      listeners: [
        BlocListener<GroupInviteCubit, GroupInviteState>(
          listenWhen: (a, b) => a.resultSeq != b.resultSeq,
          listener: _showResult,
        ),
        BlocListener<GroupInviteCubit, GroupInviteState>(
          listenWhen: (a, b) =>
              a.submitSeq != b.submitSeq && b.submitFailure != null,
          listener: (context, s) => showGroupFailure(context, s.submitFailure!),
        ),
      ],
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.studentGroupInvite)),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.xs,
              ),
              child: TextField(
                key: const ValueKey('group-invite-search'),
                onChanged: cubit.keywordChanged,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: l10n.studentGroupInviteSearchHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                ),
              ),
            ),
            Expanded(
              child: BlocBuilder<GroupInviteCubit, GroupInviteState>(
                builder: (context, s) {
                  final failure = s.failure;
                  if (s.friends.isEmpty &&
                      (s.status == GroupInviteStatus.loading ||
                          s.status == GroupInviteStatus.initial)) {
                    return const CommunitySkeletonList();
                  }
                  if (s.friends.isEmpty && failure != null) {
                    return GroupFailureView(
                      failure: failure,
                      onRetry: cubit.load,
                    );
                  }
                  if (s.friends.isEmpty) {
                    return GroupMessageView(
                      icon: Icons.people_outline_rounded,
                      message: s.keyword.isEmpty
                          ? l10n.studentGroupInviteEmpty
                          : l10n.studentGroupInviteEmptyFiltered,
                    );
                  }
                  return ListView(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm,
                    ),
                    children: [
                      for (final (i, u) in s.friends.indexed) ...[
                        if (i > 0) const CommunityRowDivider(indent: 72),
                        CheckboxListTile(
                          key: ValueKey('invite-${u.id}'),
                          value: s.selected.containsKey(u.id),
                          // Đủ giới hạn → khoá người chưa chọn
                          onChanged:
                              s.submitting ||
                                  (s.isSelectionFull &&
                                      !s.selected.containsKey(u.id))
                              ? null
                              : (_) => cubit.toggle(u),
                          secondary: CachedAvatar(
                            url: u.avatarUrl,
                            name: u.displayName,
                          ),
                          title: Text(
                            u.displayName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                      if (s.loadMoreFailure != null && !s.isLoadingMore) ...[
                        Padding(
                          key: const ValueKey('group-invite-load-more-error'),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                          ),
                          child: Text(
                            '${l10n.studentGroupLoadMoreFailed} '
                            '${groupFailureText(l10n, s.loadMoreFailure!)}',
                            textAlign: TextAlign.center,
                          ),
                        ),
                        TextButton(
                          onPressed: cubit.loadMore,
                          child: Text(l10n.tryAgainButton),
                        ),
                      ] else if (s.isLoadingMore)
                        const Padding(
                          padding: EdgeInsets.all(AppSpacing.lg),
                          child: Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      else if (s.hasMore)
                        TextButton(
                          onPressed: cubit.loadMore,
                          child: Text(l10n.studentGroupLoadMore),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
        bottomNavigationBar: BlocBuilder<GroupInviteCubit, GroupInviteState>(
          builder: (context, s) => CommunityFootBar(
            top: Text(
              l10n.studentGroupInviteLimit(groupInviteMax),
              key: ValueKey('group-invite-limit-${s.isSelectionFull}'),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                // Đủ giới hạn → nhấn mạnh lý do không chọn thêm được
                color: s.isSelectionFull
                    ? Theme.of(context).colorScheme.error
                    : Theme.of(context).colorScheme.onSurfaceVariant,
                fontWeight: s.isSelectionFull ? FontWeight.w600 : null,
              ),
              textAlign: TextAlign.center,
            ),
            children: [
              AppButton(
                key: const ValueKey('group-invite-submit'),
                label: l10n.studentGroupInviteSend(s.selected.length),
                icon: Icons.send_rounded,
                loading: s.submitting,
                onPressed: s.canSubmit ? cubit.submit : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
