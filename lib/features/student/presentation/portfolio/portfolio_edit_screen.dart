import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/bloc/portfolio/portfolio_edit_cubit.dart';
import 'package:study/features/student/data/portfolio/portfolio_models.dart';
import 'package:study/features/student/data/portfolio/portfolio_repository.dart';
import 'package:study/features/student/presentation/portfolio/portfolio_assistant_screen.dart';
import 'package:study/features/student/presentation/portfolio/portfolio_item_sheets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';
import 'package:study/utils/network_failure_text.dart';

/// Sửa portfolio 4 tab (thông tin, dự án, kỹ năng, kinh nghiệm), một nút Lưu
/// chung. Pop trả bản đã lưu gần nhất (null nếu chưa lưu lần nào).
class PortfolioEditScreen extends StatelessWidget {
  const PortfolioEditScreen({
    super.key,
    required this.initial,
    this.aiEnabled = false,
  });

  final PortfolioDocument initial;

  /// Backend báo AI đã cấu hình (`configured`) → hiện nút trợ lý.
  final bool aiEnabled;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PortfolioEditCubit(
        diContainer<PortfolioRepository>(),
        initial: initial,
      ),
      child: DefaultTabController(
        length: 4,
        child: _EditView(aiEnabled: aiEnabled),
      ),
    );
  }
}

class _EditView extends StatelessWidget {
  const _EditView({required this.aiEnabled});

  final bool aiEnabled;

  PortfolioDocument? _result(PortfolioEditState s) =>
      s.savedSerial > 0 ? s.saved : null;

  Future<void> _leave(BuildContext context) async {
    final cubit = context.read<PortfolioEditCubit>();
    final navigator = Navigator.of(context);
    if (cubit.state.dirty) {
      final l10n = AppLocalizations.of(context)!;
      final discard = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.studentPortfolioDiscardTitle),
          content: Text(l10n.studentPortfolioDiscardMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.studentPortfolioKeepEditing),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.studentPortfolioDiscard),
            ),
          ],
        ),
      );
      if (discard != true) return;
    }
    navigator.pop(_result(cubit.state));
  }

  Future<void> _openAssistant(BuildContext context) async {
    final cubit = context.read<PortfolioEditCubit>();
    final suggestion = await Navigator.of(context).push<PortfolioDocument>(
      MaterialPageRoute(
        builder: (_) => PortfolioAssistantScreen(current: cubit.state.draft),
      ),
    );
    if (suggestion != null) cubit.applySuggestion(suggestion);
  }

  void _snack(BuildContext context, String text) =>
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return PopScope<PortfolioDocument>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave(context);
      },
      child: MultiBlocListener(
        listeners: [
          BlocListener<PortfolioEditCubit, PortfolioEditState>(
            listenWhen: (p, c) => p.savedSerial != c.savedSerial,
            listener: (context, _) =>
                _snack(context, l10n.studentPortfolioSaved),
          ),
          BlocListener<PortfolioEditCubit, PortfolioEditState>(
            listenWhen: (p, c) =>
                p.status != c.status && c.status == PortfolioEditStatus.failure,
            listener: (context, state) =>
                _snack(context, switch (state.failure) {
                  final NetworkFailure f => networkFailureText(l10n, f),
                  _ => l10n.studentPortfolioSaveFailed,
                }),
          ),
          BlocListener<PortfolioEditCubit, PortfolioEditState>(
            listenWhen: (p, c) =>
                !p.showErrors && c.showErrors && c.errors.isNotEmpty,
            listener: (context, _) {
              DefaultTabController.of(context).animateTo(0);
              _snack(context, l10n.studentPortfolioFixErrors);
            },
          ),
        ],
        child: Scaffold(
          backgroundColor: cs.surface,
          appBar: AppBar(
            title: Text(l10n.studentPortfolioEdit),
            actions: [
              if (aiEnabled)
                IconButton(
                  key: const Key('portfolio-ai'),
                  tooltip: l10n.studentPortfolioAssistantOpen,
                  icon: const Icon(Icons.auto_awesome_outlined),
                  onPressed: () => _openAssistant(context),
                ),
            ],
            bottom: TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              tabs: [
                Tab(text: l10n.studentPortfolioTabInfo),
                Tab(text: l10n.studentPortfolioSectionProjects),
                Tab(text: l10n.studentPortfolioSectionSkills),
                Tab(text: l10n.studentPortfolioSectionExperience),
              ],
            ),
          ),
          body: const TabBarView(
            children: [
              _InfoTab(),
              _ProjectsTab(),
              _SkillsTab(),
              _ExperienceTab(),
            ],
          ),
          bottomNavigationBar: SafeArea(
            minimum: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: BlocBuilder<PortfolioEditCubit, PortfolioEditState>(
              buildWhen: (p, c) => p.status != c.status || p.dirty != c.dirty,
              builder: (context, state) => AppButton(
                key: const Key('portfolio-save'),
                label: l10n.save,
                loading: state.status == PortfolioEditStatus.saving,
                onPressed: state.dirty
                    ? context.read<PortfolioEditCubit>().save
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoTab extends StatelessWidget {
  const _InfoTab();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<PortfolioEditCubit>();
    return BlocBuilder<PortfolioEditCubit, PortfolioEditState>(
      buildWhen: (p, c) =>
          p.revision != c.revision ||
          p.showErrors != c.showErrors ||
          p.errors.length != c.errors.length,
      builder: (context, state) {
        final doc = state.draft;
        final errors = state.showErrors
            ? state.errors
            : const <PortfolioFieldError>{};
        String? error(PortfolioFieldError field, String value, int max) {
          if (!errors.contains(field)) return null;
          return value.trim().isEmpty
              ? l10n.studentPortfolioFieldRequired
              : l10n.studentPortfolioFieldTooLong('$max');
        }

        return ListView(
          key: ValueKey('portfolio-info-${state.revision}'),
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            TextFormField(
              key: const Key('portfolio-headline'),
              initialValue: doc.headline,
              maxLength: PortfolioLimits.headline,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: l10n.studentPortfolioFieldHeadline,
                errorText: error(
                  PortfolioFieldError.headline,
                  doc.headline,
                  PortfolioLimits.headline,
                ),
              ),
              onChanged: cubit.setHeadline,
            ),
            AppSpacing.vGap8,
            TextFormField(
              key: const Key('portfolio-summary'),
              initialValue: doc.summary,
              minLines: 4,
              maxLines: 10,
              maxLength: PortfolioLimits.summary,
              decoration: InputDecoration(
                labelText: l10n.studentPortfolioFieldSummary,
                alignLabelWithHint: true,
                errorText: error(
                  PortfolioFieldError.summary,
                  doc.summary,
                  PortfolioLimits.summary,
                ),
              ),
              onChanged: cubit.setSummary,
            ),
            AppSpacing.vGap8,
            TextFormField(
              key: const Key('portfolio-fullname'),
              initialValue: doc.contact.fullName,
              maxLength: PortfolioLimits.fullName,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: l10n.studentPortfolioFieldFullName,
                errorText: error(
                  PortfolioFieldError.fullName,
                  doc.contact.fullName,
                  PortfolioLimits.fullName,
                ),
              ),
              onChanged: cubit.setFullName,
            ),
            AppSpacing.vGap8,
            TextFormField(
              initialValue: doc.contact.email,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: l10n.studentPortfolioFieldEmail,
                hintText: l10n.studentPortfolioOptional,
              ),
              onChanged: cubit.setEmail,
            ),
            AppSpacing.vGap16,
            TextFormField(
              initialValue: doc.contact.links.join('\n'),
              keyboardType: TextInputType.url,
              minLines: 1,
              maxLines: 5,
              decoration: InputDecoration(
                labelText: l10n.studentPortfolioFieldLinks,
                hintText: l10n.studentPortfolioOptional,
                alignLabelWithHint: true,
              ),
              onChanged: cubit.setLinks,
            ),
          ],
        );
      },
    );
  }
}

