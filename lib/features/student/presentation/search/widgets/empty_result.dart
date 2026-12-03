import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/ui/components/components.dart';

/// Empty state khi search không có kết quả
class EmptyResult extends StatelessWidget {
  const EmptyResult({super.key, required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      child: AppStateView(
        icon: Icons.search_off_rounded,
        title: l10n.studentSearchNoResults,
        message: l10n.studentSearchEmptyQuery(query),
      ),
    );
  }
}
