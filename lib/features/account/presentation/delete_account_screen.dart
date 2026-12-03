import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/account/bloc/delete_account/delete_account_cubit.dart';
import 'package:study/features/account/bloc/delete_account/delete_account_state.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Mở màn xoá tài khoản kèm cubit riêng
void openDeleteAccount(BuildContext context) {
  final repository = context.read<AuthRepository>();
  Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => BlocProvider(
        create: (_) => DeleteAccountCubit(authRepository: repository),
        child: const DeleteAccountScreen(),
      ),
    ),
  );
}

/// Xoá tài khoản (DELETE /api/auth/me): cảnh báo, mật khẩu hoặc OTP email
/// (tài khoản Google/Facebook chưa có mật khẩu), xác nhận cuối.
class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  final _password = TextEditingController();
  final _otp = TextEditingController();
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    _password.addListener(_onInputChanged);
    _otp.addListener(_onInputChanged);
  }

  void _onInputChanged() {
    setState(() {});
    context.read<DeleteAccountCubit>().clearError();
  }

  @override
  void dispose() {
    _password.dispose();
    _otp.dispose();
    super.dispose();
  }

  DeleteAccountMethod _methodOf(DeleteAccountState state) {
    if (state.method case final method?) return method;
    final auth = context.read<AuthBloc>().state;
    // has_password null (cache cũ) → giữ luồng mật khẩu
    final noPassword =
        auth is AuthAuthenticated && auth.user.hasPassword == false;
    return noPassword ? DeleteAccountMethod.otp : DeleteAccountMethod.password;
  }

  bool _canSubmit(DeleteAccountState state) => switch (_methodOf(state)) {
    DeleteAccountMethod.password => _password.text.isNotEmpty,
    DeleteAccountMethod.otp => _otp.text.length == 6,
  };

  Future<void> _confirm() async {
    FocusScope.of(context).unfocus();
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            0,
            AppSpacing.xl,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: AppIconBadge(
                  Icons.delete_forever_rounded,
                  size: 56,
                  color: cs.onErrorContainer,
                  background: cs.errorContainer,
                ),
              ),
              AppSpacing.vGap16,
              Text(
                l10n.accountDeleteConfirmTitle,
                textAlign: TextAlign.center,
                style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              AppSpacing.vGap8,
              Text(
                l10n.accountDeleteConfirmBody,
                textAlign: TextAlign.center,
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
              AppSpacing.vGap24,
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      key: const Key('delete_account_keep'),
                      label: l10n.accountDeleteKeep,
                      variant: AppButtonVariant.secondary,
                      onPressed: () => Navigator.pop(ctx, false),
                    ),
                  ),
                  AppSpacing.hGap12,
                  Expanded(
                    child: AppButton(
                      key: const Key('delete_account_confirm'),
                      label: l10n.accountDeleteConfirmAction,
                      variant: AppButtonVariant.danger,
                      onPressed: () => Navigator.pop(ctx, true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (ok != true || !mounted) return;
    final cubit = context.read<DeleteAccountCubit>();
    switch (_methodOf(cubit.state)) {
      case DeleteAccountMethod.password:
        await cubit.submit(_password.text);
      case DeleteAccountMethod.otp:
        await cubit.submitOtp(_otp.text);
    }
  }

  void _onState(BuildContext context, DeleteAccountState state) {
    final l10n = AppLocalizations.of(context)!;
    if (state.status == DeleteAccountStatus.success) {
      // Dùng luồng logout có sẵn → router về màn đăng nhập
      Navigator.of(context).popUntil((route) => route.isFirst);
      context.read<AuthBloc>().add(AuthLoggedOut());
      return;
    }
    final message = switch (state.error) {
      null ||
      DeleteAccountError.wrongPassword ||
      DeleteAccountError.invalidOtp ||
      DeleteAccountError.otpExpired ||
      DeleteAccountError.otpTooManyAttempts => null,
      DeleteAccountError.passwordRequired ||
      DeleteAccountError.hasPassword => l10n.accountDeleteUsePassword,
      DeleteAccountError.otpRequired => l10n.accountDeleteUseOtp,
      DeleteAccountError.otpRateLimited => l10n.accountDeleteOtpRateLimited,
      DeleteAccountError.otpUnavailable => l10n.accountDeleteOtpUnavailable,
      DeleteAccountError.hasBalance => l10n.accountDeleteHasBalance,
      DeleteAccountError.network => l10n.errorNetworkError,
      DeleteAccountError.sessionExpired => l10n.notificationSessionExpired,
      DeleteAccountError.unknown => l10n.accountDeleteFailed,
    };
    if (message != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final auth = context.select<AuthBloc, AuthState>((b) => b.state);
    final email = auth is AuthAuthenticated ? auth.user.email : '';
    final teacher = auth is AuthAuthenticated && auth.isTeacher;

    return BlocConsumer<DeleteAccountCubit, DeleteAccountState>(
      listenWhen: (a, b) => a.status != b.status,
      listener: _onState,
      builder: (context, state) {
        final wrong = state.error == DeleteAccountError.wrongPassword;
        final method = _methodOf(state);
        final otpError = switch (state.error) {
          DeleteAccountError.invalidOtp => l10n.accountDeleteOtpInvalid,
          DeleteAccountError.otpExpired => l10n.accountDeleteOtpExpired,
          DeleteAccountError.otpTooManyAttempts =>
            l10n.accountDeleteOtpTooManyAttempts,
          _ => null,
        };
        final effects = [
          l10n.accountDeleteEffectDisabled,
          l10n.accountDeleteEffectSignedOut,
          l10n.accountDeleteEffectContent,
          if (teacher) l10n.accountDeleteEffectTeacherBalance,
        ];
        return Scaffold(
          backgroundColor: cs.surface,
          appBar: AppBar(
            title: Text(l10n.deleteAccount),
            centerTitle: false,
            backgroundColor: cs.surface,
            surfaceTintColor: Colors.transparent,
            scrolledUnderElevation: 0,
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.xl,
            ),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: AppIconBadge(
                  Icons.delete_outline_rounded,
                  size: 48,
                  color: cs.onErrorContainer,
                  background: cs.errorContainer,
                ),
              ),
              AppSpacing.vGap12,
              Text(
                l10n.accountDeleteHeading,
                style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              if (email.isNotEmpty) ...[
                AppSpacing.vGap4,
                Text(
                  email,
                  style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
              AppSpacing.vGap24,
              Text(
                l10n.accountDeleteEffectsTitle,
                style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              AppSpacing.vGap8,
              for (final effect in effects)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ExcludeSemantics(
                        child: Text(
                          '•',
                          style: tt.bodyMedium?.copyWith(color: cs.error),
                        ),
                      ),
                      AppSpacing.hGap8,
                      Expanded(child: Text(effect, style: tt.bodyMedium)),
                    ],
                  ),
                ),
              AppSpacing.vGap16,
              if (method == DeleteAccountMethod.password)
                TextField(
                  key: const Key('delete_account_password'),
                  controller: _password,
                  obscureText: _obscure,
                  enabled: !state.isSubmitting,
                  autofillHints: const [AutofillHints.password],
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) {
                    if (_canSubmit(state)) _confirm();
                  },
                  decoration: InputDecoration(
                    labelText: l10n.accountDeletePasswordLabel,
                    errorText: wrong ? l10n.accountDeleteWrongPassword : null,
                    border: OutlineInputBorder(
                      borderRadius: AppRadius.borderMd,
                    ),
                    suffixIcon: IconButton(
                      tooltip: _obscure
                          ? l10n.accountPasswordShow
                          : l10n.accountPasswordHide,
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                ),
              if (method == DeleteAccountMethod.otp)
                ..._otpSection(context, state, otpError),
            ],
          ),
          bottomNavigationBar: SafeArea(
            minimum: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: AppButton(
              key: const Key('delete_account_submit'),
              label: l10n.accountDeleteSubmit,
              variant: AppButtonVariant.danger,
              loading: state.isSubmitting,
              onPressed: !_canSubmit(state) || state.isSubmitting
                  ? null
                  : _confirm,
            ),
          ),
        );
      },
    );
  }

  // Tài khoản không mật khẩu: xin mã qua email rồi nhập 6 số
  List<Widget> _otpSection(
    BuildContext context,
    DeleteAccountState state,
    String? otpError,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final sent = state.otpStatus == DeleteOtpStatus.sent;
    final minutes = ((state.otpExpiresInSeconds ?? 300) / 60).ceil();
    return [
      Text(
        l10n.accountDeleteOtpHint,
        style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
      ),
      AppSpacing.vGap12,
      AppButton(
        key: const Key('delete_account_send_otp'),
        label: sent ? l10n.accountDeleteOtpResend : l10n.accountDeleteOtpSend,
        variant: AppButtonVariant.secondary,
        icon: Icons.mail_outline_rounded,
        loading: state.isSendingOtp,
        onPressed: state.isSendingOtp || state.isSubmitting
            ? null
            : () => context.read<DeleteAccountCubit>().requestOtp(),
      ),
      if (sent) ...[
        AppSpacing.vGap8,
        Text(
          l10n.accountDeleteOtpSent(minutes),
          style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
        ),
      ],
      AppSpacing.vGap12,
      TextField(
        key: const Key('delete_account_otp'),
        controller: _otp,
        enabled: !state.isSubmitting,
        keyboardType: TextInputType.number,
        autofillHints: const [AutofillHints.oneTimeCode],
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(6),
        ],
        textInputAction: TextInputAction.done,
        onSubmitted: (_) {
          if (_canSubmit(state)) _confirm();
        },
        decoration: InputDecoration(
          labelText: l10n.accountDeleteOtpLabel,
          errorText: otpError,
          border: OutlineInputBorder(borderRadius: AppRadius.borderMd),
        ),
      ),
    ];
  }
}
