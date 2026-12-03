import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/bloc/portfolio/portfolio_cubit.dart';
import 'package:study/features/student/data/portfolio/portfolio_models.dart';
import 'package:study/features/student/data/portfolio/portfolio_repository.dart';
import 'package:study/features/student/presentation/portfolio/portfolio_edit_screen.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';
import 'package:study/utils/network_failure_text.dart';

/// Portfolio thật của học viên (GET /portfolio/me); sửa ở màn riêng.
class PortfolioScreen extends StatelessWidget {
  const PortfolioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PortfolioCubit(diContainer<PortfolioRepository>())..load(),
      child: const _PortfolioView(),
    );
  }
}

class _PortfolioView extends StatelessWidget {
  const _PortfolioView();

  Future<void> _openEditor(BuildContext context, PortfolioMe me) async {
    final cubit = context.read<PortfolioCubit>();
    final saved = await Navigator.of(context).push<PortfolioDocument>(
      MaterialPageRoute(
        builder: (_) =>
            PortfolioEditScreen(initial: me.draft, aiEnabled: me.aiConfigured),
      ),
    );
    if (saved != null) cubit.replaceDocument(saved);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return BlocBuilder<PortfolioCubit, PortfolioState>(
      builder: (context, state) {
        final me = state.me;
        final doc = me?.portfolio;
        return Scaffold(
          backgroundColor: cs.surface,
          appBar: AppBar(
            title: Text(l10n.portfolio),
            actions: [
              if (me != null && doc != null)
                IconButton(
                  key: const Key('portfolio-edit'),
                  tooltip: l10n.studentPortfolioEdit,
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _openEditor(context, me),
                ),
            ],
          ),
          body: switch ((me, state.status)) {
            (null, PortfolioStatus.failure) => _Centered(
              child: AppStateView(
                icon: Icons.cloud_off_rounded,
                title: switch (state.failure) {
                  final NetworkFailure f => networkFailureText(l10n, f),
                  _ => l10n.studentPortfolioLoadFailed,
                },
                actionLabel: l10n.tryAgainButton,
                onAction: context.read<PortfolioCubit>().load,
                isError: true,
              ),
            ),
            (null, _) => const Center(
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            (final me?, _) when me.portfolio == null => _Centered(
              child: AppStateView(
                icon: Icons.badge_outlined,
                title: l10n.studentPortfolioEmptyTitle,
                message: l10n.studentPortfolioEmptyMessage,
                actionLabel: l10n.studentPortfolioCreate,
                onAction: () => _openEditor(context, me),
              ),
            ),
            (final me?, _) => RefreshIndicator(
              onRefresh: context.read<PortfolioCubit>().load,
              child: _PortfolioBody(
                document: me.portfolio!,
                updatedAt: me.updatedAt,
              ),
            ),
          },
        );
      },
    );
  }
}

class _PortfolioBody extends StatelessWidget {
  const _PortfolioBody({required this.document, this.updatedAt});

  final PortfolioDocument document;
  final DateTime? updatedAt;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final doc = document;
    final contact = doc.contact;
    final updated = updatedAt;
    Widget rows(List<Widget> items) => Column(
      children: [
        for (final (i, item) in items.indexed) ...[
          if (i > 0) const Divider(height: 1),
          item,
        ],
      ],
    );
    const rowPadding = EdgeInsets.symmetric(vertical: AppSpacing.md);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.xxl,
      ),
      children: [
        Text(contact.fullName, style: tt.headlineSmall),
        if (doc.headline.isNotEmpty) ...[
          AppSpacing.vGap4,
          Text(doc.headline, style: tt.titleMedium),
        ],
        if (updated != null) ...[
          AppSpacing.vGap4,
          Text(
            l10n.studentPortfolioUpdatedAt(
              DateFormat('dd/MM/yyyy').format(updated.toLocal()),
            ),
            style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        ],
        if (doc.summary.isNotEmpty) ...[
          AppSpacing.vGap16,
          AppSectionTitle(l10n.studentPortfolioSectionSummary),
          Text(doc.summary, style: tt.bodyMedium?.copyWith(height: 1.5)),
        ],
        if (contact.email.isNotEmpty || contact.links.isNotEmpty) ...[
          AppSpacing.vGap16,
          AppSectionTitle(l10n.studentPortfolioSectionContact),
          for (final line in [
            if (contact.email.isNotEmpty) contact.email,
            ...contact.links,
          ])
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: SelectableText(line, style: tt.bodyMedium),
            ),
        ],
        if (doc.allSkills.isNotEmpty) ...[
          AppSpacing.vGap16,
          AppSectionTitle(l10n.studentPortfolioSectionSkills),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final skill in doc.allSkills) Chip(label: Text(skill)),
            ],
          ),
        ],
        if (doc.projects.isNotEmpty) ...[
          AppSpacing.vGap16,
          AppSectionTitle(l10n.studentPortfolioSectionProjects),
          rows([
            for (final p in doc.projects)
              AppListRow(
                padding: rowPadding,
                title: p.title,
                subtitle: [
                  if (p.role.isNotEmpty) p.role,
                  if (p.techStack.isNotEmpty) p.techStack.join(', '),
                ].join(' · '),
              ),
          ]),
        ],
        if (doc.achievements.isNotEmpty) ...[
          AppSpacing.vGap16,
          AppSectionTitle(l10n.studentPortfolioSectionExperience),
          rows([
            for (final a in doc.achievements)
              AppListRow(
                padding: rowPadding,
                title: a.title,
                subtitle: a.detail,
              ),
          ]),
        ],
        if (doc.courses.isNotEmpty) ...[
          AppSpacing.vGap16,
          AppSectionTitle(l10n.studentPortfolioSectionCourses),
          rows([
            for (final c in doc.courses)
              AppListRow(
                padding: rowPadding,
                title: c.title,
                trailing: Text(
                  '${c.progress}%',
                  style: tt.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
          ]),
        ],
        if (doc.certificates.isNotEmpty) ...[
          AppSpacing.vGap16,
          AppSectionTitle(l10n.studentPortfolioSectionCertificates),
          rows([
            for (final c in doc.certificates)
              AppListRow(padding: rowPadding, title: c.title),
          ]),
        ],
      ],
    );
  }
}

/// Trạng thái trống/lỗi vẫn cuộn được khi chữ to.
class _Centered extends StatelessWidget {
  const _Centered({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight),
        child: Center(child: child),
      ),
    ),
  );
}
