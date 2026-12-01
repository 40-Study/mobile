import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/course/data/models/certificate_model.dart';
import 'package:study/features/course/repository/course_repository.dart';
import 'package:study/features/student/bloc/certificate_pdf/certificate_pdf_cubit.dart';
import 'package:study/features/student/bloc/certificate_pdf/certificate_pdf_state.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

import 'widgets/widgets.dart';

class CertificateDetailScreen extends StatelessWidget {
  const CertificateDetailScreen({
    super.key,
    required this.certificate,
    this.launcher = launchCertificateUrl,
  });

  final CertificateModel certificate;
  final CertificateUrlLauncher launcher;

  @override
  Widget build(BuildContext context) {
    final body = _CertificateDetailBody(
      certificate: certificate,
      launcher: launcher,
    );
    // Không có repository (preview/test) → dùng link sẵn có, không refresh
    if (!diContainer.isRegistered<CourseRepository>()) return body;
    return BlocProvider(
      create: (_) =>
          CertificatePdfCubit(diContainer<CourseRepository>(), certificate),
      child: BlocListener<CertificatePdfCubit, CertificatePdfState>(
        listenWhen: (prev, curr) => prev.revision != curr.revision,
        listener: _onPdfResult,
        child: body,
      ),
    );
  }

  void _onPdfResult(BuildContext context, CertificatePdfState state) {
    final l10n = AppLocalizations.of(context)!;
    final uri = state.pdfUri;
    if (state.status == CertificatePdfStatus.ready && uri != null) {
      CertificateLinks.open(context, uri, launcher);
      return;
    }
    final message = switch ((state.status, state.failure)) {
      (CertificatePdfStatus.preparing, _) => l10n.certificatePdfPreparing,
      (_, NetworkFailure()) => l10n.errorNetworkError,
      (_, UnauthorizedFailure()) => l10n.studentSessionExpired,
      _ => l10n.certificatePdfLoadFailed,
    };
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _CertificateDetailBody extends StatelessWidget {
  const _CertificateDetailBody({
    required this.certificate,
    required this.launcher,
  });

  final CertificateModel certificate;
  final CertificateUrlLauncher launcher;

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
                  launcher: launcher,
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
                          launcher: launcher,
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
