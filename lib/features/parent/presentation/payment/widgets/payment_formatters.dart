import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Hàm định dạng tiền tệ Việt Nam Đồng (VND)
String formatVnd(num amount) {
  final isNegative = amount < 0;
  final absVal = amount.abs().round();
  final s = absVal.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(s[i]);
  }
  return '${isNegative ? '-' : ''}${buffer.toString()} đ';
}

/// "28/09/2026 14:05" giống web (ngày trước giờ sau)
String formatOrderDateTime(DateTime value) =>
    DateFormat('dd/MM/yyyy HH:mm').format(value);

String orderStatusLabel(AppLocalizations l10n, ParentOrderStatus status) =>
    switch (status) {
      ParentOrderStatus.pending => l10n.parentP4StatusPending,
      ParentOrderStatus.processing => l10n.parentP4StatusProcessing,
      ParentOrderStatus.completed => l10n.parentP4StatusCompleted,
      ParentOrderStatus.cancelled => l10n.parentP4StatusCancelled,
      ParentOrderStatus.refunded => l10n.parentP4StatusRefunded,
      ParentOrderStatus.expired => l10n.parentP4StatusExpired,
      ParentOrderStatus.unknown => l10n.parentP4StatusUnknown,
    };

String paymentStateLabel(AppLocalizations l10n, ParentPaymentState state) =>
    switch (state) {
      ParentPaymentState.pending => l10n.parentP4StatePending,
      ParentPaymentState.success => l10n.parentP4StateSuccess,
      ParentPaymentState.failed => l10n.parentP4StateFailed,
      ParentPaymentState.unknown => l10n.parentP4StateUnknown,
    };

String paymentStateHint(AppLocalizations l10n, ParentPaymentState state) =>
    switch (state) {
      ParentPaymentState.pending => l10n.parentP4HintPending,
      ParentPaymentState.success => l10n.parentP4HintSuccess,
      ParentPaymentState.failed => l10n.parentP4HintFailed,
      ParentPaymentState.unknown => l10n.parentP4HintUnknown,
    };

enum TuitionTone { success, warning, error, info }

/// Màu semantic theo theme: chữ đậm/nhạt theo sáng-tối để đủ tương phản
({Color foreground, Color background, Color border}) tuitionTone(
  BuildContext context,
  TuitionTone tone,
) {
  final cs = Theme.of(context).colorScheme;
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final base = switch (tone) {
    TuitionTone.success => TogetherSemanticColors.success,
    TuitionTone.warning => TogetherSemanticColors.warning,
    TuitionTone.error => cs.error,
    TuitionTone.info => TogetherSemanticColors.info,
  };
  final foreground = tone == TuitionTone.error
      ? (isDark ? Color.lerp(cs.error, Colors.white, 0.35)! : cs.error)
      : Color.lerp(base, isDark ? Colors.white : Colors.black, 0.5)!;
  return (
    foreground: foreground,
    background: Color.alphaBlend(
      base.withValues(alpha: isDark ? 0.22 : 0.12),
      cs.surface,
    ),
    border: base.withValues(alpha: isDark ? 0.5 : 0.4),
  );
}

TuitionTone paymentStateTone(ParentPaymentState state) => switch (state) {
  ParentPaymentState.pending => TuitionTone.warning,
  ParentPaymentState.success => TuitionTone.success,
  ParentPaymentState.failed => TuitionTone.error,
  ParentPaymentState.unknown => TuitionTone.info,
};

/// Badge trạng thái thanh toán
class PaymentStateBadge extends StatelessWidget {
  const PaymentStateBadge({super.key, required this.state});

  final ParentPaymentState state;

  @override
  Widget build(BuildContext context) {
    final tone = tuitionTone(context, paymentStateTone(state));
    final tt = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: tone.background,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        paymentStateLabel(AppLocalizations.of(context)!, state),
        style: tt.labelSmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: tone.foreground,
        ),
      ),
    );
  }
}
