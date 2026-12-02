import 'package:flutter/material.dart';
import 'package:study/config/preview_flags.dart';
import 'package:study/features/student/bloc/portfolio/portfolio_state.dart';
import 'package:study/features/student/presentation/friends/community_ui.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

import 'experience_section.dart';
import 'intro_section.dart';
import 'profile_hero.dart';
import 'projects_section.dart';
import 'skills_section.dart';

class PortfolioPreviewScreen extends StatefulWidget {
  const PortfolioPreviewScreen({
    super.key,
    required this.profile,
    required this.stats,
    required this.sections,
    required this.projects,
    required this.skills,
    required this.experiences,
  });

  final PortfolioProfile profile;
  final PortfolioStats stats;
  final List<PortfolioSection> sections;
  final List<Project> projects;
  final List<Skill> skills;
  final List<Experience> experiences;

  @override
  State<PortfolioPreviewScreen> createState() => _PortfolioPreviewScreenState();
}

class _PortfolioPreviewScreenState extends State<PortfolioPreviewScreen> {
  final _jump = SectionJumpController();

  @override
  void dispose() {
    _jump.dispose();
    super.dispose();
  }

  Widget _buildPreviewSection(PortfolioSection section) {
    switch (section.id) {
      case 'intro':
        return IntroSection(
          stats: widget.stats,
          isEditMode: false,
          visible: true,
          onToggleVisibility: () {},
        );
      case 'projects':
        return ProjectsSection(
          projects: widget.projects,
          isEditMode: false,
          visible: true,
          onToggleVisibility: () {},
        );
      case 'skills':
        return SkillsSection(
          skills: widget.skills,
          isEditMode: false,
          visible: true,
          onToggleVisibility: () {},
        );
      case 'experience':
        return ExperienceSection(
          experiences: widget.experiences,
          isEditMode: false,
          visible: true,
          onToggleVisibility: () {},
        );
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    if (!kPreviewDataEnabled) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(l10n.studentPortfolioUnavailable)),
      );
    }

    final visible = [
      for (final section in widget.sections)
        if (section.visible) section,
    ];
    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(title: Text(l10n.previewPortfolio)),
      body: CustomScrollView(
        controller: _jump.scroll,
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                0,
              ),
              child: CommunityNoteBox(
                icon: Icons.info_outline_rounded,
                text: l10n.studentPortfolioDemo,
                warning: true,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: ProfileHero(profile: widget.profile, isEditMode: false),
          ),
          const SliverToBoxAdapter(child: AppSpacing.vGap16),
          // Chỉ đọc: ẩn mục bị tắt, tab chỉ cuộn tới mục
          if (visible.isNotEmpty)
            SectionJumpHeader(
              controller: _jump,
              ids: [for (final s in visible) s.id],
              labels: [for (final s in visible) s.title],
            ),
          for (final section in visible)
            SliverToBoxAdapter(
              child: KeyedSubtree(
                key: _jump.keyOf(section.id),
                child: _buildPreviewSection(section),
              ),
            ),
          const SliverToBoxAdapter(child: AppSpacing.vGap24),
        ],
      ),
      bottomNavigationBar: CommunityFootBar(
        children: [
          AppButton(
            label: l10n.editPortfolio,
            icon: Icons.edit_outlined,
            variant: AppButtonVariant.secondary,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}
