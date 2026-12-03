import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/bloc/commerce/voucher_hub_cubit.dart';
import 'package:study/features/student/data/commerce/commerce_models.dart';
import 'package:study/features/student/data/commerce/commerce_repository.dart';
import 'package:study/features/student/presentation/commerce/cart/cart_screen.dart';
import 'package:study/features/student/presentation/commerce/cart/commerce_ui.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Mở kho voucher. [pick] = true: "Dùng ngay" trả mã về màn xác nhận đơn.
Future<String?> openVoucherHub(BuildContext context, {bool pick = false}) =>
    Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => BlocProvider(
          create: (_) =>
              VoucherHubCubit(diContainer<CommerceRepository>())..load(),
          child: VoucherHubScreen(pick: pick, initialTab: pick ? 1 : 0),
        ),
      ),
    );

class VoucherHubScreen extends StatelessWidget {
  const VoucherHubScreen({super.key, this.pick = false, this.initialTab = 0});

  final bool pick;

  /// 0 = Công khai, 1 = Đã lưu
  final int initialTab;

  void _use(BuildContext context, String code) {
    if (pick) {
      Navigator.pop(context, code);
      return;
    }
    // Chưa có đơn: đi qua giỏ, mã được điền sẵn ở bước xác nhận
    openStudentCart(context, voucherCode: code);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<VoucherHubCubit, VoucherHubState>(
      listenWhen: (p, c) => p.revision != c.revision,
      listener: (context, state) {
        final failure = state.actionFailure;
        final message = failure != null
            ? failure.code == 'VOUCHER_HOLDERS_ONLY_NOT_REMOVABLE'
                  ? l10n.studentVoucherHubNotRemovable
                  : commerceFailureText(
                      l10n,
                      failure,
                      fallback: l10n.studentVoucherHubActionFailed,
                    )
            : state.notice == VoucherHubNotice.saved
            ? l10n.studentVoucherHubSavedDone
            : l10n.studentVoucherHubUnsavedDone;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      },
      builder: (context, state) {
        final loaded = state.status == VoucherHubStatus.success;
        final cubit = context.read<VoucherHubCubit>();
        return DefaultTabController(
          length: 2,
          initialIndex: initialTab,
          child: Scaffold(
            appBar: AppBar(
              title: Text(l10n.studentVoucherHubTitle),
              bottom: TabBar(
                tabs: [
                  Tab(text: l10n.studentVoucherHubPublic),
                  Tab(
                    // Đếm theo total_count, không theo số dòng đã tải
                    text: loaded && state.savedTotal > 0
                        ? l10n.studentVoucherHubSavedCount(state.savedTotal)
                        : l10n.studentVoucherHubSaved,
                  ),
                ],
              ),
            ),
            body: switch (state.status) {
              VoucherHubStatus.loading => const Center(
                child: CircularProgressIndicator(),
              ),
              VoucherHubStatus.failure => AppStateView(
                icon: Icons.cloud_off_rounded,
                title: l10n.studentVoucherHubLoadError,
                message: commerceFailureText(l10n, state.failure!),
                isError: true,
                actionLabel: l10n.tryAgainButton,
                onAction: cubit.load,
              ),
              VoucherHubStatus.success => TabBarView(
                children: [
                  _VoucherList(
                    listKey: const ValueKey('voucher_public'),
                    onRefresh: cubit.load,
                    hasMore: state.hasMore(VoucherHubTab.public),
                    loadingMore: state.loadingMore.contains(
                      VoucherHubTab.public,
                    ),
                    onLoadMore: () => cubit.loadMore(VoucherHubTab.public),
                    empty: AppStateView(
                      icon: Icons.local_offer_outlined,
                      title: l10n.studentVoucherHubPublicEmpty,
                    ),
                    children: [
                      for (final v in state.publicVouchers)
                        _VoucherRow(
                          voucher: v,
                          trailing: _PublicAction(
                            saved: state.savedIds.contains(v.id),
                            busy: state.busy.contains(v.id),
                            onSave: () => cubit.save(v.id),
                            onUnsave: () => cubit.unsave(v.id),
                          ),
                        ),
                    ],
                  ),
                  _VoucherList(
                    listKey: const ValueKey('voucher_saved'),
                    onRefresh: cubit.load,
                    hasMore: state.hasMore(VoucherHubTab.saved),
                    loadingMore: state.loadingMore.contains(
                      VoucherHubTab.saved,
                    ),
                    onLoadMore: () => cubit.loadMore(VoucherHubTab.saved),
                    empty: AppStateView(
                      icon: Icons.confirmation_number_outlined,
                      title: l10n.studentVoucherHubSavedEmpty,
                      message: l10n.studentVoucherHubSavedEmptyBody,
                    ),
                    children: [
                      for (final s in state.saved) _savedRow(context, s),
                    ],
                  ),
                ],
              ),
            },
          ),
        );
      },
    );
  }