/// Dòng phẳng có menu ⋯ (sửa/xoá).
class _ItemRow extends StatelessWidget {
  const _ItemRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onEdit,
    required this.onDelete,
  });

  final String title;
  final String subtitle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppListRow(
      padding: const EdgeInsets.only(
        left: AppSpacing.lg,
        top: AppSpacing.sm,
        bottom: AppSpacing.sm,
      ),
      title: title,
      subtitle: subtitle,
      onTap: onEdit,
      trailing: PopupMenuButton<bool>(
        tooltip: MaterialLocalizations.of(context).moreButtonTooltip,
        icon: const Icon(Icons.more_horiz_rounded),
        onSelected: (delete) => delete ? onDelete() : onEdit(),
        itemBuilder: (_) => [
          PopupMenuItem(
            value: false,
            child: Text(l10n.studentPortfolioItemEdit),
          ),
          PopupMenuItem(
            value: true,
            child: Text(l10n.studentPortfolioItemDelete),
          ),
        ],
      ),
    );
  }
}

/// Khung tab danh sách: dòng phẳng + nút "Thêm" (khoá khi đủ giới hạn).
class _ListTab extends StatelessWidget {
  const _ListTab({
    required this.rows,
    required this.emptyText,
    required this.addLabel,
    required this.limit,
    required this.onAdd,
  });

