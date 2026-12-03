import 'package:flutter/material.dart';
import 'package:study/theme/theme.dart';

/// OAuth provider button (Google, Facebook, GitHub), màu trung tính theo theme.
class OAuthButton extends StatelessWidget {
  const OAuthButton({super.key, required this.provider, required this.onTap});

  final String provider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(AppRadius.md);

    return Semantics(
      button: true,
      label: _label(provider),
      excludeSemantics: true,
      child: Padding(
        // Chừa chỗ cho lip
        padding: const EdgeInsets.only(bottom: 3),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: [
              BoxShadow(color: cs.outlineVariant, offset: const Offset(0, 3)),
            ],
          ),
          child: Material(
            color: cs.surfaceContainerLowest,
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: BorderSide(color: cs.outline, width: 1.5),
            ),
            child: InkWell(
              onTap: onTap,
              borderRadius: radius,
              child: SizedBox(
                width: 52,
                height: 48,
                child: Icon(_icon(provider), color: cs.onSurface, size: 24),
              ),
            ),
          ),
        ),
      ),
    );
  }

  IconData _icon(String provider) => switch (provider.toLowerCase()) {
    'google' => Icons.g_mobiledata,
    'facebook' => Icons.facebook,
    'github' => Icons.code,
    _ => Icons.link,
  };

  String _label(String provider) => switch (provider.toLowerCase()) {
    'google' => 'Google',
    'facebook' => 'Facebook',
    'github' => 'GitHub',
    _ => provider,
  };
}
