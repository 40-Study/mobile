import 'package:flutter/material.dart';
import 'package:study/features/course/data/models/certificate_model.dart';
import 'package:study/features/student/presentation/achievement/widgets/certificate_date.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

class CourseInformation extends StatelessWidget {
  const CourseInformation({super.key, required this.certificate});

  final CertificateModel certificate;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final name = certificate.instructorName?.trim();
    final instructor = name == null || name.isEmpty ? null : name;

    // Mục phẳng: cặp nhãn–giá trị kẻ mảnh
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Builder(
        builder: (context) {
          final l10n = AppLocalizations.of(context)!;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.courseInfo,
                style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              AppSpacing.vGap16,
              _InfoRow(
                icon: Icons.menu_book_rounded,
                label: l10n.course,
                value: certificate.courseTitle ?? '',
              ),
              const _InfoDivider(),
              _InfoRow(
                icon: Icons.calendar_today_rounded,
                label: l10n.completionDate,
                value: formatCertificateDate(
                  certificate.issueDate,
                  l10n.localeName,
                ),
              ),
              // Chỉ hiện instructor khi API có trả; thời lượng/cấp độ API chưa có nên bỏ
              if (instructor != null) ...[
                const _InfoDivider(),
                _InfoRow(
                  icon: Icons.person_rounded,
                  label: l10n.instructor,
                  value: instructor,
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Icon(icon, size: 18, color: cs.primary),
          AppSpacing.hGap12,
          Flexible(
            child: Text(
              label,
              style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
          AppSpacing.hGap12,
          Expanded(
            child: Text(
              value,
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoDivider extends StatelessWidget {
  const _InfoDivider();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Divider(
      height: 1,
      thickness: 1,
      color: cs.outlineVariant.withValues(alpha: 0.3),
    );
  }
}
