import 'package:flutter/material.dart';
import 'package:study/features/student/data/payments/student_payment_models.dart';
import 'package:study/features/student/data/payments/student_payment_repository.dart';
import 'package:study/features/student/presentation/learning/widgets/instructor_course_navigation.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

import '../cart/cart_screen.dart';
import '../orders/student_order_detail_screen.dart';
import 'open_student_payment.dart';
import 'student_payment_qr_screen.dart';
import 'widgets/payment_widgets.dart';

enum StudentPaymentResultOutcome {
  success,
  processing,
  expired,
  cancelled,
  failed,
}

/// Kết quả thanh toán: cùng khung icon · tiêu đề · một câu.
class StudentPaymentResultScreen extends StatelessWidget {
  const StudentPaymentResultScreen({
    super.key,
    required this.outcome,
    this.orderId,
    this.method = StudentPaymentMethod.qrTransfer,
    this.order,
    this.coins,
    this.amount,
    this.latePaymentReceived = false,
    this.repository,
  });

  final StudentPaymentResultOutcome outcome;
  final String? orderId;
  final StudentPaymentMethod method;
  final StudentOrder? order;

  /// Có giá trị → kết quả mua xu
  final int? coins;
  final double? amount;
  final bool latePaymentReceived;
  final StudentPaymentRepository? repository;

  bool get _isCoins => coins != null;

  // Đơn huỷ: khoá vẫn có thể còn trong giỏ, mở giỏ để mua lại.
  void _openCart(BuildContext context) {
    final navigator = Navigator.of(context)..popUntil((route) => route.isFirst);
    openStudentCart(navigator.context);
  }

  void _home(BuildContext context) =>
      Navigator.of(context).popUntil((route) => route.isFirst);

  void _viewOrder(BuildContext context) {
    final id = orderId;
    if (id == null) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) =>
            StudentOrderDetailScreen(orderId: id, repository: repository),
      ),
    );
  }

  void _newCode(BuildContext context) {
    final id = orderId;
    if (id == null) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => StudentPaymentQrScreen(
          orderId: id,
          method: method,
          repository: repository,
        ),
      ),
    );
  }

  void _startLearning(BuildContext context) {
    final items = order?.items ?? const <StudentOrderItem>[];
    // 1 khoá → mở khoá đó; nhiều khoá → về Học tập
    if (items.length == 1) {
      openInstructorCourse(context, items.first.courseId);
    } else {
      _home(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final t = context.tokens;
    final code = order?.orderNumber;
    final money = amount ?? order?.totalAmount;
    final orderLine = [
      if (code != null && code.isNotEmpty) l10n.studentPayOrderLabel(code),
      if (money != null) studentVnd(money),
    ].join(' · ');

    final (
      IconData icon,
      Color tone,
      String title,
      String text,
    ) = switch (outcome) {
      StudentPaymentResultOutcome.success => (
        Icons.check_rounded,
        t.success,
        l10n.studentPayResultSuccessTitle,
        _isCoins
            ? l10n.studentPayResultCoinsText(studentCoins(context, coins!))
            : orderLine,
      ),
      StudentPaymentResultOutcome.processing => (
        Icons.schedule_rounded,
        cs.primary,
        l10n.studentPayResultProcessingTitle,
        l10n.studentPayResultProcessingText,
      ),
      StudentPaymentResultOutcome.expired => (
        Icons.timer_off_outlined,
        t.warningText,
        l10n.parentPayResultExpiredTitle,
        latePaymentReceived
            ? l10n.studentPayResultLateText
            : l10n.studentPayResultExpiredText,
      ),
      StudentPaymentResultOutcome.cancelled => (
        Icons.close_rounded,
        cs.onSurfaceVariant,
        l10n.studentPayResultCancelledTitle,
        l10n.studentPayResultCancelledText,
      ),
      StudentPaymentResultOutcome.failed => (
        Icons.error_outline_rounded,
        cs.error,
        l10n.studentPayResultFailedTitle,
        l10n.studentPayResultFailedText,
      ),
    };

    final hasOrder = orderId != null && !_isCoins;
    final List<Widget> actions;
    if (_isCoins || !hasOrder) {
      actions = [
        AppButton(
          key: const Key('student_payment_result_done'),
          label: l10n.done,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ];
    } else {
      final viewOrder = AppButton(
        key: const Key('student_payment_result_view_order'),
        label: l10n.studentPayResultViewOrder,
        variant: AppButtonVariant.secondary,
        onPressed: () => _viewOrder(context),
      );
      actions = switch (outcome) {
        StudentPaymentResultOutcome.success => [
          AppButton(
            key: const Key('student_payment_result_learn'),
            label: l10n.studentPayResultStartLearning,
            onPressed: () => _startLearning(context),
          ),
          viewOrder,
        ],
        StudentPaymentResultOutcome.expired => [
          AppButton(
            key: const Key('student_payment_result_new_code'),
            label: l10n.studentPayResultNewCode,
            onPressed: () => _newCode(context),
          ),
          viewOrder,
        ],
        StudentPaymentResultOutcome.cancelled => [
          AppButton(
            key: const Key('student_payment_result_cart'),
            label: l10n.studentCartView,
            onPressed: () => _openCart(context),
          ),
          viewOrder,
        ],
        _ => [
          AppButton(
            key: const Key('student_payment_result_view_order'),
            label: l10n.studentPayResultViewOrder,
            onPressed: () => _viewOrder(context),
          ),
          AppButton(
            label: l10n.studentPayResultHome,
            variant: AppButtonVariant.secondary,
            onPressed: () => _home(context),
          ),
        ],
      };
    }

    final unlocked = outcome == StudentPaymentResultOutcome.success
        ? order?.items ?? const <StudentOrderItem>[]
        : const <StudentOrderItem>[];

    return Scaffold(
      appBar: AppBar(automaticallyImplyLeading: false),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xl,
              AppSpacing.lg,
              AppSpacing.xl,
            ),
            children: [
              Center(child: Icon(icon, size: 56, color: tone)),
              AppSpacing.vGap16,
              Semantics(
                header: true,
                liveRegion: true,
                child: Text(
                  title,
                  key: const Key('student_payment_result_title'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (text.isNotEmpty) ...[
                AppSpacing.vGap8,
                Text(
                  text,
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
              if (unlocked.isNotEmpty) ...[
                AppSpacing.vGap16,
                PaymentSectionTitle(l10n.studentPayResultUnlocked),
                for (final (i, item) in unlocked.indexed) ...[
                  if (i > 0) const Divider(height: 1, thickness: 0.5),
                  AppListRow(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.md,
                    ),
                    title: item.courseName,
                    subtitle: item.className ?? l10n.studentOrderSelfStudy,
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, a) in actions.indexed) ...[
              if (i > 0) AppSpacing.vGap8,
              a,
            ],
          ],
        ),
      ),
    );
  }
}
