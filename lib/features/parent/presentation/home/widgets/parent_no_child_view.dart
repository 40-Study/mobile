import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/ui/components/components.dart';

/// Trạng thái chưa liên kết con: 1 icon + 1 câu + nút Liên kết con.
class ParentNoChildView extends StatelessWidget {
  const ParentNoChildView({super.key, required this.onLinkChild});

  final VoidCallback onLinkChild;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppStateView(
      icon: Icons.family_restroom_rounded,
      title: l10n.parentHomeNoChildTitle,
      message: l10n.parentHomeNoChildBody,
      actionLabel: l10n.parentHomeNoChildAction,
      onAction: onLinkChild,
    );
  }
}
