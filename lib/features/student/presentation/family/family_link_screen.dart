import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/bloc/family_link/family_link_cubit.dart';
import 'package:study/features/student/bloc/family_link/family_link_state.dart';
import 'package:study/features/student/data/models/family_link_model.dart';
import 'package:study/features/student/presentation/family/family_link_failure_message.dart';
import 'package:study/features/student/repository/student_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/widgets/cached_avatar.dart';

class FamilyLinkScreen extends StatelessWidget {
  const FamilyLinkScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // StudentRepository chỉ đăng ký trong DI, không có RepositoryProvider
      // trên widget tree nên context.read sẽ ném ProviderNotFoundException.
      create: (_) => FamilyLinkCubit(diContainer<StudentRepository>())..load(),
      child: const _FamilyLinkContent(),
    );
  }
}

class _FamilyLinkContent extends StatelessWidget {
  const _FamilyLinkContent();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.studentFamilyTitle),
      ),
      body: BlocConsumer<FamilyLinkCubit, FamilyLinkState>(
        // SnackBar chỉ khi có notice mới từ server
        listenWhen: (prev, curr) =>
            curr is FamilyLinkSuccess &&
            curr.notice != null &&
            (prev is! FamilyLinkSuccess || prev.notice != curr.notice),
        listener: (context, state) {
          final notice = (state as FamilyLinkSuccess).notice!;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(_noticeText(context, notice)),
                backgroundColor: notice.isError ? null : Colors.green,
              ),
            );
        },
        builder: (context, state) {
          return switch (state) {
            FamilyLinkInitial() || FamilyLinkLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            FamilyLinkFailure(:final failure) => _ErrorView(
              message: familyLinkFailureText(
                AppLocalizations.of(context)!,
                failure,
                fallback: AppLocalizations.of(context)!.studentFamilyLoadFailed,
              ),
            ),
            FamilyLinkSuccess() => _SuccessView(state: state),
          };
        },
      ),
    );
  }
}

String _noticeText(BuildContext context, FamilyLinkNotice notice) {
  final l10n = AppLocalizations.of(context)!;
  final fallback = switch (notice.type) {
    FamilyLinkNoticeType.accepted => l10n.studentFamilyAccepted,
    FamilyLinkNoticeType.rejected => l10n.studentFamilyRejected,
    FamilyLinkNoticeType.unlinked => l10n.studentFamilyUnlinked,
    FamilyLinkNoticeType.respondFailed => l10n.studentFamilyRespondFailed,
    FamilyLinkNoticeType.unlinkFailed => l10n.studentFamilyUnlinkFailed,
  };
  final failure = notice.failure;
  if (failure == null) return fallback;
  return familyLinkFailureText(l10n, failure, fallback: fallback);
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message),
          AppSpacing.vGap16,
          FilledButton(
            onPressed: () => context.read<FamilyLinkCubit>().refresh(),
            child: Text(AppLocalizations.of(context)!.tryAgainButton),
          ),
        ],
      ),
    );
  }
}

class _SuccessView extends StatelessWidget {
  const _SuccessView({required this.state});
  final FamilyLinkSuccess state;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    final l10n = AppLocalizations.of(context)!;
    final hasPending = state.pendingRequests.isNotEmpty;
    final hasLinked = state.linkedParents.isNotEmpty;
    final pendingFailure = state.pendingRequestsFailure;
    final linkedFailure = state.linkedParentsFailure;
    final showPending = hasPending || pendingFailure != null;
    final showLinked = hasLinked || linkedFailure != null;
    void onRetry() => context.read<FamilyLinkCubit>().refresh();

    return RefreshIndicator(
      onRefresh: () => context.read<FamilyLinkCubit>().refresh(),
      // Always scrollable để kéo làm mới được cả màn rỗng
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          if (!showPending && !showLinked) const _EmptyView(),
          if (showPending) ...[
            Text(
              AppLocalizations.of(context)!.studentFamilyRequestsTitle,
              style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            AppSpacing.vGap8,
            if (pendingFailure != null)
              _SectionError(
                key: const Key('family_link_pending_error'),
                message: familyLinkFailureText(
                  l10n,
                  pendingFailure,
                  fallback: l10n.studentFamilyRequestsLoadFailed,
                ),
                onRetry: state.isResponding ? null : onRetry,
              ),
            ...state.pendingRequests.map(
              (r) => _PendingRequestCard(
                request: r,
                isBusy: state.isResponding,
                isRespondingThis: state.respondingRequestId == r.id,
              ),
            ),
            AppSpacing.vGap24,
          ],
          if (showLinked) ...[
            Text(
              AppLocalizations.of(context)!.studentFamilyLinkedParentsTitle,
              style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            AppSpacing.vGap8,
            if (linkedFailure != null)
              _SectionError(
                key: const Key('family_link_parents_error'),
                message: familyLinkFailureText(
                  l10n,
                  linkedFailure,
                  fallback: l10n.studentFamilyParentsLoadFailed,
                ),
                onRetry: state.isResponding ? null : onRetry,
              ),
            ...state.linkedParents.map(
              (p) => _LinkedParentCard(
                parent: p,
                isBusy: state.isResponding,
                isUnlinkingThis: state.unlinkingParentId == p.id,
              ),
            ),
          ],
          if (!showLinked && hasPending)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: Text(
                AppLocalizations.of(context)!.studentFamilyNoLinkedParents,
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
            ),
        ],
      ),
    );
  }
}

