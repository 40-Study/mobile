import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/bloc/payment/parent_tuition_cubit.dart';
import 'package:study/features/parent/bloc/payment/parent_tuition_state.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/presentation/children/open_manage_children.dart';
import 'package:study/features/parent/presentation/home/widgets/parent_no_child_view.dart';
import 'package:study/features/parent/presentation/widgets/widgets.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';
import 'package:study/features/student/presentation/notification/notification_screen.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

import 'history/payment_history_screen.dart';
import 'order_detail/parent_order_detail_screen.dart';
import 'widgets/parent_order_card.dart';
import 'widgets/payment_formatters.dart';
import 'widgets/tuition_summary_card.dart';
import 'widgets/tuition_web_link.dart';

/// Tab Học phí phụ huynh — CHỈ XEM đơn của con, thanh toán làm trên web.
class ParentPaymentScreen extends StatefulWidget {
  const ParentPaymentScreen({
    super.key,
    this.repository,
    this.onNavigateToProfile,
    this.hasUnreadNotifications = false,
    this.onNotificationTap,
    this.webBaseUrl,
    this.launcher = launchTuitionUrl,
    this.clock = DateTime.now,
  });

  final ParentPaymentRepository? repository;
  final VoidCallback? onNavigateToProfile;
  // Shell truyền unread từ server + handler để refresh badge khi quay lại
  final bool hasUnreadNotifications;
  final VoidCallback? onNotificationTap;

  /// null → đọc `WEB_URL` từ .env
  final String? webBaseUrl;
  final TuitionUrlLauncher launcher;
  final DateTime Function() clock;

  @override
  State<ParentPaymentScreen> createState() => _ParentPaymentScreenState();
}

class _ParentPaymentScreenState extends State<ParentPaymentScreen> {
  late final ParentPaymentRepository _repository;
  late final ParentTuitionCubit _cubit;
  late final String? _webBaseUrl;

  static const int _recentLimit = 5;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? diContainer<ParentPaymentRepository>();
    _webBaseUrl = widget.webBaseUrl ?? TuitionWebLink.envWebBaseUrl();
    _cubit = ParentTuitionCubit(_repository, clock: widget.clock)..started();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _openManageChildren(BuildContext context) async {
    // Học phí tự giữ state nên reload riêng khi danh sách con đổi
    final changed = await openManageChildren(context);
    if (changed && mounted) await _cubit.refreshed();
  }

