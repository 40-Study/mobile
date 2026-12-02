import 'package:flutter/material.dart';
import 'package:study/features/student/bloc/portfolio/portfolio_state.dart';
import 'package:study/features/student/presentation/friends/community_ui.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

import 'portfolio_section_header.dart';

/// Mục Kinh nghiệm: dòng phẳng, mô tả nằm dưới.
class ExperienceSection extends StatelessWidget {
  const ExperienceSection({
    super.key,
    required this.experiences,
    required this.isEditMode,
    required this.visible,
    required this.onToggleVisibility,
    this.onAddExperience,
  });

  final List<Experience> experiences;
  final bool isEditMode;
  final bool visible;
  final VoidCallback onToggleVisibility;
  final VoidCallback? onAddExperience;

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
            title: l10n.experience,
            visible: visible,
            isEditMode: isEditMode,
            onToggleVisibility: onToggleVisibility,
          ),
          if (visible) ...[
            for (var i = 0; i < experiences.length; i++) ...[
              if (i > 0) const CommunityRowDivider(indent: 72),
              _ExperienceItem(experience: experiences[i]),
            ],
            if (isEditMode)
              PortfolioAddButton(
                label: l10n.addExperience,
                onPressed: onAddExperience,
              ),
          ],
        ],
      ),
    );
  }
}

class _ExperienceItem extends StatelessWidget {
  const _ExperienceItem({required this.experience});

  final Experience experience;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppIconBadge(Icons.work_outline_rounded, size: 44),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(experience.position, style: tt.titleSmall),
                const SizedBox(height: 2),
                Text(
                  '${experience.company} · ${experience.startDate} – '
                  '${experience.endDate ?? l10n.present}',
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
                if (experience.description.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    experience.description,
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
