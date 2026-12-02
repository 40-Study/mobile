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
import 'widgets/receipt_button.dart';

/// Tab Học phí phụ huynh: đơn con tạo, trả hộ bằng VietQR trong app.
///
/// Thanh trên + chọn con do `ParentShell` vẽ; màn này theo con đang xem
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

  // "Thanh toán hộ" mở thẳng màn QR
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
          // Thanh trên do shell vẽ nên không chừa inset trên
          body: SafeArea(top: false, child: _body(context, state)),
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

  Widget _body(BuildContext context, ParentTuitionState state) {
    final l10n = AppLocalizations.of(context)!;
    final loading =
        state.status == ParentTuitionStatus.initial ||
        state.status == ParentTuitionStatus.loading;

    // Lần đầu chưa có con → spinner toàn màn
    if (loading && state.children.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.status == ParentTuitionStatus.failure && state.children.isEmpty) {
      return _errorContent(context);
    }
    if (state.children.isEmpty) {
      return RefreshIndicator(
        onRefresh: _cubit.refreshed,
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.xl,
          ),
          children: [
            ParentNoChildView(onLinkChild: () => _openManageChildren(context)),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _cubit.refreshed,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: _content(context, state, l10n, loading),
      ),
    );
  }

  List<Widget> _content(
    BuildContext context,
    ParentTuitionState state,
    AppLocalizations l10n,
    bool loading,
  ) {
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

    final now = widget.clock();
    final payable = state.orders.where((o) => o.isPayable(now)).toList();
    final others = state.orders.where((o) => !o.isPayable(now)).toList();
    final deniedNames = state.children
        .where((c) => state.deniedChildIds.contains(c.id))
        .map((c) => c.name)
        .toList();
    final scopeCount = state.selectedChildId == null
        ? state.children.length
        : 1;
    // Mọi con trong phạm vi đều chặn quyền
    if (deniedNames.length >= scopeCount) {
      return [
        AppStateView(
          icon: Icons.lock_outline_rounded,
          title: l10n.parentPayDeniedTitle,
          message: l10n.parentPayDeniedText,
        ),
      ];
    }

    final recent = others
        .where((o) => _recentFilter.matches(o))
        .take(_recentLimit)
        .toList();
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
        if (payable.isNotEmpty) ...[
          PaymentSectionHeader(title: l10n.parentPaySectionPending),
          for (final (i, o) in payable.indexed) ...[
            if (i > 0) const PaymentRowDivider(),
            ParentOrderRow(
              order: o,
              now: now,
              onTap: () => _openOrder(context, o),
              onPay: () => _openPay(context, o),
            ),
          ],
        ],
        PaymentSectionHeader(
          title: l10n.parentPaySectionRecent,
          actionLabel: l10n.parentPayHistory,
          onAction: () => _openHistory(context, state),
        ),
        _recentSegmented(l10n),
        if (recent.isEmpty)
          _mutedLine(context, l10n.parentP4EmptyFiltered)
        else
          for (final (i, o) in recent.indexed) ...[
            if (i > 0) const PaymentRowDivider(),
            ParentOrderRow(
              order: o,
              now: now,
              onTap: () => _openOrder(context, o),
            ),
          ],
      ],
    ];
  }

  // Segmented 3 lựa chọn thay chip lọc (chip tràn mép ở màn hẹp)
  Widget _recentSegmented(AppLocalizations l10n) => Padding(
    padding: const EdgeInsets.fromLTRB(
      kParentSectionHPadding,
      6,
      kParentSectionHPadding,
      6,
    ),
    child: _RecentSegmented(
      selected: _recentFilter,
      labelOf: (f) => f.label(l10n),
      onSelected: (f) => setState(() => _recentFilter = f),
    ),
  );

  Widget _mutedLine(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.lg,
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
