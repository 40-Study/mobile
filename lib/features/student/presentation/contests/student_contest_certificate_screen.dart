import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/contests/contest_certificate_cubit.dart';
import 'package:study/features/student/data/contests/contest_models.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

import 'widgets/contest_format.dart';
import 'widgets/contest_status_views.dart';

/// Chứng nhận của chính mình; cần [ContestCertificateCubit] trong context.
class StudentContestCertificateScreen extends StatelessWidget {
  const StudentContestCertificateScreen({super.key, required this.contest});

  final ContestSummary contest;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.studentContestCertificateTitle)),
      body: BlocBuilder<ContestCertificateCubit, ContestCertificateState>(
        builder: (context, state) {
          final cert = state.certificate;
          if (state.status == ContestCertificateStatus.failure) {
            return ContestErrorView(
              title: l10n.studentContestCertificateLoadFailed,
              failure: state.failure,
              onRetry: context.read<ContestCertificateCubit>().retry,
            );
          }
          if (cert == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return _CertificateView(cert: cert);
        },
      ),
    );
  }
}

class _CertificateView extends StatelessWidget {
  const _CertificateView({required this.cert});

  final ContestCertificate cert;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final issued = cert.issuedAt;
    return ListView(
      padding: AppSpacing.paddingLg,
      children: [
        Container(
          padding: AppSpacing.paddingXl,
          decoration: BoxDecoration(
            border: Border.all(color: cs.tertiary, width: 3),
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Column(
            children: [
              Icon(Icons.workspace_premium, size: 56, color: cs.tertiary),
              AppSpacing.vGap12,
              Text(
                l10n.studentContestCertificateTitle,
                style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                textAlign: TextAlign.center,
              ),
              AppSpacing.vGap16,
              Text(
                cert.userName,
                style: tt.headlineSmall?.copyWith(
                  color: cs.primary,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              AppSpacing.vGap8,
              Text(
                l10n.studentContestCertificateAwarded,
                textAlign: TextAlign.center,
              ),
              AppSpacing.vGap4,
              Text(
                cert.contestTitle,
                style: tt.titleMedium,
                textAlign: TextAlign.center,
              ),
              if (cert.rank != null) ...[
                AppSpacing.vGap8,
                Text(l10n.studentContestCertificateRank(cert.rank!)),
              ],
              AppSpacing.vGap16,
              SelectableText(
                l10n.studentContestCertificateNumber(cert.certificateNumber),
                style: tt.bodySmall,
                textAlign: TextAlign.center,
              ),
              if (issued != null)
                Text(
                  l10n.studentContestCertificateIssued(
                    ContestFormat.date(l10n, issued),
                  ),
                  style: tt.bodySmall,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