  void _openNotifications(BuildContext context) {
    final onTap = widget.onNotificationTap;
    if (onTap != null) return onTap();
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const NotificationScreen()));
  }

  void _openOrder(BuildContext context, ParentChildOrder order) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ParentOrderDetailScreen(
          order: order,
          repository: _repository,
          webBaseUrl: _webBaseUrl,
          launcher: widget.launcher,
          clock: widget.clock,
        ),
      ),
    );
  }

  void _openHistory(BuildContext context, ParentTuitionState state) {
    final selected = state.selectedChildId;
    final scope = selected == null
        ? state.children
        : state.children.where((c) => c.id == selected).toList();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (ctx) => PaymentHistoryScreen(
          repository: _repository,
          children: scope
              .where((c) => !state.deniedChildIds.contains(c.id))
              .toList(),
          clock: widget.clock,
          onOpenOrder: (o) => _openOrder(ctx, o),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ParentAppHeader(
      icon: Icons.account_balance_wallet_rounded,
      categoryLabel: l10n.parentP4HeaderCategory,
      title: l10n.parentP4HeaderTitle,
      hasUnreadNotifications: widget.hasUnreadNotifications,
      onNotificationTap: () => _openNotifications(context),
      onAvatarTap: widget.onNavigateToProfile,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final surfaceBg = Color.alphaBlend(
      cs.primary.withValues(
        alpha: Theme.of(context).brightness == Brightness.light ? 0.045 : 0.065,
      ),
      cs.surfaceContainer,
    );
    return BlocProvider.value(
      value: _cubit,
      child: BlocBuilder<ParentTuitionCubit, ParentTuitionState>(
        builder: (context, state) => Scaffold(
          backgroundColor: surfaceBg,
          body: SafeArea(child: _body(context, state, surfaceBg)),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, ParentTuitionState state, Color bg) {
    final l10n = AppLocalizations.of(context)!;
    final loading =
        state.status == ParentTuitionStatus.initial ||
        state.status == ParentTuitionStatus.loading;

    // Lần đầu chưa có con → spinner toàn màn
    if (loading && state.children.isEmpty) {
      return Column(
        children: [
          _header(context),
          const Expanded(child: Center(child: CircularProgressIndicator())),
        ],
      );
    }

    if (state.status == ParentTuitionStatus.failure && state.children.isEmpty) {
      return Column(
        children: [
          _header(context),
          Expanded(child: _errorContent(context)),
        ],
      );
    }

    if (state.children.isEmpty) {
      return RefreshIndicator(
        onRefresh: _cubit.refreshed,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            _header(context),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: 24,
              ),
              child: ParentNoChildView(
                onLinkChild: () => _openManageChildren(context),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _cubit.refreshed,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: _header(context)),
          SliverPersistentHeader(
            pinned: true,
            delegate: PinnedFamilyScopeHeaderDelegate(
              backgroundColor: bg,
              height: 64,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: FamilyScopeSelector(
                  children: state.children,
                  selectedChildId: state.selectedChildId,
                  showAllOption: true,
                  onSelected: _cubit.childSelected,
                  onLinkChild: () => _openManageChildren(context),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            sliver: SliverList(
              delegate: SliverChildListDelegate(
                _content(context, state, l10n, loading),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _content(
    BuildContext context,
    ParentTuitionState state,
    AppLocalizations l10n,
    bool loading,
  ) {
    final cs = Theme.of(context).colorScheme;
    if (loading) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    if (state.status == ParentTuitionStatus.failure) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 32),
          child: _errorContent(context),
        ),
      ];
    }

    final now = widget.clock();
    final payable = state.orders.where((o) => o.isPayable(now)).toList();
    final others = state.orders.where((o) => !o.isPayable(now)).toList();
    final deniedNames = state.children
        .where((c) => state.deniedChildIds.contains(c.id))
        .map((c) => c.name)
        .toList();
    // Mọi con trong phạm vi đều chặn quyền → không hiện tổng quan 0đ
    final scopeCount = state.selectedChildId == null
        ? state.children.length
        : 1;
    final allDenied = deniedNames.length >= scopeCount;

    return [
      if (state.isDemo) ...[_demoBanner(context), const SizedBox(height: 10)],
      for (final name in deniedNames) ...[
        _infoCard(context, l10n.parentP4PermissionDenied(name)),
        const SizedBox(height: 10),
      ],
      if (!allDenied) ...[
        TuitionSummaryCard(summary: state.summary, partial: state.hasMore),
        const SizedBox(height: 20),
        if (state.orders.isEmpty)
          _infoCard(
            context,
            l10n.parentP4Empty,
            icon: Icons.receipt_long_rounded,
          )
        else ...[
          if (payable.isNotEmpty) ...[
            _sectionTitle(context, l10n.parentP4SectionPending),
            const SizedBox(height: 10),
            for (final o in payable)
              ParentOrderCard(
                order: o,
                onTap: () => _openOrder(context, o),
                footer: TuitionWebAction(
                  uri: TuitionWebLink.childTuitionUri(_webBaseUrl, o.childId),
                  label: l10n.parentP4PayOnWeb,
                  hint: l10n.parentP4PayOnWebHint,
                  launcher: widget.launcher,
                ),
              ),
            const SizedBox(height: 12),
          ],
          if (others.isNotEmpty) ...[
            _sectionTitle(context, l10n.parentP4SectionRecent),
            const SizedBox(height: 10),
            for (final o in others.take(_recentLimit))
              ParentOrderCard(
                order: o,
                highlightOverdue: o.isOverdue(now),
                onTap: () => _openOrder(context, o),
              ),
          ],
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => _openHistory(context, state),
              icon: Icon(Icons.receipt_long_rounded, color: cs.primary),
              label: Text(l10n.parentP4AllOrders),
            ),
          ),
        ],
      ],
    ];
  }

  Widget _sectionTitle(BuildContext context, String text) => Text(
    text,
    style: Theme.of(context).textTheme.labelMedium?.copyWith(
      fontWeight: FontWeight.w700,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
      letterSpacing: 0.5,
    ),
  );

  Widget _errorContent(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.parentPaymentLoadFailed, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _cubit.refreshed,
              child: Text(l10n.tryAgainButton),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoCard(
    BuildContext context,
    String text, {
    IconData icon = Icons.lock_outline_rounded,
  }) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: cs.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: tt.bodyMedium?.copyWith(
                color: cs.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Nhãn demo để không nhầm dữ liệu mẫu với học phí thật
  Widget _demoBanner(BuildContext context) {
    final tone = tuitionTone(context, TuitionTone.warning);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: tone.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: tone.border),
      ),
      child: Row(
        children: [
          Icon(Icons.science_outlined, size: 16, color: tone.foreground),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              AppLocalizations.of(context)!.parentPaymentDemoBanner,
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(color: tone.foreground),
            ),
          ),
        ],
      ),
    );
  }
}
