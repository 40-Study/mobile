import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

import 'payment_formatters.dart';

/// Dòng phẳng 1 đơn: tên khoá, "{con} tạo · ngày", trạng thái chấm màu,
/// số tiền bên phải; [onPay] hiện chữ "Thanh toán hộ" dưới số tiền.
class ParentOrderRow extends StatelessWidget {
  const ParentOrderRow({
    super.key,
    required this.order,
    required this.now,
    required this.onTap,
    this.onPay,
    this.leading,
    this.subtitle,
  });

  final ParentChildOrder order;
  final DateTime now;
  final VoidCallback onTap;
  final VoidCallback? onPay;
  final Widget? leading;

  /// null → "{con} tạo · dd/MM"
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final title =
        order.courseTitle ?? l10n.parentP4OrderNumber(order.orderNumber);
    final date = DateFormat('dd/MM').format(order.createdAt);
    final name = order.childName?.trim();
    final sub =
        subtitle ??
        (name != null && name.isNotEmpty
            ? l10n.parentPayCreatedBy(name, date)
            : date);
    final status = orderDisplayStatus(l10n, order, now, compact: true);
    final muted =
        status.tone == OrderTone.neutral && !order.isPaid && onPay == null;

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: AppSpacing.md),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: tt.titleSmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      sub,
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                    if (onPay != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      OrderStatusText(
                        label: status.label,
                        tone: status.tone,
                        style: tt.labelSmall,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              // Flexible loose làm giá lệch trái => cap width, sát phải
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width * 0.4,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formatVnd(order.totalAmount),
                      textAlign: TextAlign.right,
                      style: tt.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: muted ? cs.onSurfaceVariant : cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    if (onPay != null)
                      TextButton(
                        key: Key('parent_order_pay_${order.id}'),
                        onPressed: onPay,
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 40),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                        child: Text(l10n.parentPayOnBehalf),
                      )
                    else
                      OrderStatusText(
                        label: status.label,
                        tone: status.tone,
                        style: tt.labelSmall,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tiêu đề section phẳng, tuỳ chọn link bên phải
class PaymentSectionHeader extends StatelessWidget {
  const PaymentSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.xs,
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ),
    );
  }
}

/// Divider mảnh giữa các dòng, thụt theo padding dòng
class PaymentRowDivider extends StatelessWidget {
  const PaymentRowDivider({super.key});

  @override
  Widget build(BuildContext context) => const Divider(
    height: 1,
    thickness: 0.5,
    indent: AppSpacing.lg,
    endIndent: AppSpacing.lg,
  );
}
