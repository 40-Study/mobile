import 'package:flutter/material.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';
import 'package:study/utils/network_failure_text.dart';

/// Khung danh sách chung cho Điểm của tôi / Chuyên cần:
/// kéo làm mới, đang tải, lỗi (không lộ chữ kỹ thuật), trống, dòng phẳng.
class StudentRecordsBody extends StatelessWidget {
  const StudentRecordsBody({
    super.key,
    required this.loading,
    required this.failure,
    required this.empty,
    required this.onRefresh,
    required this.children,
    this.onRetry,
    this.emptyIcon = Icons.inbox_outlined,
  });
  final bool loading;
  final Failure? failure;
  final String empty;
  final Future<void> Function() onRefresh;

  /// Thử lại đúng thao tác lỗi (vd load more); null = tải lại từ đầu
  final Future<void> Function()? onRetry;
  final List<Widget> children;
  final IconData emptyIcon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final error = failure;
    final errorText = error == null
        ? null
        : switch (error) {
            NetworkFailure() => networkFailureText(l10n, error),
            UnauthorizedFailure() => l10n.studentSessionExpired,
            _ => l10n.errorUnknown,
          };
    final retry = loading ? null : (onRetry ?? onRefresh);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          0,
          AppSpacing.sm,
          0,
          AppSpacing.xl + bottomInset,
        ),
        children: [
          if (loading && children.isEmpty) const _RecordsSkeleton(),
          // Đang tải lại khi đã có dòng → vạch tiến trình mảnh
          if (loading && children.isNotEmpty)
            const Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: LinearProgressIndicator(),
            ),
          // Lỗi khi chưa có dữ liệu → trạng thái lỗi đầy đủ
          if (errorText != null && children.isEmpty)
            AppStateView(
              icon: Icons.cloud_off_rounded,
              isError: true,
              title: l10n.errorUnknown,
              message: errorText == l10n.errorUnknown ? null : errorText,
              actionLabel: l10n.tryAgainButton,
              onAction: retry,
            ),
          // Lỗi khi đã có dòng (refresh / xem thêm) → hộp ghi chú, giữ dòng
          if (errorText != null && children.isNotEmpty)
            _ErrorNote(
              text: errorText,
              actionLabel: l10n.tryAgainButton,
              onRetry: retry,
            ),
          if (!loading && error == null && children.isEmpty)
            AppStateView(
              icon: emptyIcon,
              title: l10n.studentGradesNoData,
              message: empty,
            ),
          ...children,
        ],
      ),
    );
  }
}

/// Hộp ghi chú lỗi màu nhạt, có nút thử lại.
class _ErrorNote extends StatelessWidget {
  const _ErrorNote({
    required this.text,
    required this.actionLabel,
    required this.onRetry,
  });

  final String text;
  final String actionLabel;
  final Future<void> Function()? onRetry;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: cs.errorContainer,
          borderRadius: AppRadius.borderMd,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.xs,
            AppSpacing.xs,
          ),
          child: Row(
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: AppIconSize.md,
                color: cs.onErrorContainer,
              ),
              AppSpacing.hGap8,
              Expanded(
                child: Text(
                  text,
                  style: tt.bodySmall?.copyWith(color: cs.onErrorContainer),
                ),
              ),
              TextButton(
                onPressed: onRetry,
                style: TextButton.styleFrom(
                  foregroundColor: cs.onErrorContainer,
                ),
                child: Text(actionLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecordsSkeleton extends StatelessWidget {
  const _RecordsSkeleton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpacing.paddingHorizontalLg,
      child: Column(
        children: [
          for (var i = 0; i < 4; i++)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: Row(
                children: [
                  AppSkeleton(
                    width: AppSpacing.xxl + AppSpacing.sm,
                    height: AppSpacing.xxl + AppSpacing.sm,
                    radius: AppRadius.md,
                  ),
                  AppSpacing.hGap12,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppSkeleton(height: AppSpacing.md + 2),
                        AppSpacing.vGap8,
                        AppSkeleton(width: 140, height: AppSpacing.md),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Tiêu đề mục (vd tên lớp) phẳng, bấm được kèm nhãn phụ bên phải.
class StudentRecordsSectionHeader extends StatelessWidget {
  const StudentRecordsSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onTap,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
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
            if (actionLabel != null) ...[
              AppSpacing.hGap8,
              Flexible(
                child: Text(
                  actionLabel!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tt.labelLarge?.copyWith(color: cs.primary),
                ),
              ),
            ],
            if (onTap != null)
              Icon(Icons.chevron_right_rounded, color: cs.primary),
          ],
        ),
      ),
    );
    if (onTap == null) return row;
    return InkWell(onTap: onTap, child: row);
  }
}

/// Dòng phẳng của danh sách hồ sơ học tập: dẫn đầu, tiêu đề, dòng phụ, đuôi.
class StudentRecordRow extends StatelessWidget {
  const StudentRecordRow({
    super.key,
    required this.leading,
    required this.title,
    this.lines = const [],
    this.trailing,
  });

  final Widget leading;
  final String title;

  /// Các dòng phụ (đã định dạng), mỗi phần tử một dòng.
  final List<Widget> lines;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          leading,
          AppSpacing.hGap12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: tt.titleSmall),
                for (final line in lines) ...[const SizedBox(height: 2), line],
              ],
            ),
          ),
          if (trailing != null) ...[AppSpacing.hGap8, trailing!],
        ],
      ),
    );
  }
}

/// Kẻ mảnh giữa các dòng (thụt theo cột tiêu đề).
class StudentRecordDivider extends StatelessWidget {
  const StudentRecordDivider({super.key});

  @override
  Widget build(BuildContext context) => Divider(
    height: 1,
    thickness: 1,
    indent: AppSpacing.lg,
    endIndent: AppSpacing.lg,
    color: Theme.of(context).colorScheme.outlineVariant,
  );
}

/// Dòng phụ gộp nhiều mẩu thông tin ("Tên lớp · muộn 5 phút · ghi chú").
///
/// Vẽ bằng [RichText] để tên lớp đứng một mình trong dòng phụ không bị
/// trùng với nhãn lớp ở mục "Theo lớp" / chip lọc phía trên.
class StudentRecordMeta extends StatelessWidget {
  const StudentRecordMeta(this.parts, {super.key, this.style, this.maxLines});

  final List<String> parts;
  final TextStyle? style;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final base = DefaultTextStyle.of(context).style.merge(
      style ??
          Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
    );
    return RichText(
      text: TextSpan(text: parts.join(' · '), style: base),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: maxLines,
      overflow: maxLines == null ? TextOverflow.clip : TextOverflow.ellipsis,
    );
  }
}
