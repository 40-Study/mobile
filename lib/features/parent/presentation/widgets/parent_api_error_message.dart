import 'dart:async';

import 'package:dio/dio.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/l10n/app_localizations.dart';

/// Map lỗi route `/parent/children/:id/*` sang câu l10n, không hiện e.toString().
String parentApiErrorMessage(
  AppLocalizations l10n,
  Object error, {
  String? fallback,
}) {
  final defaultText = fallback ?? l10n.parentApiLoadFailed;
  if (error is TimeoutException) return l10n.parentNetworkErrorRetry;
  if (error is DioException) {
    final status = error.response?.statusCode;
    final body = error.response?.data;
    final code = body is Map<String, dynamic> ? body['code'] : null;
    if (status == 401) return l10n.parentSessionExpired;
    if (status == 403) {
      return code == 'ERR_CHILD_NOT_LINKED'
          ? l10n.parentApiNotLinked
          : l10n.parentApiForbidden;
    }
    if (status == null) {
      return switch (error.type) {
        DioExceptionType.connectionError ||
        DioExceptionType.connectionTimeout ||
        DioExceptionType.receiveTimeout ||
        DioExceptionType.sendTimeout => l10n.parentNetworkErrorRetry,
        _ => defaultText,
      };
    }
    return defaultText;
  }
  return switch (error) {
    NetworkFailure() => l10n.parentNetworkErrorRetry,
    UnauthorizedFailure() => l10n.parentSessionExpired,
    _ => defaultText,
  };
}
