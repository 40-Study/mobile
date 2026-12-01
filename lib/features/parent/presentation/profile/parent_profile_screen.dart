import 'package:flutter/material.dart';
import 'package:study/features/account/presentation/shared_account_content.dart';
import 'package:study/features/parent/presentation/children/open_manage_children.dart';
import 'package:study/features/parent/presentation/profile/widgets/widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

class ParentProfileScreen extends StatelessWidget {
  const ParentProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => SharedAccountContent(
    roleSettings: (context) => [
      SettingItem(
        icon: Icons.family_restroom_rounded,
        iconColor: AchievementColors.orange,
        title: AppLocalizations.of(context)!.parentManageChildren,
        subtitle: AppLocalizations.of(
          context,
        )!.parentProfileManageChildrenSubtitle,
        onTap: () => openManageChildren(context),
      ),
    ],
  );
}
