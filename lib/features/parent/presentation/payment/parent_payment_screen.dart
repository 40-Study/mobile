import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_cubit.dart';
import 'package:study/features/parent/bloc/payment/parent_tuition_cubit.dart';
import 'package:study/features/parent/bloc/payment/parent_tuition_state.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/presentation/children/open_manage_children.dart';
import 'package:study/features/parent/presentation/home/widgets/parent_no_child_view.dart';
import 'package:study/features/parent/presentation/widgets/widgets.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

import 'history/payment_history_screen.dart';
import 'order_detail/parent_order_detail_screen.dart';
import 'qr/parent_payment_qr_screen.dart';
import 'widgets/parent_order_row.dart';
import 'widgets/payment_formatters.dart';
import 'widgets/receipt_button.dart';

/// Tab Học phí phụ huynh: đơn con tạo, trả hộ bằng VietQR trong app.
///
/// v7: vùng đầu teal 3 số + tấm trắng (segmented + dòng vạch màu).
/// Thanh trên + chọn con do `ParentShell` cấp; màn này theo con đang xem
/// của [ParentChildScopeCubit] (không có scope → tất cả con).
class ParentPaymentScreen extends StatefulWidget {
  const ParentPaymentScreen({
    super.key,
    this.repository,
    this.clock = DateTime.now,
    this.receiptSaver = shareReceiptPdf,
  });

  final ParentPaymentRepository? repository;
  final DateTime Function() clock;
  final ReceiptSaver receiptSaver;

  @override
  State<ParentPaymentScreen> createState() => _ParentPaymentScreenState();
}

class _ParentPaymentScreenState extends State<ParentPaymentScreen> {
  late final ParentPaymentRepository _repository;
  late final ParentTuitionCubit _cubit;
  ParentChildScopeCubit? _scope;
  _RecentFilter _recentFilter = _RecentFilter.all;

  static const int _recentLimit = 5;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? diContainer<ParentPaymentRepository>();
    _cubit = ParentTuitionCubit(_repository, clock: widget.clock);
    _scope = context.read<ParentChildScopeCubit?>();
    final childId = _scope?.state.singleChildId;
    // Có con đang xem thì tải đúng con đó, không thì tất cả
    if (childId != null) {
      _cubit.childSelected(childId);
    } else {
      _cubit.started();
    }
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

  Future<void> _openOrder(BuildContext context, ParentChildOrder order) =>
      _pushThenRefresh(
        context,
        (_) => ParentOrderDetailScreen(
          order: order,
          repository: _repository,
          clock: widget.clock,
          receiptSaver: widget.receiptSaver,
        ),
      );

  // "Thanh toán hộ" trên dòng mở thẳng màn QR
  Future<void> _openPay(BuildContext context, ParentChildOrder order) =>
      _pushThenRefresh(
        context,
        (_) => ParentPaymentQrScreen(
          order: order,
          repository: _repository,
          clock: widget.clock,
          receiptSaver: widget.receiptSaver,
        ),
      );

  Future<void> _pushThenRefresh(
    BuildContext context,
    WidgetBuilder builder,
  ) async {
    await Navigator.of(context).push(parentScopedRoute<void>(context, builder));
    // Trạng thái đơn có thể đã đổi sau khi trả hộ
    if (mounted) await _cubit.refreshed();
  }

