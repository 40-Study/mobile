import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/utils/network_failure_text.dart';

/// Ngữ cảnh lỗi để chọn câu fallback / 404 phù hợp.
enum ChildRecordsAction { load, submit, cancel }

/// Map [Failure] sang câu l10n; không bao giờ hiện message thô từ backend.
String childRecordsFailureText(
  AppLocalizations l10n,
  Failure failure, {
  ChildRecordsAction action = ChildRecordsAction.load,
}) {
  final fallback = switch (action) {
    ChildRecordsAction.load => l10n.parentP2ErrorLoad,
    ChildRecordsAction.submit => l10n.parentP2ErrorSubmit,
    ChildRecordsAction.cancel => l10n.parentP2ErrorCancel,
  };
  return switch (failure) {
    NetworkFailure() => networkFailureText(l10n, failure),
    UnauthorizedFailure() => l10n.studentSessionExpired,
    ServerFailure(:final code, :final statusCode) => switch (code) {
      'ERR_CHILD_PERMISSION_DENIED' => l10n.parentP2ErrorNoPermission,
      'ERR_CHILD_NOT_LINKED' => l10n.parentP2ErrorNotLinked,
      'ERR_SESSION_CANCELLED' => l10n.parentP2ErrorSessionCancelled,
      'ERR_ABSENCE_REQUEST_DUPLICATE' => l10n.parentP2ErrorDuplicate,
      'ERR_ABSENCE_ALREADY_APPROVED' => l10n.parentP2ErrorAlreadyApproved,
      'ERR_ABSENCE_REQUEST_NOT_PENDING' => l10n.parentP2ErrorNotPending,
      'ERR_VALIDATION' ||
      'ERR_INVALID_REQUEST' ||
      'ERR_INVALID_ID' => l10n.parentP2ErrorValidation,
      _ when statusCode == 404 => switch (action) {
        ChildRecordsAction.submit => l10n.parentP2ErrorSessionNotFound,
        ChildRecordsAction.cancel => l10n.parentP2ErrorRequestNotFound,
        ChildRecordsAction.load => fallback,
      },
      _ => fallback,
    },
    _ => fallback,
  };
}

final _dayFormat = DateFormat('dd/MM/yyyy');
final _dateTimeFormat = DateFormat('HH:mm dd/MM/yyyy');

String formatChildDay(DateTime date) => _dayFormat.format(date);

/// Hiển thị theo giờ VN (UTC+7) bất kể timezone máy.
String formatChildVnDateTime(DateTime instant) =>
    _dateTimeFormat.format(instant.toUtc().add(const Duration(hours: 7)));

/// Tông màu trạng thái, đủ tương phản ở cả sáng/tối.
enum ChildRecordsTone { success, warning, danger, info, neutral }

Color childRecordsToneColor(BuildContext context, ChildRecordsTone tone) {
  final onSurface = Theme.of(context).colorScheme.onSurface;
  // Trộn semantic với onSurface để đạt tương phản AA ở sáng/tối
  Color mix(Color base) => Color.lerp(base, onSurface, 0.45)!;
  return switch (tone) {
    ChildRecordsTone.success => mix(TogetherSemanticColors.success),
    ChildRecordsTone.warning => mix(TogetherSemanticColors.warning),
    ChildRecordsTone.danger => mix(TogetherSemanticColors.error),
    ChildRecordsTone.info => mix(TogetherSemanticColors.info),
    ChildRecordsTone.neutral => Theme.of(context).colorScheme.onSurfaceVariant,
  };
}

class ChildRecordsChip extends StatelessWidget {
  const ChildRecordsChip({
    super.key,
    required this.label,
    required this.tone,
    this.icon,
  });

  final String label;
  final ChildRecordsTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final color = childRecordsToneColor(context, tone);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: AppRadius.borderFull,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: color),
            AppSpacing.hGap4,
          ],
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Card khung chung (giống thẻ ở màn chi tiết con).
class ChildRecordsCard extends StatelessWidget {
  const ChildRecordsCard({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: AppRadius.borderLg,
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: child,
    );
  }
}

/// Khối lỗi + nút thử lại.
class ChildRecordsError extends StatelessWidget {
  const ChildRecordsError({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: Column(
        children: [
          Icon(Icons.error_outline, size: 40, color: cs.error),
          AppSpacing.vGap12,
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          AppSpacing.vGap12,
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(l10n.tryAgainButton),
          ),
        ],
      ),
    );
  }
}

class ChildRecordsEmpty extends StatelessWidget {
  const ChildRecordsEmpty({super.key, required this.message, this.icon});

  final String message;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
      child: Column(
        children: [
          Icon(
            icon ?? Icons.inbox_outlined,
            size: 40,
            color: cs.onSurfaceVariant,
          ),
          AppSpacing.vGap12,
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// Dải báo làm mới lỗi khi vẫn đang hiện dữ liệu cũ.
class ChildRecordsStaleBanner extends StatelessWidget {
  const ChildRecordsStaleBanner({super.key, required this.onRetry});

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: cs.errorContainer,
        borderRadius: AppRadius.borderMd,
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            l10n.parentP2StaleData,
            style: TextStyle(color: cs.onErrorContainer),
          ),
          TextButton(onPressed: onRetry, child: Text(l10n.tryAgainButton)),
        ],
      ),
    );
  }
}
