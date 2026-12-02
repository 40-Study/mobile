import 'package:flutter/material.dart';
import 'package:study/features/student/presentation/achievement/widgets/certificate_date.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

import '../all_certificates_screen.dart';

/// Bottom sheet chi tiết chứng chỉ đã cấp; field thiếu thì ẩn dòng.
class CertificateDetailSheet extends StatelessWidget {
  const CertificateDetailSheet({super.key, required this.certificate});

  final CertificateData certificate;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final name = certificate.instructorName?.trim();
    final instructor = name == null || name.isEmpty ? null : name;
    final issueDate = certificate.issueDate;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: cs.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          AppSpacing.vGap24,
          // Preview
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              color: certificate.color.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(
                color: certificate.color.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.workspace_premium_rounded,
                  size: 48,
                  color: certificate.color,
                ),
                AppSpacing.vGap12,
                Text(
                  l10n.certificate.toUpperCase(),
                  style: tt.labelMedium?.copyWith(
                    color: certificate.color,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                AppSpacing.vGap8,
                Text(
                  certificate.courseTitle ??
                      l10n.studentCertificateCourseFallback,
                  style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  textAlign: TextAlign.center,
                ),
                if (instructor != null) ...[
                  AppSpacing.vGap4,
                  Text(
                    instructor,
                    style: tt.bodySmall?.copyWith(
                      fontStyle: FontStyle.italic,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          AppSpacing.vGap16,
          // Details
          if (certificate.certificateNumber != null)
            _DetailRow(
              label: l10n.certificate,
              value: certificate.certificateNumber!,
            ),
          if (issueDate != null)
            _DetailRow(
              label: l10n.completionDate,
              value: formatCertificateDate(issueDate, l10n.localeName),
            ),
          AppSpacing.vGap24,
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.viewCertificate),
            ),
          ),
          AppSpacing.vGap8,
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.close),
            ),
          ),
          AppSpacing.vGap8,
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
          ),
          Text(
            value,
            style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
