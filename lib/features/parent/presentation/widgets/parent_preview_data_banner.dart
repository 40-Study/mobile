import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Nhãn demo để không nhầm dữ liệu mẫu với dữ liệu thật của con.
class ParentPreviewDataBanner extends StatelessWidget {
  const ParentPreviewDataBanner({
    super.key,
    this.message,
    this.margin = EdgeInsets.zero,
  });

  /// null → dùng thông báo demo mặc định theo locale.
  final String? message;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      margin: margin,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: context.tokens.streakContainer,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: context.learningPalette.warningBright.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.science_outlined,
            size: 16,
            color: context.learningPalette.warningText,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message ?? AppLocalizations.of(context)!.parentPreviewDataDefault,
              style: tt.labelMedium?.copyWith(
                color: context.learningPalette.warningText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