  Widget _savedRow(BuildContext context, SavedVoucher saved) {
    final l10n = AppLocalizations.of(context)!;
    final v = saved.voucher;
    if (v == null) {
      return AppListRow(
        title: l10n.studentVoucherHubRemoved,
        subtitle: saved.ineligibleReason,
      );
    }
    final expired = v.blockAt(DateTime.now()) == VoucherBlock.expired;
    return _VoucherRow(
      voucher: v,
      dimmed: expired,
      warning: saved.eligible ? null : saved.ineligibleReason,
      trailing: expired
          ? Text(
              l10n.studentCheckoutVoucherExpired,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            )
          : AppButton(
              expand: false,
              label: l10n.studentVoucherHubUse,
              variant: saved.eligible
                  ? AppButtonVariant.primary
                  : AppButtonVariant.secondary,
              onPressed: () => _use(context, v.code),
            ),
    );
  }
}

class _VoucherList extends StatelessWidget {
  const _VoucherList({
    required this.children,
    required this.empty,
    required this.onRefresh,
    required this.hasMore,
    required this.loadingMore,
    required this.onLoadMore,
    required this.listKey,
  });

  final List<Widget> children;
  final Widget empty;
  final Future<void> Function() onRefresh;
  final bool hasMore;
  final bool loadingMore;
  final VoidCallback onLoadMore;
  final Key listKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final footer = hasMore
        ? Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Center(
              child: loadingMore
                  ? const CircularProgressIndicator()
                  : OutlinedButton(
                      key: Key('${(listKey as ValueKey).value}_more'),
                      onPressed: onLoadMore,
                      child: Text(l10n.studentCoinsMore),
                    ),
            ),
          )
        : null;
    return RefreshIndicator(
      onRefresh: onRefresh,
      // Cuộn gần cuối thì tự tải trang kế
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (hasMore &&
              !loadingMore &&
              n.metrics.extentAfter < 200 &&
              n is ScrollUpdateNotification) {
            onLoadMore();
          }
          return false;
        },
        child: children.isEmpty
            ? ListView(
                key: listKey,
                physics: const AlwaysScrollableScrollPhysics(),
                children: [empty],
              )
            : ListView.separated(
                key: listKey,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                itemCount: children.length + (footer == null ? 0 : 1),
                separatorBuilder: (_, _) => const Divider(
                  height: 1,
                  indent: AppSpacing.lg,
                  endIndent: AppSpacing.lg,
                ),
                itemBuilder: (_, i) =>
                    i < children.length ? children[i] : footer!,
              ),
      ),
    );
  }
}

class _PublicAction extends StatelessWidget {
  const _PublicAction({
    required this.saved,
    required this.busy,
    required this.onSave,
    required this.onUnsave,
  });

