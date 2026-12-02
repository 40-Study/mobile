import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/presentation/friends/community_ui.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/utils/network_failure_text.dart';

String publicProfileDate(BuildContext context, DateTime date) =>
    DateFormat.yMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(date.toLocal());

String publicLookupFailureText(AppLocalizations l10n, Failure? failure) =>
    switch (failure) {
      NetworkFailure() => networkFailureText(l10n, failure),
      UnauthorizedFailure() => l10n.studentSessionExpired,
      _ => l10n.errorUnknown,
    };

class PublicLookupError extends StatelessWidget {
  const PublicLookupError({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => CommunityErrorBlock(
    message: message,
    retryLabel: AppLocalizations.of(context)!.tryAgainButton,
    onRetry: onRetry,
  );
}
