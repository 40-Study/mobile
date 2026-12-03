import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/parent/bloc/evaluation/parent_session_evaluations_cubit.dart';
import 'package:study/features/parent/data/evaluation/parent_session_evaluation_models.dart';
import 'package:study/features/parent/presentation/attendance/child_records_common.dart';
import 'package:study/features/parent/presentation/evaluation/parent_evaluation_labels.dart';
import 'package:study/features/parent/presentation/evaluation/parent_session_evaluation_detail_screen.dart';
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';
import 'package:study/features/parent/presentation/widgets/parent_section.dart';
import 'package:study/features/parent/presentation/widgets/parent_status_row.dart';
import 'package:study/features/parent/presentation/widgets/parent_summary_block.dart';
import 'package:study/features/parent/presentation/widgets/parent_tab_hero.dart';
import 'package:study/features/parent/presentation/widgets/parent_theme.dart';
import 'package:study/features/parent/repository/evaluation/parent_child_sessions_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Đánh giá buổi học của con (màn 24): khối tóm tắt + dòng vạch theo rủi ro.
class ParentSessionEvaluationsScreen extends StatelessWidget {
  const ParentSessionEvaluationsScreen({
    super.key,
    this.childId,
    this.repository,
  });

  /// null = con đang chọn ở [ParentChildBar].
  final String? childId;

  /// Inject cho test; mặc định dựng từ Dio trong DI.
  final ParentChildSessionsRepository? repository;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final repo = repository ?? ParentChildSessionsRepository.fromDi();
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.parentEvalListTitle),
        bottom: const ParentChildBar(),
      ),
      body: ParentSingleChildBuilder(
        childId: childId,
        builder: (context, id) => BlocProvider(
          // Đổi con → cubit mới
          key: ValueKey(id),
          create: (_) =>
              ParentSessionEvaluationsCubit(repo, childId: id)..load(),
          child: _EvaluationsView(childId: id, repository: repo),
        ),
      ),
    );
  }
}

class _EvaluationsView extends StatefulWidget {
  const _EvaluationsView({required this.childId, required this.repository});

  final String childId;
  final ParentChildSessionsRepository repository;

  @override
  State<_EvaluationsView> createState() => _EvaluationsViewState();
}

class _EvaluationsViewState extends State<_EvaluationsView> {
  // Chặn bấm 2 lần push 2 màn
  bool _opening = false;

  Future<void> _open(ParentSessionEvaluation e) async {
    if (_opening) return;
    _opening = true;
    final cubit = context.read<ParentSessionEvaluationsCubit>();
    try {
      await Navigator.of(context).push<void>(
        parentScopedRoute<void>(
          context,
          (_) => ParentSessionEvaluationDetailScreen(
            childId: widget.childId,
            evaluationId: e.id,
            repository: widget.repository,
          ),
        ),
      );
      // GET chi tiết đã đánh dấu đã xem → bỏ chấm local
      if (!cubit.isClosed) cubit.evaluationViewed(e.id);
    } finally {
      _opening = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<
      ParentSessionEvaluationsCubit,
      ParentSessionEvaluationsState
    >(
      builder: (context, state) {
        final cubit = context.read<ParentSessionEvaluationsCubit>();
        final List<Widget> children;
        if (state.status == ParentSessionEvaluationsStatus.initial ||
            state.status == ParentSessionEvaluationsStatus.loading) {
          children = const [
            Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
              child: Center(child: CircularProgressIndicator()),
            ),
          ];
        } else if (state.status == ParentSessionEvaluationsStatus.failure) {
          children = [
            ChildRecordsError(
              message: parentEvalFailureText(l10n, state.failure!),
              onRetry: cubit.load,
            ),
          ];
        } else if (state.items.isEmpty) {
          children = [
            ChildRecordsEmpty(
              key: const Key('parent_eval_empty'),
              icon: Icons.insights_rounded,
              message: l10n.parentEvalEmpty,
            ),
          ];
        } else {
          children = [
            if (state.failure != null && !state.loadingMore) ...[
              AppSpacing.vGap8,
              ChildRecordsStaleBanner(onRetry: cubit.load),
            ],
            _Summary(childId: widget.childId, summary: state.summary),
            ParentSectionHeader(l10n.parentEvalRecent),
            ParentStatusRows(
              children: [
                for (final e in state.items)
                  _EvaluationRow(
                    key: Key('parent_eval_row_${e.id}'),
                    evaluation: e,
                    onTap: () => _open(e),
                  ),
              ],
            ),
            if (state.hasMore)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Center(
                  child: state.loadingMore
                      ? const CircularProgressIndicator()
                      : TextButton(
                          key: const Key('parent_eval_load_more'),
                          onPressed: cubit.loadMore,
                          child: Text(l10n.parentEvalLoadMore),
                        ),
                ),
              ),
          ];
        }
        return RefreshIndicator(
          onRefresh: cubit.load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: AppSpacing.xl),
            children: children,
          ),
        );
      },
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.childId, required this.summary});

  final String childId;
  final ParentEvalSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scope = parentSingleChildOf(context);
    final name = scope?.id == childId ? scope!.name : null;
    final avg = summary.avgOverallScore;
    return ParentSummaryBlock(
      title: name ?? l10n.parentEvalListTitle,
      subtitle: l10n.parentEvalTotal(summary.total),
      stats: [
        ParentSummaryStat(
          value: avg == null ? null : '${avg.round()}',
          label: l10n.parentEvalAverage,
        ),
        ParentSummaryStat(
          value: '${summary.needsAttentionCount}',
          label: l10n.parentEvalNeedsAttention,
          tone: summary.needsAttentionCount > 0
              ? ParentTone.danger
              : ParentTone.neutral,
        ),
        ParentSummaryStat(
          value: '${summary.unreadCount}',
          label: l10n.parentEvalUnread,
        ),
      ],
    );
  }
}

class _EvaluationRow extends StatelessWidget {
  const _EvaluationRow({
    super.key,
    required this.evaluation,
    required this.onTap,
  });

  final ParentSessionEvaluation evaluation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final e = evaluation;
    final tone = parentEvalRiskTone(e.risk);
    final title = [
      if (e.contextTitle != null) e.contextTitle!,
      if (e.sessionTitle.isNotEmpty) e.sessionTitle,
    ].join(' · ');
    return ParentStatusRow(
      title: title.isEmpty ? l10n.parentEvalUntitled : title,
      subtitle:
          '${parentEvalSourceLabel(l10n, e.source)} · '
          '${parentEvalDay(e.sessionEndedAt)}',
      tone: tone,
      // Chấm teal = phụ huynh chưa mở phiếu
      leading: e.isUnread
          ? Semantics(
              label: l10n.parentEvalUnread,
              child: ChildRecordsDot(color: cs.primary),
            )
          : null,
      onTap: onTap,
      trailing: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.3,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${e.overallScore}',
              style: tt.titleSmall?.copyWith(
                fontWeight: FontWeight.w900,
                color: cs.onSurface,
              ),
            ),
            Text(
              parentEvalRiskLabel(l10n, e.risk),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tt.labelSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: tone.textColor(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
