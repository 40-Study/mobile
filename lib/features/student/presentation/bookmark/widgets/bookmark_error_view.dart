import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/ui/components/components.dart';

class BookmarkErrorView extends StatelessWidget {
  const BookmarkErrorView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  /// Message đã map từ Failure qua l10n.
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppStateView(
      icon: Icons.wifi_off_rounded,
      isError: true,
      title: l10n.scheduleErrorLoadData,
      message: message,
      actionLabel: l10n.tryAgainButton,
      onAction: onRetry,
    );
  }
}