  final List<Widget> rows;
  final String emptyText;
  final String addLabel;
  final int limit;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final full = rows.length >= limit;
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      children: [
        if (rows.isEmpty)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Text(
              emptyText,
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
        for (final (i, row) in rows.indexed) ...[
          if (i > 0) const Divider(height: 1, indent: AppSpacing.lg),
          row,
        ],
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: full
                ? Text(
                    l10n.studentPortfolioLimitReached('$limit'),
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  )
                : AppButton(
                    label: addLabel,
                    icon: Icons.add_rounded,
                    expand: false,
                    variant: AppButtonVariant.secondary,
                    onPressed: onAdd,
                  ),
          ),
        ),
      ],
    );
  }
}

class _ProjectsTab extends StatelessWidget {
  const _ProjectsTab();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<PortfolioEditCubit>();
    Future<void> edit([int? index]) async {
      final current = index == null ? null : cubit.state.draft.projects[index];
      final project = await showProjectSheet(context, initial: current);
      if (project != null) cubit.saveProject(project, index: index);
    }

    return BlocSelector<
      PortfolioEditCubit,
      PortfolioEditState,
      List<PortfolioProject>
    >(
      selector: (s) => s.draft.projects,
      builder: (context, projects) => _ListTab(
        emptyText: l10n.studentPortfolioEmptyProjects,
        addLabel: l10n.studentPortfolioAddProject,
        limit: PortfolioLimits.projects,
        onAdd: edit,
        rows: [
          for (final (i, p) in projects.indexed)
            _ItemRow(
              key: ValueKey('project-$i'),
              title: p.title,
              subtitle: [
                if (p.techStack.isNotEmpty) p.techStack.join(', '),
                if (p.role.isNotEmpty) p.role,
              ].join(' · '),
              onEdit: () => edit(i),
              onDelete: () => cubit.removeProject(i),
            ),
        ],
      ),
    );
  }
}

class _ExperienceTab extends StatelessWidget {
  const _ExperienceTab();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<PortfolioEditCubit>();
    Future<void> edit([int? index]) async {
      final current = index == null
          ? null
          : cubit.state.draft.achievements[index];
      final item = await showExperienceSheet(context, initial: current);
      if (item != null) cubit.saveAchievement(item, index: index);
    }

    return BlocSelector<
      PortfolioEditCubit,
      PortfolioEditState,
      List<PortfolioAchievement>
    >(
      selector: (s) => s.draft.achievements,
      builder: (context, items) => _ListTab(
        emptyText: l10n.studentPortfolioEmptyExperience,
        addLabel: l10n.studentPortfolioAddExperience,
        limit: PortfolioLimits.achievements,
        onAdd: edit,
        rows: [
          for (final (i, a) in items.indexed)
            _ItemRow(
              key: ValueKey('experience-$i'),
              title: a.title,
              subtitle: a.detail,
              onEdit: () => edit(i),
              onDelete: () => cubit.removeAchievement(i),
            ),
        ],
      ),
    );
  }
}

class _SkillsTab extends StatefulWidget {
  const _SkillsTab();

  @override
  State<_SkillsTab> createState() => _SkillsTabState();
}

class _SkillsTabState extends State<_SkillsTab> {
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _add() {
    final l10n = AppLocalizations.of(context)!;
    context.read<PortfolioEditCubit>().addSkill(
      _input.text,
      defaultCategory: l10n.studentPortfolioSkillsDefaultGroup,
    );
    _input.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final cubit = context.read<PortfolioEditCubit>();
    return BlocSelector<
      PortfolioEditCubit,
      PortfolioEditState,
      List<PortfolioSkillGroup>
    >(
      selector: (s) => s.draft.skills,
      builder: (context, groups) => ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          if (groups.isEmpty)
            Text(
              l10n.studentPortfolioEmptySkills,
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
          for (final (g, group) in groups.indexed) ...[
            // Nhiều nhóm thì ghi tên nhóm cho dễ phân biệt
            if (groups.length > 1 && group.category.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(
                  top: AppSpacing.sm,
                  bottom: AppSpacing.xs,
                ),
                child: Text(
                  group.category,
                  style: tt.labelLarge?.copyWith(color: cs.onSurfaceVariant),
                ),
              ),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final (i, skill) in group.items.indexed)
                  InputChip(
                    label: Text(skill),
                    onDeleted: () => cubit.removeSkill(g, i),
                    deleteButtonTooltipMessage:
                        '${l10n.studentPortfolioItemDelete} $skill',
                  ),
              ],
            ),
          ],
          AppSpacing.vGap16,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  key: const Key('portfolio-skill-input'),
                  controller: _input,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _add(),
                  decoration: InputDecoration(
                    labelText: l10n.studentPortfolioAddSkill,
                    hintText: l10n.studentPortfolioSkillHint,
                  ),
                ),
              ),
              AppSpacing.hGap8,
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: TextButton(
                  key: const Key('portfolio-skill-add'),
                  onPressed: _add,
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  child: Text(l10n.studentPortfolioAdd),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
