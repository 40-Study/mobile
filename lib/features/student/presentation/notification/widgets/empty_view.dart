import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/ui/components/components.dart';

class EmptyView extends StatelessWidget {
  const EmptyView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      child: AppStateView(
        icon: Icons.notifications_off_outlined,
        title: l10n.studentNotifEmptyTitle,
        message: l10n.studentNotifEmptySubtitle,
      ),
    );
  }
}
