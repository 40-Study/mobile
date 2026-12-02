import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/presentation/widgets/parent_section.dart';
import 'package:study/features/parent/presentation/widgets/parent_status_row.dart';
import 'package:study/l10n/app_localizations.dart';

import 'payment_formatters.dart';

/// Dòng đơn v7: vạch màu theo trạng thái (chờ cam, đã trả xanh, huỷ/hết hạn
/// xám), tên khoá, "số tiền · Con đặt · dd/MM", nhãn trạng thái bên phải.
class ParentOrderRow extends StatelessWidget {
  const ParentOrderRow({
    super.key,
    required this.order,
    required this.now,
    required this.onTap,
    this.leading,
    this.subtitle,
  });

  final ParentChildOrder order;
  final DateTime now;
  final VoidCallback onTap;
  final Widget? leading;

  /// null → "Con đặt · dd/MM"
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title =
        order.courseTitle ?? l10n.parentP4OrderNumber(order.orderNumber);
    final date = DateFormat('dd/MM').format(order.createdAt);
    // Phụ huynh chỉ trả hộ đơn con đặt => không lặp tên con
    final sub = subtitle ?? l10n.parentPayOrderedByChild(date);
    final status = orderDisplayStatus(l10n, order, now, compact: true);
    return ParentStatusRow(
      key: Key('parent_order_row_${order.id}'),
      title: title,
      subtitle: '${formatVnd(order.totalAmount)} · $sub',
      tone: orderParentTone(status.tone),
      trailingLabel: status.label,
      leading: leading,
      onTap: onTap,
    );
  }
}

/// Tiêu đề mục 17 (theo [ParentSectionHeader])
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

/// Ngăn 1dp outlineVariant giữa các dòng (như [ParentStatusRows])
class PaymentRowDivider extends StatelessWidget {
  const PaymentRowDivider({super.key});

  @override
  Widget build(BuildContext context) => Divider(
    height: 1,
    thickness: 1,
    color: Theme.of(context).colorScheme.outlineVariant,
  );
}
