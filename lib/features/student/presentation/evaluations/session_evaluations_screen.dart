import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/student/bloc/evaluations/session_evaluations_cubit.dart';
import 'package:study/features/student/data/evaluations/session_evaluation_models.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

import 'open_session_evaluations.dart';
import 'widgets/session_evaluation_labels.dart';

/// Danh sách đánh giá AI sau mỗi buổi video/livestream của học viên.
class SessionEvaluationsScreen extends StatelessWidget {
  const SessionEvaluationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.studentEvalTitle)),
      body: BlocBuilder<SessionEvaluationsCubit, SessionEvaluationsState>(
        builder: (context, state) {
          final cubit = context.read<SessionEvaluationsCubit>();
          final loading =
              state.items.isEmpty &&
              (state.status == SessionEvaluationsStatus.initial ||
                  state.status == SessionEvaluationsStatus.loading);
          if (loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.failure case final failure?) {
            return AppStateView(
              icon: Icons.cloud_off_rounded,
              isError: true,
              title: sessionEvaluationFailureText(l10n, failure),
              actionLabel: l10n.tryAgainButton,
              onAction: cubit.load,
            );
          }
          return RefreshIndicator(
            onRefresh: cubit.load,
            child: state.items.isEmpty
                ? LayoutBuilder(
                    builder: (context, c) => SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: c.maxHeight),
                        child: AppStateView(
                          icon: Icons.trending_up_rounded,
                          title: l10n.studentEvalEmptyTitle,
                          message: l10n.studentEvalEmptyMessage,
                        ),
                      ),
                    ),
                  )
                : _List(state: state),
          );
        },
      ),
    );
  }
}

class _List extends StatelessWidget {
  const _List({required this.state});

  final SessionEvaluationsState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final cubit = context.read<SessionEvaluationsCubit>();
    final avg = state.avgOverallScore;
    final footer = state.hasMore || state.moreFailure != null;
    return NotificationListener<ScrollNotification>(
      // Tải trang sau khi gần cuối list
      onNotification: (n) {
        if (n.metrics.extentAfter < 300 && state.moreFailure == null) {
          cubit.loadMore();
        }
        return false;
      },
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        itemCount: state.items.length + 1 + (footer ? 1 : 0),
        separatorBuilder: (_, i) => i == 0
            ? const SizedBox.shrink()
            : Divider(
                height: 1,
                indent: AppSpacing.lg,
                endIndent: AppSpacing.lg,
                color: cs.outlineVariant,
              ),
        itemBuilder: (context, i) {
          if (i == 0) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: AppStatStrip(
                stats: [
                  AppStat(
                    value: avg == null
                        ? '—'
                        : NumberFormat.decimalPatternDigits(
                            locale: l10n.localeName,
                            decimalDigits: avg == avg.roundToDouble() ? 0 : 1,
                          ).format(avg),
                    label: l10n.studentEvalAvgScore,
                  ),
                  AppStat(
                    value: '${state.summaryTotal}',
                    label: l10n.studentEvalCount,
                  ),
                ],
              ),
            );
          }
          final index = i - 1;
          if (index >= state.items.length) {
            if (state.moreFailure != null) {
              return Center(
                child: TextButton(
                  onPressed: cubit.loadMore,
                  child: Text(l10n.tryAgainButton),
                ),
              );
            }
            return const Padding(
              padding: AppSpacing.paddingLg,
              child: Center(child: CircularProgressIndicator()),
            );
          }
          return SessionEvaluationRow(item: state.items[index]);
        },
      ),
    );
  }
}

/// Dòng phẳng: ngày cột trái, tiêu đề + loại, điểm + mức bên phải.
class SessionEvaluationRow extends StatelessWidget {
  const SessionEvaluationRow({super.key, required this.item});

  final SessionEvaluationItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final day = DateFormat('dd/MM', l10n.localeName).format(item.startedAt);
    final weekday = DateFormat.E(l10n.localeName).format(item.startedAt);
    return AppListRow(
      onTap: () => openSessionEvaluationDetail(context, item.id),
      leading: SizedBox(
        width: AppSpacing.section - AppSpacing.md,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              day,
              style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            Text(
              weekday,
              style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
        ),
      ),
      title: item.displayTitle,
      subtitle: sessionEvaluationKindLabel(l10n, item),
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${item.overallScore}',
            style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w900),
          ),
          SessionEvaluationBandChip(item.band),
        ],
      ),
    );
  }
}
