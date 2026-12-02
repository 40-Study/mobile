import 'package:flutter/material.dart';
import 'package:study/theme/theme.dart';

/// Dòng phẳng "Bạn sẽ học được" có dấu check.
class ObjectiveItem extends StatelessWidget {
  const ObjectiveItem({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final tokens = context.tokens;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: tokens.successContainer,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(
              Icons.check_rounded,
              size: 16,
              color: tokens.onSuccessContainer,
            ),
          ),
          AppSpacing.hGap12,
          Expanded(child: Text(text, style: tt.bodyMedium)),
        ],
      ),
    );
  }
}