class _SectionError extends StatelessWidget {
  const _SectionError({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      color: cs.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: cs.onErrorContainer),
              ),
            ),
            TextButton(
              onPressed: onRetry,
              child: Text(AppLocalizations.of(context)!.tryAgainButton),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.family_restroom_rounded,
              size: 64,
              color: cs.onSurfaceVariant,
            ),
            AppSpacing.vGap16,
            Text(
              AppLocalizations.of(context)!.studentFamilyEmptyTitle,
              style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            AppSpacing.vGap8,
            Text(
              AppLocalizations.of(context)!.studentFamilyEmptySubtitle,
              textAlign: TextAlign.center,
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _PendingRequestCard extends StatelessWidget {
  const _PendingRequestCard({
    required this.request,
    required this.isBusy,
    required this.isRespondingThis,
  });

  final ParentLinkRequestModel request;
  final bool isBusy;
  final bool isRespondingThis;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final parent = request.parent;

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CachedAvatar(
                  url: parent?.avatarUrl,
                  name: parent?.fullName ?? parent?.username ?? '?',
                  radius: 24,
                ),
                AppSpacing.hGap12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        parent?.fullName ??
                            parent?.username ??
                            AppLocalizations.of(context)!.roleParent,
                        style: tt.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (parent != null && parent.email.isNotEmpty)
                        Text(
                          parent.email,
                          style: tt.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      Text(
                        familyLinkRelationshipText(
                          AppLocalizations.of(context)!,
                          request.relationship,
                        ),
                        style: tt.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (request.message != null && request.message!.isNotEmpty) ...[
              AppSpacing.vGap12,
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest,
                  borderRadius: AppRadius.borderSm,
                ),
                child: Text(
                  request.message!,
                  style: tt.bodySmall?.copyWith(fontStyle: FontStyle.italic),
                ),
              ),
            ],
            AppSpacing.vGap12,
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (isRespondingThis) ...[
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  AppSpacing.hGap12,
                ],
                OutlinedButton(
                  onPressed: isBusy
                      ? null
                      : () => context.read<FamilyLinkCubit>().respondToRequest(
                          request.id,
                          accept: false,
                        ),
                  child: Text(
                    AppLocalizations.of(context)!.studentFriendDecline,
                  ),
                ),
                AppSpacing.hGap8,
                FilledButton(
                  onPressed: isBusy
                      ? null
                      : () => context.read<FamilyLinkCubit>().respondToRequest(
                          request.id,
                          accept: true,
                        ),
                  child: Text(
                    AppLocalizations.of(context)!.studentFriendAccept,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LinkedParentCard extends StatelessWidget {
  const _LinkedParentCard({
    required this.parent,
    required this.isBusy,
    required this.isUnlinkingThis,
  });

  final LinkedParentModel parent;
  final bool isBusy;
  final bool isUnlinkingThis;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ListTile(
        leading: CachedAvatar(
          url: parent.avatarUrl,
          name: parent.fullName ?? parent.username,
          radius: 24,
        ),
        title: Text(
          parent.fullName ?? parent.username,
          style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          familyLinkRelationshipText(
            AppLocalizations.of(context)!,
            parent.relationship,
          ),
          style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
        ),
        trailing: isUnlinkingThis
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : IconButton(
                icon: Icon(Icons.link_off, color: cs.error),
                onPressed: isBusy ? null : () => _confirmUnlink(context),
                tooltip: AppLocalizations.of(
                  context,
                )!.studentFamilyUnlinkTooltip,
              ),
      ),
    );
  }

  void _confirmUnlink(BuildContext context) {
    showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          AppLocalizations.of(context)!.studentFamilyUnlinkConfirmTitle,
        ),
        content: Text(
          AppLocalizations.of(context)!.studentFamilyUnlinkConfirmMessage(
            parent.fullName ?? parent.username,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(AppLocalizations.of(context)!.confirm),
          ),
        ],
      ),
    ).then((confirmed) {
      if (confirmed != true || !context.mounted) return;
      // Kết quả hiển thị qua notice của cubit
      context.read<FamilyLinkCubit>().unlinkParent(parent.id);
    });
  }
}
