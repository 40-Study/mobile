import 'package:flutter/material.dart';
import 'package:study/features/student/bloc/portfolio/portfolio_state.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

import 'portfolio_section_header.dart';

/// Mục Kỹ năng: chip bọc dòng, chấm mức độ nhỏ.
class SkillsSection extends StatelessWidget {
  const SkillsSection({
    super.key,
    required this.skills,
    required this.isEditMode,
    required this.visible,
    required this.onToggleVisibility,
    this.onAddSkill,
    this.onRemoveSkill,
  });

  final List<Skill> skills;
  final bool isEditMode;
  final bool visible;
  final VoidCallback onToggleVisibility;
  final VoidCallback? onAddSkill;
  final void Function(int index)? onRemoveSkill;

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
            title: l10n.skills,
            visible: visible,
            isEditMode: isEditMode,
            onToggleVisibility: onToggleVisibility,
          ),
          if (visible) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                0,
              ),
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (var i = 0; i < skills.length; i++)
                    _SkillChip(
                      skill: skills[i],
                      onRemove: isEditMode && onRemoveSkill != null
                          ? () => onRemoveSkill!(i)
                          : null,
                    ),
                ],
              ),
            ),
            if (isEditMode && onAddSkill != null)
              PortfolioAddButton(label: l10n.addSkill, onPressed: onAddSkill),
          ],
        ],
      ),
    );
  }
}

class _SkillChip extends StatelessWidget {
  const _SkillChip({required this.skill, this.onRemove});

  final Skill skill;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;

    final dots = Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return Container(
          width: 5,
          height: 5,
          margin: const EdgeInsets.only(left: 2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: index < skill.level
                ? cs.onPrimaryContainer
                : cs.onPrimaryContainer.withValues(alpha: 0.25),
          ),
        );
      }),
    );

    return Container(
      padding: EdgeInsets.only(
        left: AppSpacing.md,
        right: onRemove == null ? AppSpacing.md : 0,
      ),
      constraints: const BoxConstraints(minHeight: 36),
      decoration: BoxDecoration(
        color: cs.primaryContainer,
        borderRadius: AppRadius.borderFull,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              skill.name,
              style: tt.labelMedium?.copyWith(color: cs.onPrimaryContainer),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          ExcludeSemantics(child: dots),
          if (onRemove != null)
            IconButton(
              onPressed: onRemove,
              tooltip: l10n.studentPortfolioRemoveItem(skill.name),
              visualDensity: VisualDensity.compact,
              icon: Icon(
                Icons.close_rounded,
                size: AppIconSize.sm,
                color: cs.onPrimaryContainer,
              ),
            ),
        ],
      ),
    );
  }
}
