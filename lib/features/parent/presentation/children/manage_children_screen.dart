import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_cubit.dart';
import 'package:study/features/parent/bloc/manage_children/manage_children_cubit.dart';
import 'package:study/features/parent/bloc/manage_children/manage_children_state.dart';
import 'package:study/features/parent/bloc/parent_invitations/parent_invitations_cubit.dart';
import 'package:study/features/parent/bloc/parent_link/parent_link_cubit.dart';
import 'package:study/features/parent/bloc/parent_link/parent_link_state.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';
import 'package:study/features/parent/presentation/children/add_child_screen.dart';
import 'package:study/features/parent/presentation/children/child_detail_screen.dart';
import 'package:study/features/parent/presentation/children/parent_link_messages.dart';
import 'package:study/features/parent/presentation/children/widgets/parent_flat_section.dart';
import 'package:study/features/parent/presentation/children/widgets/pending_invitations_section.dart';
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';
import 'package:study/features/parent/repository/parent_invitation_repository.dart';
import 'package:study/features/parent/repository/parent_link_repository.dart';
import 'package:study/features/parent/repository/parent_link_repository_impl.dart';
import 'package:study/features/student/data/models/family_link_model.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Kết quả khi rời [ManageChildrenScreen].
@immutable
class ManageChildrenResult {
  const ManageChildrenResult({required this.changed, this.latestChildIds});

  /// Danh sách con đổi so với lần load đầu trong màn (unlink / con mới).
  final bool changed;

  /// Id con của lần load thành công gần nhất; null nếu chưa load được.
  final Set<String>? latestChildIds;
}

class ManageChildrenScreen extends StatelessWidget {
  const ManageChildrenScreen({
    super.key,
    this.linkRepository,
    this.invitationRepository,
    this.onChildrenChanged,
    this.onChildrenLoaded,
    this.onOpenLearning,
  });

  /// Inject cho test; mặc định build từ [ParentHomeApiClient] trong DI.
  final ParentLinkRepository? linkRepository;

  /// Lời mời từ con; null + chưa đăng ký DI → ẩn mục lời mời.
  final ParentInvitationRepository? invitationRepository;

  /// Gọi khi danh sách con khác lúc mở màn.
  final VoidCallback? onChildrenChanged;

  /// Gọi mỗi lần load danh sách con thành công.
  final ValueChanged<Set<String>>? onChildrenLoaded;

  /// Chuyển sang tab Học tập (từ Chi tiết con).
  final VoidCallback? onOpenLearning;

  /// Push màn, trả về thay đổi + danh sách con mới nhất khi quay lại.
  // Dùng callback thay vì pop(result) để back/swipe hệ thống vẫn trả đúng
  static Future<ManageChildrenResult> push(
    BuildContext context, {
    VoidCallback? onOpenLearning,
  }) async {
    var changed = false;
    Set<String>? latest;
    await Navigator.of(context).push<void>(
      parentScopedRoute<void>(
        context,
        (_) => ManageChildrenScreen(
          onChildrenChanged: () => changed = true,
          onChildrenLoaded: (ids) => latest = ids,
          onOpenLearning: onOpenLearning,
        ),
      ),
    );
    return ManageChildrenResult(changed: changed, latestChildIds: latest);
  }

  @override
  Widget build(BuildContext context) {
    final invitations =
        invitationRepository ??
        (diContainer.isRegistered<ParentInvitationRepository>()
            ? diContainer<ParentInvitationRepository>()
            : null);
    final link =
        linkRepository ??
        ParentLinkRepositoryImpl(
          apiClient: diContainer.isRegistered<ParentHomeApiClient>()
              ? diContainer<ParentHomeApiClient>()
              : null,
        );
    return MultiBlocProvider(
      providers: [
        if (invitations != null)
          BlocProvider(
            create: (_) => ParentInvitationsCubit(invitations)..load(),
          ),
        BlocProvider(
          create: (_) =>
              ManageChildrenCubit(context.read<AuthRepository>())
                ..loadChildren(),
        ),
        BlocProvider(create: (_) => ParentLinkCubit(link)..loadSentRequests()),
      ],
      child: _ManageChildrenContent(
        linkRepository: link,
        onChildrenChanged: onChildrenChanged,
        onChildrenLoaded: onChildrenLoaded,
        onOpenLearning: onOpenLearning,
      ),
    );
  }
}

class _ManageChildrenContent extends StatefulWidget {
  const _ManageChildrenContent({
    required this.linkRepository,
    this.onChildrenChanged,
    this.onChildrenLoaded,
    this.onOpenLearning,
  });

  final VoidCallback? onChildrenChanged;
  final ValueChanged<Set<String>>? onChildrenLoaded;
  final VoidCallback? onOpenLearning;

  /// Dùng chung cho màn Liên kết con.
  final ParentLinkRepository linkRepository;

  @override
  State<_ManageChildrenContent> createState() => _ManageChildrenContentState();
}

