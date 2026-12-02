import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Segmented Xem trước / Chỉnh sửa dưới AppBar.
class ModeToggleButton extends StatelessWidget {
  const ModeToggleButton({
    super.key,
    required this.isEditMode,
    required this.onToggle,
  });

  final bool isEditMode;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: SizedBox(
        width: double.infinity,
        child: SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: false,
              icon: const Icon(Icons.visibility_outlined),
              label: Text(l10n.previewPortfolio),
            ),
            ButtonSegment(
              value: true,
              icon: const Icon(Icons.edit_outlined),
              label: Text(l10n.editPortfolio),
            ),
          ],
          selected: {isEditMode},
          onSelectionChanged: (s) {
            if (s.first != isEditMode) onToggle();
          },
        ),
      ),
    );
  }
}