  final bool saved;
  final bool busy;
  final VoidCallback onSave;
  final VoidCallback onUnsave;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = context.tokens;
    if (!saved) {
      return AppButton(
        expand: false,
        variant: AppButtonVariant.secondary,
        loading: busy,
        label: l10n.studentVoucherHubSave,
        onPressed: busy ? null : onSave,
      );
    }
    return Tooltip(
      message: l10n.studentVoucherHubUnsaveTooltip,
      child: TextButton.icon(
        onPressed: busy ? null : onUnsave,
        style: TextButton.styleFrom(foregroundColor: tokens.success),
        icon: const Icon(Icons.check_rounded, size: 18),
        label: Text(l10n.studentVoucherHubSavedChip),
      ),
    );
  }
}

class _VoucherRow extends StatelessWidget {
  const _VoucherRow({
    required this.voucher,
    required this.trailing,
    this.dimmed = false,
    this.warning,
  });

  final Voucher voucher;
  final Widget trailing;
  final bool dimmed;

  /// Lý do server báo chưa dùng được (màu cam)
  final String? warning;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final tokens = context.tokens;
    final (value, unit) = voucherValue(l10n, voucher);
    final min = voucher.minPurchaseMoney;
    final condition = voucher.firstOrderOnly
        ? l10n.studentVoucherHubFirstOrder
        : min != null && min > 0
        ? l10n.studentVoucherHubMinOrder(formatMoney(min))
        : l10n.studentVoucherHubAnyOrder;
    final end = voucher.endDate;
    final left = voucher.remaining;
    final expiry = end != null
        ? l10n.studentVoucherHubEnds(
            DateFormat('dd/MM', l10n.localeName).format(end.toLocal()),
          )
        : left != null
        ? l10n.studentVoucherHubLeft(left)
        : l10n.studentVoucherNoExpiry;
    final sub = tt.bodySmall?.copyWith(color: cs.onSurfaceVariant);
    final accent = warning != null ? tokens.streak : cs.primary;
    return Opacity(
      opacity: dimmed ? 0.5 : 1,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            SizedBox(
              width: 64,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      value,
                      style: tt.titleLarge?.copyWith(
                        color: dimmed ? cs.onSurfaceVariant : accent,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  Text(unit, style: tt.labelSmall?.copyWith(color: accent)),
                ],
              ),
            ),
            AppSpacing.hGap12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SelectableText(
                    voucher.code,
                    style: tt.titleSmall?.copyWith(letterSpacing: 0.5),
                  ),
                  Text(
                    warning ?? condition,
                    style: warning != null
                        ? sub?.copyWith(color: tokens.streak)
                        : sub,
                  ),
                  Text(expiry, style: sub),
                ],
              ),
            ),
            AppSpacing.hGap8,
            trailing,
          ],
        ),
      ),
    );
  }
}

/// ("30%", "tối đa 300K") / ("50K", "giảm") / ("200", "điểm")
(String, String) voucherValue(AppLocalizations l10n, Voucher v) {
  if (!v.isMoney && !v.isPercent) {
    return ('${v.amountPoints}', l10n.studentVoucherHubPointsUnit);
  }
  if (v.isPercent) {
    final p = v.percent ?? 0;
    final cap = v.maxDiscountMoney;
    return (
      '${p % 1 == 0 ? p.toInt() : p}%',
      cap != null && cap > 0
          ? l10n.studentVoucherHubMax(shortMoney(cap))
          : l10n.studentVoucherHubOff,
    );
  }
  return (shortMoney(v.amountMoney ?? 0), l10n.studentVoucherHubOff);
}

/// 50000 → "50K", 1500000 → "1.5M"
String shortMoney(num v) {
  String trim(num x) =>
      x % 1 == 0 ? x.toInt().toString() : x.toStringAsFixed(1);
  if (v >= 1000000) return '${trim(v / 1000000)}M';
  if (v >= 1000) return '${trim(v / 1000)}K';
  return trim(v);
}