class _ManageChildrenContentState extends State<_ManageChildrenContent> {
  // Vừa gửi yêu cầu từ màn Liên kết con → hiện dòng báo xanh
  bool _justSent = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasInvitations = context.read<ParentInvitationsCubit?>() != null;
    return MultiBlocListener(
      listeners: [
        BlocListener<ManageChildrenCubit, ManageChildrenState>(
          listenWhen: (_, curr) =>
              curr is ManageChildrenSuccess && curr.childrenChanged,
          listener: (_, _) => widget.onChildrenChanged?.call(),
        ),
        // Báo list mới nhất để caller đối chiếu với list shell đang giữ
        BlocListener<ManageChildrenCubit, ManageChildrenState>(
          listenWhen: (_, curr) => curr is ManageChildrenSuccess,
          listener: (_, state) => widget.onChildrenLoaded?.call(
            (state as ManageChildrenSuccess).children.map((c) => c.id).toSet(),
          ),
        ),
        // Unlink xong: báo changed ngay rồi mới reload list
        BlocListener<ParentLinkCubit, ParentLinkState>(
          listenWhen: (prev, curr) =>
              prev.childrenSyncSeq != curr.childrenSyncSeq,
          listener: (context, _) {
            widget.onChildrenChanged?.call();
            context.read<ManageChildrenCubit>().refresh();
          },
        ),
        if (hasInvitations) ...[
          // Chấp nhận lời mời → con mới: báo changed + reload list
          BlocListener<ParentInvitationsCubit, ParentInvitationsState>(
            listenWhen: (prev, curr) =>
                prev.childrenSyncSeq != curr.childrenSyncSeq,
            listener: (context, _) {
              widget.onChildrenChanged?.call();
              context.read<ManageChildrenCubit>().refresh();
            },
          ),
          BlocListener<ParentInvitationsCubit, ParentInvitationsState>(
            listenWhen: (prev, curr) =>
                curr.notice != null && prev.notice != curr.notice,
            listener: (context, state) {
              final notice = state.notice!;
              final text = notice.isError
                  ? l10n.parentP5InvitationRespondFailed
                  : notice.accepted
                  ? l10n.parentP5InvitationAccepted
                  : l10n.parentP5InvitationRejected;
              _snack(context, text, isError: notice.isError);
            },
          ),
        ],
        BlocListener<ParentLinkCubit, ParentLinkState>(
          listenWhen: (prev, curr) =>
              curr.notice != null && prev.notice != curr.notice,
          listener: (context, state) {
            final notice = state.notice!;
            _snack(
              context,
              l10n.parentLinkNoticeMessage(notice),
              isError: notice.isError,
            );
          },
        ),
      ],
      // Giữ route tới khi DELETE unlink xong để kết quả sync về shell
      child: BlocSelector<ParentLinkCubit, ParentLinkState, bool>(
        selector: (state) => state.unlinkingChildId != null,
        builder: (context, isUnlinking) => PopScope(
          canPop: !isUnlinking,
          child: Scaffold(
            appBar: AppBar(title: Text(l10n.parentManageChildren)),
            body: BlocBuilder<ManageChildrenCubit, ManageChildrenState>(
              builder: (context, state) => switch (state) {
                ManageChildrenInitial() ||
                ManageChildrenLoading() => const _ChildrenSkeleton(),
                ManageChildrenFailure(:final message, :final isUnexpected) =>
                  AppStateView(
                    icon: Icons.cloud_off_rounded,
                    isError: true,
                    title: isUnexpected
                        ? l10n.parentManageChildrenError(message)
                        : message,
                    actionLabel: l10n.tryAgainButton,
                    onAction: () =>
                        context.read<ManageChildrenCubit>().refresh(),
                  ),
                ManageChildrenSuccess(:final children) => _ChildrenBody(
                  children: children,
                  justSent: _justSent,
                  hasInvitations: hasInvitations,
                  onChildTap: (child) => _openDetail(context, child),
                ),
              },
            ),
            bottomNavigationBar: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.md,
                ),
                child: AppButton(
                  key: const Key('manage_children_add'),
                  label: l10n.parentChildLinkMore,
                  icon: Icons.add_rounded,
                  onPressed: () => _openAddChild(context),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _snack(BuildContext context, String text, {required bool isError}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
        ),
      );
  }

  Future<void> _openAddChild(BuildContext context) async {
    final sent = await Navigator.push<bool>(
      context,
      parentScopedRoute<bool>(
        context,
        (_) => AddChildScreen(repository: widget.linkRepository),
      ),
    );
    if (!context.mounted) return;
    if (sent == true) setState(() => _justSent = true);
    unawaited(context.read<ManageChildrenCubit>().refresh());
    unawaited(context.read<ParentLinkCubit>().loadSentRequests());
  }

  // Chi tiết con dùng chung ParentLinkCubit để unlink sync về list này
  void _openDetail(BuildContext context, UserModel child) {
    final link = context.read<ParentLinkCubit>();
    Navigator.of(context).push<bool>(
      parentScopedRoute<bool>(
        context,
        (_) => BlocProvider.value(
          value: link,
          child: ChildDetailScreen(
            child: child,
            onOpenLearning: widget.onOpenLearning,
          ),
        ),
      ),
    );
  }
}

class _ChildrenBody extends StatelessWidget {
  const _ChildrenBody({
    required this.children,
    required this.justSent,
    required this.hasInvitations,
    required this.onChildTap,
  });

  final List<UserModel> children;
  final bool justSent;
  final bool hasInvitations;
  final ValueChanged<UserModel> onChildTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final scope = context.read<ParentChildScopeCubit?>()?.state;
    return RefreshIndicator(
      onRefresh: () => Future.wait([
        context.read<ManageChildrenCubit>().refresh(),
        context.read<ParentLinkCubit>().loadSentRequests(),
      ]),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
        children: [
          if (justSent)
            Padding(
              key: const Key('manage_children_sent_note'),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                0,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.check_circle_outline_rounded,
                    color: context.tokens.success,
                    size: AppIconSize.md,
                  ),
                  AppSpacing.hGap8,
                  Expanded(
                    child: Text(
                      l10n.parentLinkRequestSent,
                      style: tt.bodyMedium?.copyWith(
                        color: context.tokens.success,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (hasInvitations) const PendingInvitationsSection(),
          if (children.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xl),
              child: AppStateView(
                icon: Icons.family_restroom_rounded,
                title: l10n.parentChildrenEmptyTitle,
                message: l10n.parentChildrenEmptyBody,
              ),
            )
          else
            ParentFlatSection(
              title: l10n.parentChildrenLinkedTitle,
              children: [
                for (final child in children)
                  AppListRow(
                    key: Key('child_card_${child.id}'),
                    leading: ParentRowAvatar(
                      name: child.fullName ?? child.username ?? '?',
                      url: child.avatarUrl,
                    ),
                    title:
                        child.fullName ??
                        child.username ??
                        l10n.parentChildNoName,
                    subtitle:
                        scope?.childById(child.id)?.className ?? child.email,
                    onTap: () => onChildTap(child),
                  ),
              ],
            ),
          const _PendingRequestsSection(),
        ],
      ),
    );
  }
}

/// Yêu cầu liên kết đã gửi, chỉ còn mục đang chờ con xác nhận.
class _PendingRequestsSection extends StatelessWidget {
  const _PendingRequestsSection();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return BlocBuilder<ParentLinkCubit, ParentLinkState>(
      buildWhen: (prev, curr) =>
          prev.status != curr.status ||
          prev.sentRequests != curr.sentRequests ||
          prev.loadFailure != curr.loadFailure ||
          prev.cancellingRequestId != curr.cancellingRequestId ||
          prev.isBusy != curr.isBusy,
      builder: (context, state) {
        final pending = state.sentRequests
            .where((r) => r.status == 'pending')
            .toList();
        final showError = state.hasLoadError;
        if (pending.isEmpty && !showError) return const SizedBox.shrink();
        return ParentFlatSection(
          title: l10n.parentChildrenPendingTitle,
          children: [
            if (showError)
              AppListRow(
                key: const Key('sent_requests_reload_error'),
                title: l10n.parentLinkLoadErrorMessage(state.loadFailure),
                subtitleColor: cs.error,
                trailing: TextButton(
                  onPressed: state.isBusy
                      ? null
                      : () =>
                            context.read<ParentLinkCubit>().loadSentRequests(),
                  child: Text(l10n.tryAgainButton),
                ),
              ),
            for (final r in pending)
              AppListRow(
                key: Key('sent_request_${r.id}'),
                // Pending chỉ hiện email đã nhập, không lộ tên học sinh
                title: r.studentEmail,
                subtitle: l10n.parentLinkStatusPending,
                subtitleColor: context.tokens.streak,
                trailing: state.cancellingRequestId == r.id
                    ? const SizedBox.square(
                        dimension: AppIconSize.md,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : TextButton(
                        onPressed: state.isBusy
                            ? null
                            : () => _confirmCancel(context, r),
                        child: Text(
                          l10n.parentLinkCancelRequest,
                          style: tt.labelLarge,
                        ),
                      ),
              ),
          ],
        );
      },
    );
  }

  Future<void> _confirmCancel(
    BuildContext context,
    ParentLinkRequestModel request,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.parentLinkCancelRequestTitle),
        content: Text(
          l10n.parentLinkCancelRequestContent(request.studentEmail),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.parentNo),
          ),
          FilledButton(
            key: const Key('sent_request_cancel_confirm'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.parentLinkCancelRequest),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await context.read<ParentLinkCubit>().cancelRequest(request.id);
  }
}

class _ChildrenSkeleton extends StatelessWidget {
  const _ChildrenSkeleton();

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
    children: [
      for (var i = 0; i < 3; i++)
        const Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: Row(
            children: [
              AppSkeleton(
                width: AppIconSize.avatar,
                height: AppIconSize.avatar,
                radius: AppRadius.full,
              ),
              AppSpacing.hGap12,
              Expanded(child: AppSkeleton(height: AppIconSize.sm)),
            ],
          ),
        ),
    ],
  );
}