  void _openHistory(BuildContext context, ParentTuitionState state) {
    final selected = state.selectedChildId;
    final scope = selected == null
        ? state.children
        : state.children.where((c) => c.id == selected).toList();
    Navigator.of(context).push(
      parentScopedRoute<void>(
        context,
        (ctx) => PaymentHistoryScreen(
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

  @override
  Widget build(BuildContext context) {
    final content = BlocProvider.value(
      value: _cubit,
      child: BlocBuilder<ParentTuitionCubit, ParentTuitionState>(
        builder: (context, state) => Scaffold(
          body: ParentTabScaffold(
            hero: _hero(context, state),
            onRefresh: _cubit.refreshed,
            sheetChildren: _sheet(context, state),
          ),
        ),
      ),
    );
    final scope = _scope;
    if (scope == null) return content;
    // Đổi con ở thanh trên → tải lại học phí của con đó
    return BlocListener<ParentChildScopeCubit, ParentChildScopeState>(
      bloc: scope,
      listenWhen: (a, b) => a.singleChildId != b.singleChildId,
      listener: (_, s) => _cubit.childSelected(s.singleChildId),
      child: content,
    );
  }

  // Mọi con trong phạm vi đều chặn quyền Học phí
  bool _allDenied(ParentTuitionState state) {
    final scopeCount = state.selectedChildId == null
        ? state.children.length
        : 1;
    return state.deniedChildIds.length >= scopeCount;
  }

  /// 3 số: Chờ trả (rút gọn) · Đã trả năm nay · Số đơn chờ.
  /// Chạm số chờ → lọc "Chờ trả". Chưa có dữ liệu → "—".
  Widget _hero(BuildContext context, ParentTuitionState state) {
    final l10n = AppLocalizations.of(context)!;
    final ready =
        state.status == ParentTuitionStatus.success &&
        state.children.isNotEmpty &&
        !_allDenied(state);
    final summary = state.summary;
    final year = widget.clock().year;
    // Đã trả trong năm dương lịch hiện tại, bỏ đơn đã hoàn tiền
    final paidYear = state.orders
        .where(
          (o) =>
              o.isPaid &&
              o.status != ParentOrderStatus.refunded &&
              (o.paidAt ?? o.createdAt).year == year,
        )
        .fold<double>(0, (sum, o) => sum + o.totalAmount);
    final hasPending = summary.pendingCount > 0;
    void showPending() => setState(() => _recentFilter = _RecentFilter.pending);
    return ParentTabHero(
      stats: [
        ParentHeroStat(
          key: const Key('parent_payment_hero_pending'),
          value: ready ? formatVndShort(context, summary.pendingAmount) : null,
          label: l10n.parentPaySegmentPending,
          tone: ready && hasPending ? ParentTone.warning : ParentTone.neutral,
          onTap: ready ? showPending : null,
        ),
        ParentHeroStat(
          value: ready ? formatVndShort(context, paidYear) : null,
          label: l10n.parentPayHeroPaidYear,
        ),
        ParentHeroStat(
          key: const Key('parent_payment_hero_pending_count'),
          value: ready ? '${summary.pendingCount}' : null,
          label: l10n.parentPayHeroPendingCount,
          tone: ready && hasPending ? ParentTone.warning : ParentTone.neutral,
          onTap: ready ? showPending : null,
        ),
      ],
    );
  }

  List<Widget> _sheet(BuildContext context, ParentTuitionState state) {
    final l10n = AppLocalizations.of(context)!;
    final loading =
        state.status == ParentTuitionStatus.initial ||
        state.status == ParentTuitionStatus.loading;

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
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
          child: _errorContent(context),
        ),
      ];
    }
    if (state.children.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.xl,
          ),
          child: ParentNoChildView(
            onLinkChild: () => _openManageChildren(context),
          ),
        ),
      ];
    }
    if (_allDenied(state)) {
      return [
        AppStateView(
          icon: Icons.lock_outline_rounded,
          title: l10n.parentPayDeniedTitle,
          message: l10n.parentPayDeniedText,
        ),
      ];
    }

    final now = widget.clock();
    final deniedNames = state.children
        .where((c) => state.deniedChildIds.contains(c.id))
        .map((c) => c.name)
        .toList();
    // Đơn chờ trả lên đầu, đơn khác tối đa [_recentLimit]
    final filtered = state.orders.where(_recentFilter.matches);
    final payable = filtered.where((o) => o.isPayable(now));
    final others = filtered.where((o) => !o.isPayable(now)).take(_recentLimit);
    final rows = [...payable, ...others];
    return [
      if (state.isDemo) _mutedLine(context, l10n.parentPayDemoLabel),
      for (final name in deniedNames)
        _mutedLine(context, l10n.parentPayDeniedChild(name)),
      if (state.orders.isEmpty)
        AppStateView(
          icon: Icons.receipt_long_rounded,
          title: l10n.parentPayEmptyTitle,
          message: l10n.parentPayEmptyText,
        )
      else ...[
        _recentSegmented(l10n),
        PaymentSectionHeader(
          title: l10n.parentPaySectionRecent,
          actionLabel: l10n.parentPayHistory,
          onAction: () => _openHistory(context, state),
        ),
        if (rows.isEmpty)
          _mutedLine(context, l10n.parentP4EmptyFiltered)
        else
          ParentStatusRows(
            children: [
              for (final o in rows)
                ParentOrderRow(
                  order: o,
                  now: now,
                  onTap: () => _openOrder(context, o),
                  onPay: o.isPayable(now) ? () => _openPay(context, o) : null,
                ),
            ],
          ),
      ],
    ];
  }

  // Segmented 3 lựa chọn đầu tấm
  Widget _recentSegmented(AppLocalizations l10n) => Padding(
    padding: const EdgeInsets.fromLTRB(
      kParentSectionHPadding,
      10,
      kParentSectionHPadding,
      0,
    ),
    child: _RecentSegmented(
      selected: _recentFilter,
      labelOf: (f) => f.label(l10n),
      onSelected: (f) => setState(() => _recentFilter = f),
    ),
  );

  Widget _mutedLine(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: kParentSectionHPadding,
      vertical: AppSpacing.sm,
    ),
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
  );

  Widget _errorContent(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppStateView(
      icon: Icons.cloud_off_rounded,
      isError: true,
      title: l10n.parentPaymentLoadFailed,
      actionLabel: l10n.tryAgainButton,
      onAction: _cubit.refreshed,
    );
  }
}

