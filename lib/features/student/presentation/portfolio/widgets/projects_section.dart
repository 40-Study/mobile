import 'package:flutter/material.dart';
import 'package:study/features/student/bloc/portfolio/portfolio_state.dart';
import 'package:study/features/student/presentation/friends/community_ui.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

import 'portfolio_section_header.dart';

/// Mục Dự án nổi bật: mỗi dự án là một dòng phẳng.
class ProjectsSection extends StatelessWidget {
  const ProjectsSection({
    super.key,
    required this.projects,
    required this.isEditMode,
    required this.visible,
    required this.onToggleVisibility,
    this.onAddProject,
    this.onRemoveProject,
  });

  final List<Project> projects;
  final bool isEditMode;
  final bool visible;
  final VoidCallback onToggleVisibility;
  final VoidCallback? onAddProject;
  final void Function(int index)? onRemoveProject;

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
            title: l10n.featuredProjects,
            visible: visible,
            isEditMode: isEditMode,
            onToggleVisibility: onToggleVisibility,
          ),
          if (visible) ...[
            for (var i = 0; i < projects.length; i++) ...[
              if (i > 0) const CommunityRowDivider(indent: 72),
              _ProjectRow(
                project: projects[i],
                onRemove: isEditMode && onRemoveProject != null
                    ? () => onRemoveProject!(i)
                    : null,
              ),
            ],
            if (isEditMode)
              PortfolioAddButton(
                label: l10n.addProject,
                onPressed: onAddProject,
              ),
          ],
        ],
      ),
    );
  }
}

class _ProjectRow extends StatelessWidget {
  const _ProjectRow({required this.project, this.onRemove});

  final Project project;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        onRemove == null ? AppSpacing.lg : AppSpacing.xs,
        AppSpacing.md,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppIconBadge(Icons.folder_outlined, size: 44),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(project.title, style: tt.titleSmall),
                const SizedBox(height: 2),
                Text(
                  '${project.subtitle} · ${project.tool} · ${project.year}',
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
                if (project.description.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    project.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
                const SizedBox(height: AppSpacing.xs + 2),
                CommunityChip(
                  label: project.category,
                  tone: CommunityChipTone.primary,
                ),
              ],
            ),
          ),
          if (onRemove != null)
            IconButton(
              onPressed: onRemove,
              tooltip: l10n.studentPortfolioRemoveItem(project.title),
              icon: Icon(Icons.close_rounded, color: cs.error),
            ),
        ],
      ),
    );
  }
}
