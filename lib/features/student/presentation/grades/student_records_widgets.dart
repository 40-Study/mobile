import 'package:flutter/material.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/utils/network_failure_text.dart';

class StudentRecordsBody extends StatelessWidget {
  const StudentRecordsBody({
    super.key,
    required this.loading,
    required this.failure,
    required this.empty,
    required this.onRefresh,
    required this.children,
    this.onRetry,
  });
  final bool loading;
  final Failure? failure;
  final String empty;
  final Future<void> Function() onRefresh;

  /// Thử lại đúng thao tác lỗi (vd load more); null = tải lại từ đầu
  final Future<void> Function()? onRetry;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final error = failure;
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          if (loading) const Center(child: CircularProgressIndicator()),
          if (error != null) ...[
            Text(switch (error) {
              NetworkFailure() => networkFailureText(l10n, error),
              UnauthorizedFailure() => l10n.studentSessionExpired,
              _ => l10n.errorUnknown,
            }, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            TextButton(
              onPressed: loading ? null : (onRetry ?? onRefresh),
              child: Text(l10n.tryAgainButton),
            ),
          ],
          if (!loading && error == null && children.isEmpty) Text(empty),
          ...children,
        ],
      ),
    );
  }
}
