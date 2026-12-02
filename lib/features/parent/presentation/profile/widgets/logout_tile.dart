import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/parent/presentation/profile/widgets/settings_section.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Dòng Đăng xuất chữ đỏ, nằm riêng một nhóm cuối màn Tài khoản.
class LogoutTile extends StatelessWidget {
  const LogoutTile({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;

    return SettingsGroup(
      children: [
        Semantics(
          button: true,
          child: InkWell(
            key: const Key('logout_tile'),
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.md,
                ),
                child: Row(
                  children: [
                    AppIconBadge(
                      Icons.logout_rounded,
                      color: cs.onErrorContainer,
                      background: cs.errorContainer,
                    ),
                    AppSpacing.hGap12,
                    Expanded(
                      child: Text(
                        l10n.logout,
                        style: tt.titleSmall?.copyWith(
                          color: cs.error,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

void showLogoutConfirmation(BuildContext context) {
  final cs = Theme.of(context).colorScheme;
  final tt = Theme.of(context).textTheme;
  final l10n = AppLocalizations.of(context)!;

  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.sheet),
      ),
    ),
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
                Icons.logout_rounded,
                size: 56,
                color: cs.onErrorContainer,
                background: cs.errorContainer,
              ),
            ),
            AppSpacing.vGap16,
            Text(
              l10n.logout,
              textAlign: TextAlign.center,
              style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            AppSpacing.vGap8,
            Text(
              l10n.logoutConfirm,
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            AppSpacing.vGap24,
            AppButton(
              key: const Key('logout_confirm'),
              label: l10n.logout,
              variant: AppButtonVariant.danger,
              onPressed: () {
                Navigator.pop(ctx);
                context.read<AuthBloc>().add(AuthLoggedOut());
              },
            ),
            AppSpacing.vGap12,
            AppButton(
              key: const Key('logout_cancel'),
              label: l10n.cancel,
              variant: AppButtonVariant.secondary,
              onPressed: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    ),
  );
}
