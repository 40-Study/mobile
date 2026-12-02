import 'package:flutter/material.dart';
import 'package:study/features/course/data/models/certificate_model.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

import 'certificate_paper.dart';

class CertificatePreview extends StatelessWidget {
  const CertificatePreview({
    super.key,
    required this.certificate,
    this.interactive = true,
  });

  final CertificateModel certificate;

  /// false ở màn toàn màn hình (tránh mở chồng route).
  final bool interactive;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final instructor = certificate.instructorName;
    final paper = CertificatePaper(
      brand: l10n.appTitle,
      subtitle: 'OF COMPLETION',
      preamble: 'This is to certify that',
      recipient: certificate.userName ?? 'Student',
      statement: 'has successfully completed the course',
      title: certificate.courseTitle ?? '',
      leftValue: _formatDate(certificate.issueDate),
      leftLabel: 'Completed on',
      rightValue: instructor?.trim().isNotEmpty == true ? instructor : null,
      rightLabel: 'Course Instructor',
      serial: certificate.certificateNumber,
    );
    if (!interactive) return paper;
    return Semantics(
      button: true,
      hint: l10n.certificate,
      child: GestureDetector(
        onTap: () => _showFullScreen(context),
        child: paper,
      ),
    );
  }

  String _formatDate(DateTime? d) {
    if (d == null) return '';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  void _showFullScreen(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => FullScreenCertificate(certificate: certificate),
      ),
    );
  }
}

/// Xem chứng chỉ toàn màn: nền tối, ✕ + tiêu đề, chụm để phóng to.
class FullScreenCertificate extends StatelessWidget {
  const FullScreenCertificate({super.key, required this.certificate});

  final CertificateModel certificate;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: cs.inverseSurface,
      appBar: AppBar(
        backgroundColor: cs.inverseSurface,
        foregroundColor: cs.onInverseSurface,
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(AppLocalizations.of(context)!.certificate),
      ),
      body: InteractiveViewer(
        minScale: 0.5,
        maxScale: 4.0,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: CertificatePreview(
              certificate: certificate,
              interactive: false,
            ),
          ),
        ),
      ),
    );
  }
}
