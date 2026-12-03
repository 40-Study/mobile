import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/presentation/widgets/parent_theme.dart';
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

/// Số tiền rút gọn cho vùng đầu: "850k", "1,2tr", "2 tỷ" (vi) / "1.2M" (en).
String formatVndShort(BuildContext context, num amount) {
  final l10n = AppLocalizations.of(context)!;
  final locale = Localizations.localeOf(context).toLanguageTag();
  final abs = amount.abs();
  final sign = amount < 0 ? '-' : '';
  String fmt(num v) => NumberFormat('#,##0.#', locale).format(v);
  if (abs >= 1e9) return '$sign${l10n.parentPayAmountBillions(fmt(abs / 1e9))}';
  if (abs >= 1e6) return '$sign${l10n.parentPayAmountMillions(fmt(abs / 1e6))}';
  if (abs >= 1e3) {
    return '$sign${l10n.parentPayAmountThousands(fmt((abs / 1e3).round()))}';
  }
  return '$sign${fmt(abs.round())}';
}

// Tháng ngắn: vi giữ "Th11" (MMM vi ra "Tháng 11", quá dài), còn lại MMM
String formatMonthShort(BuildContext context, DateTime date) {
  final locale = Localizations.localeOf(context);
  if (locale.languageCode == 'vi') {
    return AppLocalizations.of(context)!.parentPayMonthShort(date.month);
  }
  return DateFormat.MMM(locale.toLanguageTag()).format(date);
}

/// "28/09/2026 14:05" giống web (ngày trước giờ sau)
String formatOrderDateTime(DateTime value) =>
    DateFormat('dd/MM/yyyy HH:mm').format(value);

String orderStatusLabel(AppLocalizations l10n, ParentOrderStatus status) =>
    switch (status) {
      ParentOrderStatus.pending => l10n.parentP4StatusPending,
      ParentOrderStatus.processing => l10n.parentP4StatusProcessing,
      ParentOrderStatus.completed => l10n.parentP4StatusCompleted,
      ParentOrderStatus.failed => l10n.parentP4StateFailed,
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

enum OrderTone { success, warning, info, neutral, error }

/// Màu chữ/chấm theo tone — chỉ tô chữ, không tô nền
Color orderToneColor(BuildContext context, OrderTone tone) {
  final cs = Theme.of(context).colorScheme;
  final tokens = context.tokens;
  return switch (tone) {
    OrderTone.success => tokens.success,
    OrderTone.warning => tokens.warningText,
    OrderTone.info => cs.primary,
    OrderTone.neutral => cs.onSurfaceVariant,
    OrderTone.error => cs.error,
  };
}

/// Mức màu dòng v7 theo tone đơn
ParentTone orderParentTone(OrderTone tone) => switch (tone) {
  OrderTone.success => ParentTone.success,
  OrderTone.warning => ParentTone.warning,
  OrderTone.info => ParentTone.info,
  OrderTone.neutral => ParentTone.neutral,
  OrderTone.error => ParentTone.danger,
};

/// "Giữ chỗ hôm nay" / "Giữ chỗ đến 23:59" / "Giữ chỗ đến 05/12 23:59"
String holdLabel(
  AppLocalizations l10n,
  DateTime expiresAt,
  DateTime now, {
  bool compact = false,
}) {
  final sameDay =
      expiresAt.year == now.year &&
      expiresAt.month == now.month &&
      expiresAt.day == now.day;
  if (sameDay && compact) return l10n.parentPayHoldToday;
  return l10n.parentPayHoldUntil(
    DateFormat(sameDay ? 'HH:mm' : 'dd/MM HH:mm').format(expiresAt),
  );
}

/// Nhãn + tone trạng thái hiển thị cho phụ huynh
({String label, OrderTone tone}) orderDisplayStatus(
  AppLocalizations l10n,
  ParentChildOrder order,
  DateTime now, {
  bool compact = false,
}) {
  if (order.status == ParentOrderStatus.refunded) {
    return (label: l10n.parentP4StatusRefunded, tone: OrderTone.neutral);
  }
  if (order.isPaid) {
    return (
      label: compact ? l10n.parentP4StatusCompleted : l10n.parentP4StateSuccess,
      tone: OrderTone.success,
    );
  }
  if (order.status == ParentOrderStatus.cancelled) {
    return (label: l10n.parentP4StatusCancelled, tone: OrderTone.neutral);
  }
  if (order.status == ParentOrderStatus.expired || order.isOverdue(now)) {
    return (label: l10n.parentP4StatusExpired, tone: OrderTone.neutral);
  }
  if (order.isReconciling ||
      (order.status == ParentOrderStatus.processing && order.isPayable(now))) {
    // Warning: còn chờ xử lý, phân biệt rõ với xanh "Hoàn tất"
    return (label: l10n.parentPayReconciling, tone: OrderTone.warning);
  }
  if (order.isPayable(now)) {
    final expiresAt = order.expiresAt;
    return (
      label: expiresAt == null
          ? l10n.parentP4StatusPending
          : holdLabel(l10n, expiresAt, now, compact: compact),
      tone: OrderTone.warning,
    );
  }
  if (order.paymentState == ParentPaymentState.failed) {
    return (label: l10n.parentP4StateFailed, tone: OrderTone.error);
  }
  return (label: orderStatusLabel(l10n, order.status), tone: OrderTone.neutral);
}

/// Chấm màu + chữ trạng thái (không badge nền)
class OrderStatusText extends StatelessWidget {
  const OrderStatusText({
    super.key,
    required this.label,
    required this.tone,
    this.style,
  });

  final String label;
  final OrderTone tone;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final color = orderToneColor(context, tone);
    // Chấm cam dùng tokens.warning, chữ dùng warningText
    final dot = tone == OrderTone.warning ? context.tokens.warning : color;
    final base = style ?? Theme.of(context).textTheme.labelMedium;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
        ),
        const SizedBox(width: AppSpacing.xs + 2),
        Flexible(
          child: Text(
            label,
            style: base?.copyWith(color: color, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
