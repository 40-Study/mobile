import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/ui/components/components.dart';

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      child: AppStateView(
        icon: Icons.sync_problem_rounded,
        isError: true,
        title: l10n.studentNotifLoadError,
        message: message,
        actionLabel: l10n.tryAgainButton,
        onAction: onRetry,
      ),
    );
  }
}
