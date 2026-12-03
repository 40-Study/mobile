import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/bloc/public_profile/public_profile_cubit.dart';
import 'package:study/features/student/data/public_profile/public_profile_models.dart';
import 'package:study/features/student/presentation/friends/community_ui.dart';
import 'package:study/features/student/presentation/public_profile/public_profile_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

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

  void _verify() {
    // Ẩn keyboard để thấy kết quả ngay sau 1 lần bấm
    FocusScope.of(context).unfocus();
    context.read<CertificateVerifyCubit>().verify(_number.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<
      CertificateVerifyCubit,
      PublicLookupState<CertificateVerification>
    >(
      builder: (context, state) {
        final loading = state.status == PublicLookupStatus.loading;
        return Scaffold(
          appBar: AppBar(title: Text(l10n.studentCertVerifyTitle)),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.xl,
            ),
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
                  prefixIcon: const Icon(Icons.badge_outlined),
                  errorText: state.status == PublicLookupStatus.invalidInput
                      ? l10n.studentCertVerifyRequired
                      : null,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              switch (state.status) {
                PublicLookupStatus.loading => const Padding(
                  padding: EdgeInsets.all(AppSpacing.xl),
                  child: Center(child: CircularProgressIndicator()),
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
          ),
          // Nút Xác thực ở foot, đẩy lên trên keyboard để bấm được ngay
          bottomNavigationBar: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: CommunityFootBar(
              children: [
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  onPressed: loading ? null : _verify,
                  icon: const Icon(Icons.verified_outlined),
                  label: Text(l10n.studentCertVerifySubmit),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CertificateResult extends StatelessWidget {
  const _CertificateResult({required this.certificate});
  final CertificateVerification certificate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final tokens = context.tokens;
    final ok = certificate.valid && !certificate.revoked;
    Widget kv(String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            flex: 2,
            child: Text(value, style: tt.titleSmall, textAlign: TextAlign.end),
          ),
        ],
      ),
    );
    // Thẻ duy nhất của màn: trạng thái + thông tin chứng chỉ
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: AppRadius.borderLg,
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AppIconBadge(
                ok ? Icons.verified_outlined : Icons.error_outline,
                color: ok ? tokens.onSuccessContainer : cs.onErrorContainer,
                background: ok ? tokens.successContainer : cs.errorContainer,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  certificate.revoked
                      ? l10n.studentCertVerifyRevoked
                      : certificate.valid
                      ? l10n.studentCertVerifyValid
                      : l10n.studentCertVerifyInvalid,
                  style: tt.titleMedium,
                ),
              ),
            ],
          ),
          if (certificate.valid) ...[
            const SizedBox(height: AppSpacing.sm),
            if (certificate.number case final number?)
              kv(l10n.studentCertVerifyNumber, number),
            if (certificate.name case final name?)
              kv(l10n.studentCertVerifyName, name),
            if (certificate.course case final course?)
              kv(l10n.studentCertVerifyCourse, course),
            if (certificate.issuedAt case final date?)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Text(
                  l10n.studentCertVerifyIssued(
                    publicProfileDate(context, date),
                  ),
                  style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
