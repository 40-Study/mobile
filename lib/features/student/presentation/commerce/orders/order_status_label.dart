import 'package:study/features/student/data/payments/student_payment_models.dart';
import 'package:study/l10n/app_localizations.dart';

import '../payment/widgets/payment_widgets.dart';

/// Trạng thái đơn 1–2 từ + tông màu (cam chờ, xanh xong, xám huỷ)
(String, StatusTone) studentOrderStatusLabel(
  AppLocalizations l10n,
  StudentOrderStatus status,
) => switch (status) {
  StudentOrderStatus.pending || StudentOrderStatus.processing => (
    l10n.studentOrdersAwaiting,
    StatusTone.warning,
  ),
  StudentOrderStatus.completed => (
    l10n.studentOrdersCompleted,
    StatusTone.success,
  ),
  StudentOrderStatus.refunded => (l10n.studentOrdersRefunded, StatusTone.info),
  StudentOrderStatus.cancelled => (
    l10n.studentOrdersCancelled,
    StatusTone.neutral,
  ),
  StudentOrderStatus.expired => (
    l10n.studentOrderStatusExpired,
    StatusTone.neutral,
  ),
  StudentOrderStatus.failed => (
    l10n.studentOrderStatusFailed,
    StatusTone.error,
  ),
  StudentOrderStatus.unknown => ('—', StatusTone.neutral),
};
