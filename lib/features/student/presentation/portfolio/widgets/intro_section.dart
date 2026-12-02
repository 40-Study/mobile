import 'package:flutter/material.dart';
import 'package:study/features/student/bloc/portfolio/portfolio_state.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

import 'portfolio_section_header.dart';

/// Mục Giới thiệu: dải 4 số liệu nằm ngang (stat4).
class IntroSection extends StatelessWidget {
  const IntroSection({
    super.key,
    required this.stats,
    required this.isEditMode,
    required this.visible,
    required this.onToggleVisibility,
  });

  final PortfolioStats stats;
  final bool isEditMode;
  final bool visible;
  final VoidCallback onToggleVisibility;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AnimatedOpacity(
      opacity: visible ? 1.0 : 0.5,
      duration: AppMotion.of(context, AppMotion.fast),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PortfolioSectionHeader(
            title: l10n.introduction,
            visible: visible,
            isEditMode: isEditMode,
            onToggleVisibility: onToggleVisibility,
          ),
          if (visible)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                0,
              ),
              child: AppStatStrip(
                stats: [
                  AppStat(
                    value: stats.yearsExperience,
                    label: l10n.yearsExperience,
                  ),
                  AppStat(
                    value: stats.projectsCompleted.toString(),
                    label: l10n.projectsCompleted,
                  ),
                  AppStat(
                    value: stats.certificates.toString(),
                    label: l10n.certificate,
                  ),
                  AppStat(value: '${stats.followers}+', label: l10n.followers),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
