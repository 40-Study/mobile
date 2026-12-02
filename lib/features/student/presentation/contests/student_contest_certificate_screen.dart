import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/contests/contest_certificate_cubit.dart';
import 'package:study/features/student/data/contests/contest_models.dart';
import 'package:study/features/student/presentation/achievement/widgets/certificate_paper.dart';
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
        // Cùng mẫu giấy chứng chỉ khoá học, thêm ruy băng hạng
        // Giới hạn bề rộng để số chứng nhận vẫn nằm trong màn
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: CertificatePaper(
              brand: l10n.appTitle,
              subtitle: 'OF ACHIEVEMENT',
              preamble: 'This is to certify that',
              recipient: cert.userName,
              statement: 'has achieved in the contest',
              title: cert.contestTitle,
              ribbon: cert.rank == null
                  ? null
                  : l10n.studentContestCertificateRank(cert.rank!),
              leftValue: issued == null
                  ? null
                  : ContestFormat.date(l10n, issued),
              leftLabel: 'Issued on',
            ),
          ),
        ),
        AppSpacing.vGap16,
        Text(
          l10n.studentContestCertificateAwarded,
          textAlign: TextAlign.center,
          style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
        ),
        AppSpacing.vGap8,
        SelectableText(
          l10n.studentContestCertificateNumber(cert.certificateNumber),
          style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w800),
          textAlign: TextAlign.center,
        ),
        if (issued != null) ...[
          AppSpacing.vGap4,
          Text(
            l10n.studentContestCertificateIssued(
              ContestFormat.date(l10n, issued),
            ),
            textAlign: TextAlign.center,
            style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        ],
      ],
    );
  }
}
