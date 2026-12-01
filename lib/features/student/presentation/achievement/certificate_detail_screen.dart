import 'package:flutter/material.dart';
import 'package:study/features/course/data/models/certificate_model.dart';
import 'package:study/theme/theme.dart';

import 'widgets/widgets.dart';

class CertificateDetailScreen extends StatelessWidget {
  const CertificateDetailScreen({super.key, required this.certificate});

  final CertificateModel certificate;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final webBaseUrl = CertificateLinks.envWebBaseUrl();

    return Scaffold(
      backgroundColor: cs.surface,
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                CertificateTopBar(
                  onBack: () => Navigator.pop(context),
                  certificate: certificate,
                  webBaseUrl: webBaseUrl,
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CertificateHeader(certificate: certificate),
                        AppSpacing.vGap24,
                        CertificatePreview(certificate: certificate),
                        AppSpacing.vGap24,
                        CertificateActions(
                          certificate: certificate,
                          webBaseUrl: webBaseUrl,
                        ),
                        AppSpacing.vGap24,
                        CourseInformation(certificate: certificate),
                        const SizedBox(height: 100),
                      ],
                    ),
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
