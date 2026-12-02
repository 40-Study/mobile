import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/student/bloc/wallet/wallet_cubit.dart';
import 'package:study/features/student/data/wallet/wallet_models.dart';
import 'package:study/features/student/presentation/achievement/widgets/tone_chip.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

import 'wallet_feedback.dart';

class MyVouchersScreen extends StatefulWidget {
  const MyVouchersScreen({super.key});
  @override
  State<MyVouchersScreen> createState() => _MyVouchersScreenState();
}

class _MyVouchersScreenState extends State<MyVouchersScreen> {
  bool _copying = false;
  Future<void> _copy(String code) async {
    if (_copying) return;
    _copying = true;
    final l10n = AppLocalizations.of(context)!;
    var message = l10n.studentVoucherCopied;
    try {
      await Clipboard.setData(ClipboardData(text: code));
    } catch (_) {
      message = l10n.studentVoucherCopyFailed;
    } finally {
      _copying = false;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.studentVoucherTitle)),
      body: BlocBuilder<WalletCubit, WalletState>(
        builder: (context, state) => RefreshIndicator(
          onRefresh: context.read<WalletCubit>().load,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.xl,
            ),
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              // Chỉ dùng mã trên web, mobile không có luồng thanh toán
              Container(
                padding: AppSpacing.paddingMd,
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  borderRadius: AppRadius.borderMd,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.language_rounded,
                      size: AppIconSize.md,
                      color: cs.onPrimaryContainer,
                    ),
                    AppSpacing.hGap8,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.studentVoucherWeb,
                            style: tt.bodyMedium?.copyWith(
                              color: cs.onPrimaryContainer,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            l10n.studentVoucherUsageNote,
                            style: tt.bodySmall?.copyWith(
                              color: cs.onPrimaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (state.loading) const LinearProgressIndicator(),
              if (state.failure != null)
                AppListRow(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  leading: AppIconBadge(
                    Icons.error_outline_rounded,
                    color: cs.onErrorContainer,
                    background: cs.errorContainer,
                  ),
                  title: walletFailureText(l10n, state.failure!),
                  trailing: TextButton(
                    onPressed: state.loading
                        ? null
                        : context.read<WalletCubit>().load,
                    child: Text(l10n.tryAgainButton),
                  ),
                ),
              if (!state.loading && state.vouchers.isEmpty)
                AppStateView(
                  icon: Icons.local_offer_outlined,
                  title: l10n.studentVoucherEmpty,
                ),
              for (final voucher in state.vouchers)
                _VoucherTicket(
                  discount: _discount(voucher, l10n),
                  code: voucher.code,
                  status: voucher.statusAt(DateTime.now()),
                  reason: voucher.ineligibleReason,
                  expiry: voucher.end == null
                      ? l10n.studentVoucherNoExpiry
                      : l10n.studentVoucherExpiry(
                          DateFormat.yMMMd(
                            l10n.localeName,
                          ).format(voucher.end!.toLocal()),
                        ),
                  onCopy: voucher.code.isNotEmpty
                      ? () => _copy(voucher.code)
                      : null,
                ),
              if (state.loadingMore)
                const Padding(
                  padding: AppSpacing.paddingMd,
                  child: Center(child: CircularProgressIndicator()),
                ),
              if (state.hasMore)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: OutlinedButton(
                    onPressed: state.loading || state.loadingMore
                        ? null
                        : context.read<WalletCubit>().loadMore,
                    child: Text(l10n.studentCoinsMore),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _discount(MyVoucher voucher, AppLocalizations l10n) {
    if (voucher.discount == null) return l10n.studentVoucherNoData;
    final value = NumberFormat.decimalPattern(
      l10n.localeName,
    ).format(voucher.discount);
    final amount = voucher.percent
        ? '$value%'
        : voucher.points
        ? l10n.studentVoucherPoints(value)
        : NumberFormat.currency(
            locale: l10n.localeName,
            name: 'VND',
          ).format(voucher.discount);
    return l10n.studentVoucherDiscount(amount);
  }
}

/// Vé voucher: cuống trái (mức giảm) + đường răng cưa + thông tin bên phải.
class _VoucherTicket extends StatelessWidget {
  const _VoucherTicket({
    required this.discount,
    required this.code,
    required this.status,
    required this.reason,
    required this.expiry,
    required this.onCopy,
  });

  final String discount;
  final String code;
  final MyVoucherStatus status;
  final String? reason;
  final String expiry;
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final t = context.tokens;
    final active = status == MyVoucherStatus.active;
    final stubBg = active ? t.successContainer : cs.surfaceContainerHighest;
    final stubFg = active ? t.onSuccessContainer : cs.onSurfaceVariant;
    final (statusText, tone) = switch (status) {
      MyVoucherStatus.active => (l10n.studentVoucherActive, AchTone.success),
      MyVoucherStatus.expired => (l10n.studentVoucherExpired, AchTone.neutral),
      MyVoucherStatus.inactive => (
        l10n.studentVoucherInactive,
        AchTone.warning,
      ),
      MyVoucherStatus.unavailable => (
        l10n.studentVoucherUnavailable,
        AchTone.error,
      ),
    };
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: AppRadius.borderLg,
        border: Border.all(color: cs.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 92,
              color: stubBg,
              padding: AppSpacing.paddingSm,
              alignment: Alignment.center,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.local_offer_rounded, color: stubFg),
                  AppSpacing.vGap4,
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 76),
                      child: Text(
                        discount,
                        textAlign: TextAlign.center,
                        style: tt.titleSmall?.copyWith(
                          color: stubFg,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            CustomPaint(
              size: const Size(1, double.infinity),
              painter: _DashPainter(cs.outlineVariant),
            ),
            Expanded(
              child: Padding(
                padding: AppSpacing.paddingMd,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (code.isNotEmpty)
                      SelectableText(
                        code,
                        style: tt.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1,
                        ),
                      ),
                    AppSpacing.vGap4,
                    ToneChip(label: statusText, tone: tone),
                    // Hiện đúng lý do server (vd mã không còn tồn tại)
                    if (reason != null) ...[
                      AppSpacing.vGap4,
                      Text(
                        reason!,
                        style: tt.bodySmall?.copyWith(color: cs.error),
                      ),
                    ],
                    AppSpacing.vGap4,
                    Text(
                      expiry,
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                    if (onCopy != null)
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: TextButton.icon(
                            onPressed: onCopy,
                            icon: const Icon(Icons.copy_rounded),
                            label: Text(l10n.studentVoucherCopy),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashPainter extends CustomPainter {
  _DashPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    for (var y = 4.0; y < size.height - 4; y += 8) {
      canvas.drawLine(Offset(0.5, y), Offset(0.5, y + 4), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}