/// Bộ lọc "Đơn gần đây" (lọc tại chỗ trên đơn đã tải)
enum _RecentFilter {
  all,
  pending,
  done;

  String label(AppLocalizations l10n) => switch (this) {
    _RecentFilter.all => l10n.parentP4FilterAll,
    _RecentFilter.pending => l10n.parentPaySegmentPending,
    _RecentFilter.done => l10n.parentPaySegmentDone,
  };

  bool matches(ParentChildOrder o) => switch (this) {
    _RecentFilter.all => true,
    _RecentFilter.pending =>
      !o.isPaid &&
          (o.paymentState == ParentPaymentState.pending ||
              o.paymentState == ParentPaymentState.unknown),
    _RecentFilter.done => o.isPaid,
  };
}

/// Segmented: viền 1 outlineVariant, radius 12, ô padding 8, chữ 800 12.5;
/// ô chọn nền primaryContainer.
class _RecentSegmented extends StatelessWidget {
  const _RecentSegmented({
    required this.selected,
    required this.labelOf,
    required this.onSelected,
  });

  final _RecentFilter selected;
  final String Function(_RecentFilter) labelOf;
  final ValueChanged<_RecentFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final border = BorderSide(color: cs.outlineVariant);
    const radius = BorderRadius.all(Radius.circular(12));
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.fromBorderSide(border),
        borderRadius: radius,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, f) in _RecentFilter.values.indexed) ...[
                if (i > 0)
                  VerticalDivider(
                    width: 1,
                    thickness: 1,
                    color: cs.outlineVariant,
                  ),
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: f == selected,
                    child: Material(
                      color: f == selected
                          ? cs.primaryContainer
                          : Colors.transparent,
                      child: InkWell(
                        key: Key('parent_payment_filter_${f.name}'),
                        onTap: () => onSelected(f),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 8,
                            horizontal: AppSpacing.xs,
                          ),
                          child: Center(
                            child: Text(
                              labelOf(f),
                              textAlign: TextAlign.center,
                              style: tt.labelLarge?.copyWith(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: f == selected
                                    ? cs.onPrimaryContainer
                                    : cs.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
