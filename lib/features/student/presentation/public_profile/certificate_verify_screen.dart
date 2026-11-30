import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/bloc/public_profile/public_profile_cubit.dart';
import 'package:study/features/student/data/public_profile/public_profile_models.dart';
import 'package:study/features/student/presentation/public_profile/public_profile_widgets.dart';
import 'package:study/l10n/app_localizations.dart';

class CertificateVerifyScreen extends StatefulWidget {
  const CertificateVerifyScreen({super.key, this.number});

  final String? number;

  @override
  State<CertificateVerifyScreen> createState() =>
      _CertificateVerifyScreenState();
}

class _CertificateVerifyScreenState extends State<CertificateVerifyScreen> {
  late final TextEditingController _number;

  @override
  void initState() {
    super.initState();
    _number = TextEditingController(text: widget.number);
  }

  @override
  void dispose() {
    _number.dispose();
    super.dispose();
  }

  void _verify() => context.read<CertificateVerifyCubit>().verify(_number.text);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.studentCertVerifyTitle)),
      body:
          BlocBuilder<
            CertificateVerifyCubit,
            PublicLookupState<CertificateVerification>
          >(
            builder: (context, state) {
              final loading = state.status == PublicLookupStatus.loading;
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextField(
                    controller: _number,
                    autocorrect: false,
                    textInputAction: TextInputAction.search,
                    onChanged: (_) =>
                        context.read<CertificateVerifyCubit>().clear(),
                    onSubmitted: (_) => _verify(),
                    decoration: InputDecoration(
                      labelText: l10n.studentCertVerifyNumber,
                      border: const OutlineInputBorder(),
                      errorText: state.status == PublicLookupStatus.invalidInput
                          ? l10n.studentCertVerifyRequired
                          : null,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: loading ? null : _verify,
                    child: Text(l10n.studentCertVerifySubmit),
                  ),
                  const SizedBox(height: 24),
                  switch (state.status) {
                    PublicLookupStatus.loading => const Center(
                      child: CircularProgressIndicator(),
                    ),
                    PublicLookupStatus.failure => PublicLookupError(
                      message:
                          state.failure is ServerFailure &&
                              (state.failure as ServerFailure).statusCode == 404
                          ? l10n.studentCertVerifyInvalid
                          : publicLookupFailureText(l10n, state.failure),
                      onRetry: _verify,
                    ),
                    PublicLookupStatus.success => _CertificateResult(
                      certificate: state.data!,
                    ),
                    PublicLookupStatus.initial ||
                    PublicLookupStatus.invalidInput => const SizedBox.shrink(),
                  },
                ],
              );
            },
          ),
    );
  }
}

class _CertificateResult extends StatelessWidget {
  const _CertificateResult({required this.certificate});
  final CertificateVerification certificate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              certificate.valid ? Icons.verified_outlined : Icons.error_outline,
            ),
            Text(
              certificate.revoked
                  ? l10n.studentCertVerifyRevoked
                  : certificate.valid
                  ? l10n.studentCertVerifyValid
                  : l10n.studentCertVerifyInvalid,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (certificate.valid) ...[
              if (certificate.number case final number?)
                ListTile(
                  title: Text(l10n.studentCertVerifyNumber),
                  subtitle: Text(number),
                ),
              if (certificate.name case final name?)
                ListTile(
                  title: Text(l10n.studentCertVerifyName),
                  subtitle: Text(name),
                ),
              if (certificate.course case final course?)
                ListTile(
                  title: Text(l10n.studentCertVerifyCourse),
                  subtitle: Text(course),
                ),
              if (certificate.issuedAt case final date?)
                Text(
                  l10n.studentCertVerifyIssued(
                    publicProfileDate(context, date),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
