import 'package:flutter/material.dart';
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

/// Xoá tài khoản (DELETE /api/auth/me): cảnh báo, mật khẩu, xác nhận cuối.
class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  final _password = TextEditingController();
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    _password.addListener(_onPasswordChanged);
  }

  void _onPasswordChanged() {
    setState(() {});
    context.read<DeleteAccountCubit>().clearError();
  }

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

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
    await context.read<DeleteAccountCubit>().submit(_password.text);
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
      null || DeleteAccountError.wrongPassword => null,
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
              TextField(
                key: const Key('delete_account_password'),
                controller: _password,
                obscureText: _obscure,
                enabled: !state.isSubmitting,
                autofillHints: const [AutofillHints.password],
                textInputAction: TextInputAction.done,
                onSubmitted: (_) {
                  if (_password.text.isNotEmpty) _confirm();
                },
                decoration: InputDecoration(
                  labelText: l10n.accountDeletePasswordLabel,
                  errorText: wrong ? l10n.accountDeleteWrongPassword : null,
                  border: OutlineInputBorder(borderRadius: AppRadius.borderMd),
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
              AppSpacing.vGap8,
              Text(
                l10n.accountDeleteOauthHint,
                style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              ),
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
              onPressed: _password.text.isEmpty || state.isSubmitting
                  ? null
                  : _confirm,
            ),
          ),
        );
      },
    );
  }
}
