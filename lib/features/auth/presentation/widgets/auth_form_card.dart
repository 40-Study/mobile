import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Sheet chứa form auth: full width, bo góc trên 24, kéo tới đáy màn.
class AuthFormCard extends StatelessWidget {
  const AuthFormCard({super.key, required this.child, this.showLogo = false});

  final Widget child;
  final bool showLogo;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.xl + 4,
        AppSpacing.xl,
        // Chừa home indicator vì sheet chạm đáy
        AppSpacing.xl + MediaQuery.viewPaddingOf(context).bottom,
      ),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          // Tablet: giữ form gọn ở giữa
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showLogo) ...[
                Text(
                  l10n.appTitle,
                  style: tt.headlineSmall?.copyWith(color: cs.primary),
                ),
                AppSpacing.vGap24,
              ],
              child,
            ],
          ),
        ),
      ),
    );
  }
}
