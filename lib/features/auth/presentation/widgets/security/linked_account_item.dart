import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

class LinkedAccountItem extends StatelessWidget {
  const LinkedAccountItem({
    super.key,
    required this.provider,
    required this.email,
    required this.isLinked,
    required this.isLoading,
    required this.onTap,
  });

  final String provider;
  final String? email;
  final bool isLinked;
  final bool isLoading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final tokens = context.tokens;

    return ListTile(
      onTap: isLoading ? null : onTap,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xs,
      ),
      minTileHeight: 56,
      leading: AppIconBadge(
        _getProviderIcon(provider),
        color: isLinked ? tokens.onSuccessContainer : cs.onSurfaceVariant,
        background: isLinked
            ? tokens.successContainer
            : cs.surfaceContainerHighest,
      ),
      title: Text(_getProviderName(provider), style: tt.titleSmall),
      subtitle: Text(
        isLinked
            ? (email ?? l10n.authLinkedAccountLinked)
            : l10n.authLinkedAccountNotLinked,
        style: tt.bodySmall?.copyWith(
          color: isLinked ? tokens.success : cs.onSurfaceVariant,
        ),
      ),
      trailing: isLoading
          ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: isLinked
                    ? cs.surfaceContainerHighest
                    : cs.primaryContainer,
                borderRadius: AppRadius.borderFull,
              ),
              child: Text(
                isLinked
                    ? l10n.authLinkedAccountUnlink
                    : l10n.authLinkedAccountLink,
                style: tt.labelSmall?.copyWith(
                  color: isLinked ? cs.onSurface : cs.onPrimaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
    );
  }

  String _getProviderName(String provider) {
    return switch (provider.toLowerCase()) {
      'google' => 'Google',
      'facebook' => 'Facebook',
      'github' => 'GitHub',
      _ => provider,
    };
  }

  IconData _getProviderIcon(String provider) {
    return switch (provider.toLowerCase()) {
      'google' => Icons.g_mobiledata,
      'facebook' => Icons.facebook,
      'github' => Icons.code,
      _ => Icons.link,
    };
  }
}
