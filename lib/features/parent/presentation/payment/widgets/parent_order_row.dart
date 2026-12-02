import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/presentation/widgets/parent_section.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

import 'payment_formatters.dart';

/// Dòng phẳng 1 đơn: tên khoá, "Con đặt · ngày", trạng thái chấm màu,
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

  /// null → "Con đặt · dd/MM"
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final title =
        order.courseTitle ?? l10n.parentP4OrderNumber(order.orderNumber);
    final date = DateFormat('dd/MM').format(order.createdAt);
    // Phụ huynh chỉ trả hộ đơn con đặt => không lặp tên con
    final sub = subtitle ?? l10n.parentPayOrderedByChild(date);
    final status = orderDisplayStatus(l10n, order, now, compact: true);
    final muted =
        status.tone == OrderTone.neutral && !order.isPaid && onPay == null;

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: kParentSectionHPadding,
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

/// Tiêu đề section phẳng, tuỳ chọn link bên phải (theo [ParentSectionHeader])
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
  Widget build(BuildContext context) =>
      ParentSectionHeader(title, actionLabel: actionLabel, onAction: onAction);
}

/// Divider mảnh giữa các dòng, thụt theo padding dòng
class PaymentRowDivider extends StatelessWidget {
  const PaymentRowDivider({super.key});

  @override
  Widget build(BuildContext context) => const Divider(
    height: 1,
    thickness: 0.5,
    indent: kParentSectionHPadding,
    endIndent: kParentSectionHPadding,
  );
}
