import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/presentation/profile/widgets/settings_section.dart';
import 'package:study/features/student/bloc/family_link/family_link_cubit.dart';
import 'package:study/features/student/bloc/family_link/family_link_state.dart';
import 'package:study/features/student/data/models/family_link_model.dart';
import 'package:study/features/student/presentation/family/family_link_failure_message.dart';
import 'package:study/features/student/presentation/family/parent_permissions_sheet.dart';
import 'package:study/features/student/repository/student_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';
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
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.studentFamilyTitle),
        centerTitle: false,
        backgroundColor: cs.surface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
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
                backgroundColor: notice.isError ? null : context.tokens.success,
              ),
            );
        },
        builder: (context, state) {
          return switch (state) {
            FamilyLinkInitial() || FamilyLinkLoading() => const Center(
              child: CircularProgressIndicator(strokeWidth: 2.5),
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

/// "2011-05-20" → "20/05/2011"; ngày lịch nên tách chuỗi, không qua DateTime.
String familyLinkBirthDateText(String iso) {
  final parts = iso.split('-');
  if (parts.length != 3) return iso;
  return '${parts[2]}/${parts[1]}/${parts[0]}';
}

String _noticeText(BuildContext context, FamilyLinkNotice notice) {
  final l10n = AppLocalizations.of(context)!;
  final fallback = switch (notice.type) {
    FamilyLinkNoticeType.accepted => l10n.studentFamilyAccepted,
    FamilyLinkNoticeType.rejected => l10n.studentFamilyRejected,
    FamilyLinkNoticeType.unlinked => l10n.studentFamilyUnlinked,
    FamilyLinkNoticeType.respondFailed => l10n.studentFamilyRespondFailed,
    FamilyLinkNoticeType.unlinkFailed => l10n.studentFamilyUnlinkFailed,
    FamilyLinkNoticeType.permissionsSaved => l10n.parentPermSaved,
    FamilyLinkNoticeType.permissionsFailed => l10n.parentPermSaveFailed,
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
    return SingleChildScrollView(
      child: AppStateView(
        icon: Icons.sync_problem_rounded,
        isError: true,
        title: message,
        actionLabel: AppLocalizations.of(context)!.tryAgainButton,
        onAction: () => context.read<FamilyLinkCubit>().refresh(),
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
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.xxl,
        ),
        children: [
          if (!showPending && !showLinked) const _EmptyView(),
          if (showPending) ...[
            SettingsGroupTitle(l10n.studentFamilyRequestsTitle),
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
          ],
          if (showLinked) ...[
            SettingsGroupTitle(l10n.studentFamilyLinkedParentsTitle),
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
            if (hasLinked)
              SettingsGroup(
                children: [
                  for (final p in state.linkedParents)
                    _LinkedParentCard(
                      parent: p,
                      isBusy: state.isResponding,
                      isUnlinkingThis:
                          state.unlinkingParentId == p.id ||
                          state.updatingParentId == p.id,
                    ),
                ],
              ),
          ],
          if (!showLinked && hasPending)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Text(
                l10n.studentFamilyNoLinkedParents,
                textAlign: TextAlign.center,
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
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: cs.errorContainer,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(
            start: AppSpacing.lg,
            end: AppSpacing.xs,
            top: AppSpacing.xs,
            bottom: AppSpacing.xs,
          ),
          child: Row(
            children: [
              Icon(Icons.sync_problem_rounded, color: cs.onErrorContainer),
              AppSpacing.hGap12,
              Expanded(
                child: Text(
                  message,
                  style: tt.bodyMedium?.copyWith(color: cs.onErrorContainer),
                ),
              ),
              TextButton(
                onPressed: onRetry,
                child: Text(AppLocalizations.of(context)!.tryAgainButton),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppStateView(
      icon: Icons.family_restroom_rounded,
      title: l10n.studentFamilyEmptyTitle,
      message: l10n.studentFamilyEmptySubtitle,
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
    final l10n = AppLocalizations.of(context)!;
    final parent = request.parent;
    final name = parent?.fullName ?? parent?.username ?? l10n.roleParent;

    // Thẻ duy nhất của màn: yêu cầu đang chờ
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: cs.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: cs.outlineVariant),
        ),
        child: Padding(
          padding: AppSpacing.paddingLg,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CachedAvatar(
                    url: parent?.avatarUrl,
                    name: parent?.fullName ?? parent?.username ?? '?',
                    radius: 22,
                  ),
                  AppSpacing.hGap12,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: tt.titleSmall),
                        if (parent != null && parent.email.isNotEmpty)
                          Text(
                            parent.email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: tt.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  AppSpacing.hGap8,
                  _RelationChip(
                    familyLinkRelationshipText(l10n, request.relationship),
                  ),
                ],
              ),
              if (request.studentDateOfBirth != null &&
                  request.studentDateOfBirth!.isNotEmpty) ...[
                AppSpacing.vGap12,
                Text(
                  l10n.studentFamilyRequestDob(
                    familyLinkBirthDateText(request.studentDateOfBirth!),
                  ),
                  key: Key('family_link_request_dob_${request.id}'),
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
              if (request.message != null && request.message!.isNotEmpty) ...[
                AppSpacing.vGap12,
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Text(
                    request.message!,
                    style: tt.bodySmall?.copyWith(fontStyle: FontStyle.italic),
                  ),
                ),
              ],
              AppSpacing.vGap12,
              Row(
                children: [
                  if (isRespondingThis) ...[
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    AppSpacing.hGap12,
                  ],
                  Expanded(
                    child: OutlinedButton(
                      onPressed: isBusy
                          ? null
                          : () => context
                                .read<FamilyLinkCubit>()
                                .respondToRequest(request.id, accept: false),
                      child: Text(l10n.studentFriendDecline),
                    ),
                  ),
                  AppSpacing.hGap8,
                  Expanded(
                    child: FilledButton(
                      onPressed: isBusy
                          ? null
                          : () => context
                                .read<FamilyLinkCubit>()
                                .respondToRequest(request.id, accept: true),
                      child: Text(l10n.studentFriendAccept),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RelationChip extends StatelessWidget {
  const _RelationChip(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width * 0.3,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: cs.primaryContainer,
          borderRadius: AppRadius.borderFull,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: 2,
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: cs.onPrimaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

/// Dòng phụ huynh đã liên kết: dòng phụ tóm tắt quyền xem, bấm mở sheet quyền
/// (3 công tắc + huỷ liên kết). Học viên dưới 18 tuổi (`managedByParent`) có
/// biểu tượng khoá, sheet không có nút huỷ liên kết.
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
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return AppListRow(
      key: Key('family_link_parent_${parent.id}'),
      leading: CachedAvatar(
        url: parent.avatarUrl,
        name: parent.fullName ?? parent.username,
        radius: 20,
      ),
      title: parent.fullName ?? parent.username,
      subtitle: [
        familyLinkRelationshipText(l10n, parent.relationship),
        parentPermSummary(l10n, parent),
      ].join(' · '),
      onTap: isBusy ? null : () => _openPermissions(context),
      trailing: isUnlinkingThis
          ? const Padding(
              padding: EdgeInsets.all(AppSpacing.xs),
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (parent.managedByParent)
                  Tooltip(
                    key: Key('family_link_managed_${parent.id}'),
                    message: l10n.studentFamilyManagedByParent,
                    child: Icon(
                      Icons.lock_outline,
                      size: 20,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
              ],
            ),
    );
  }

  Future<void> _openPermissions(BuildContext context) async {
    final result = await showParentPermissionsSheet(
      context,
      cubit: context.read<FamilyLinkCubit>(),
      parent: parent,
    );
    if (result != ParentPermissionsSheetResult.unlink || !context.mounted) {
      return;
    }
    _confirmUnlink(context);
  }

  void _confirmUnlink(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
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
              Center(
                child: AppIconBadge(
                  Icons.link_off,
                  size: 56,
                  color: cs.onErrorContainer,
                  background: cs.errorContainer,
                ),
              ),
              AppSpacing.vGap16,
              Text(
                l10n.studentFamilyUnlinkConfirmTitle,
                textAlign: TextAlign.center,
                style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              AppSpacing.vGap8,
              Text(
                l10n.studentFamilyUnlinkConfirmMessage(
                  parent.fullName ?? parent.username,
                ),
                textAlign: TextAlign.center,
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
              AppSpacing.vGap24,
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: l10n.cancel,
                      variant: AppButtonVariant.secondary,
                      onPressed: () => Navigator.pop(ctx, false),
                    ),
                  ),
                  AppSpacing.hGap12,
                  Expanded(
                    child: AppButton(
                      label: l10n.confirm,
                      variant: AppButtonVariant.danger,
                      onPressed: () => Navigator.pop(ctx, true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ).then((confirmed) {
      if (confirmed != true || !context.mounted) return;
      // Kết quả hiển thị qua notice của cubit
      context.read<FamilyLinkCubit>().unlinkParent(parent.id);
    });
  }
}
