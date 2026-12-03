import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/features/course/data/models/certificate_model.dart';
import 'package:study/features/student/presentation/achievement/all_certificates_screen.dart';
import 'package:study/features/student/presentation/achievement/certificate_detail_screen.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/ui/components/components.dart';

import 'tone_chip.dart';

/// Chứng chỉ trên tab Thành tích: dòng phẳng thay carousel.
class CertificateRows extends StatelessWidget {
  const CertificateRows({super.key, required this.certificates});

  final List<CertificateModel> certificates;

  static const _preview = 3;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final date = DateFormat.yMMMd(l10n.localeName);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionTitle(
          l10n.yourCertificates,
          actionLabel: l10n.viewAll,
          onAction: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => AllCertificatesScreen(certificates: certificates),
            ),
          ),
        ),
        AppRowGroup(
          surface: false,
          indent: 0,
          children: [
            for (final c in certificates.take(_preview))
              AppListRow(
                padding: const EdgeInsets.symmetric(vertical: 10),
                leading: ToneIcon(
                  Icons.workspace_premium_rounded,
                  tone: c.isValid ? AchTone.warning : AchTone.neutral,
                ),
                title: c.courseTitle?.trim().isNotEmpty == true
                    ? c.courseTitle!
                    : l10n.certificate,
                subtitle: [
                  if (c.issueDate != null) date.format(c.issueDate!.toLocal()),
                  if (c.instructorName?.trim().isNotEmpty == true)
                    c.instructorName!,
                ].join(' · '),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => CertificateDetailScreen(certificate: c),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
