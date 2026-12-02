import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/ui/components/components.dart';

class BookmarkEmptyView extends StatelessWidget {
  const BookmarkEmptyView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppStateView(
      icon: Icons.bookmark_outline_rounded,
      title: l10n.studentBookmarkEmptyTitle,
      message: l10n.studentBookmarkEmptySubtitle,
    );
  }
}
