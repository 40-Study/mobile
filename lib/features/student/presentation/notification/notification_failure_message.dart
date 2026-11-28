import 'package:flutter/widgets.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/bloc/notification/notification_state.dart';
import 'package:study/l10n/app_localizations.dart';

// Map Failure sang message UI; server message không show thẳng
String notificationFailureMessage(BuildContext context, Failure failure) {
  final l10n = AppLocalizations.of(context)!;
  return switch (failure) {
    NetworkFailure() => l10n.errorNetworkError,
    UnauthorizedFailure() => l10n.notificationSessionExpired,
    ServerFailure(statusCode: 404) => l10n.notificationNotFound,
    _ => l10n.errorUnknown,
  };
}

String notificationActionErrorMessage(
  BuildContext context,
  NotificationActionError error,
) {
  final failure = error.failure;
  // Lỗi mạng/phiên/404 có message riêng, còn lại theo action
  if (failure is NetworkFailure ||
      failure is UnauthorizedFailure ||
      (failure is ServerFailure && failure.statusCode == 404)) {
    return notificationFailureMessage(context, failure);
  }
  final l10n = AppLocalizations.of(context)!;
  return switch (error.action) {
    NotificationAction.markRead => l10n.notificationMarkReadFailed,
    NotificationAction.markAllRead => l10n.notificationMarkAllReadFailed,
    NotificationAction.delete => l10n.notificationDeleteFailed,
  };
}
