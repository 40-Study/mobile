import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Gợi ý màn hình rộng cho bài code, không chặn thao tác trên mobile.
class CodeWebRecommendation extends StatelessWidget {
  const CodeWebRecommendation({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.laptop_outlined, size: 18, color: scheme.onSurfaceVariant),
          AppSpacing.hGap8,
          Expanded(
            child: Text(
              AppLocalizations.of(context)!.codeWebRecommendation,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
