import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/contests/contest_result_cubit.dart';
import 'package:study/features/student/data/contests/contest_models.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

import 'open_contests.dart';
import 'widgets/contest_format.dart';
import 'widgets/contest_review_list.dart';
import 'widgets/contest_status_views.dart';

/// Kết quả của chính mình; cần [ContestResultCubit] trong context.
class StudentContestResultScreen extends StatelessWidget {
  const StudentContestResultScreen({super.key, required this.contest});

  final ContestSummary contest;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.studentContestResultTitle)),
      body: BlocBuilder<ContestResultCubit, ContestResultState>(
        builder: (context, state) {
          final result = state.result;
          final failure = state.failure;
          if (state.status == ContestResultStatus.failure && result == null) {
            return ContestErrorView(
              title: l10n.studentContestResultLoadFailed,
              failure: state.failure,
              onRetry: context.read<ContestResultCubit>().retry,
            );
          }
          if (result == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final body = RefreshIndicator(
            onRefresh: context.read<ContestResultCubit>().retry,
            child: _ResultBody(contest: contest, result: result),
          );
          // Refresh lỗi: giữ kết quả cũ, báo lỗi phía trên
          if (state.status != ContestResultStatus.failure || failure == null) {
            return body;
          }
          return Column(
            children: [
              ContestInlineError(
                failure: failure,
                onRetry: context.read<ContestResultCubit>().retry,
              ),
              Expanded(child: body),
            ],
          );
        },
      ),
    );
  }
}

class _ResultBody extends StatelessWidget {
  const _ResultBody({required this.contest, required this.result});

  final ContestSummary contest;
  final ContestMyResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final p = result.participation;
    final award = p?.award;
    final questions = result.questions;
    final availableAt = result.answersAvailableAt;
    return ListView(
      padding: AppSpacing.paddingLg,
      children: [
        Text(
          contest.title,
          style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        AppSpacing.vGap16,
        // 2 cột, chiều cao theo nội dung để không tràn khi chữ lớn
        _StatGrid(
          children: [
            _Stat(
              label: l10n.studentContestResultScore,
              value:
                  '${ContestFormat.score(l10n, p?.score)}/'
                  '${ContestFormat.score(l10n, p?.totalPoints)}',
            ),
            _Stat(
              label: l10n.studentContestResultPercent,
              value: ContestFormat.percent(l10n, p?.percentage),
            ),
            _Stat(
              label: l10n.studentContestResultTime,
              value: ContestFormat.seconds(p?.timeSpentSeconds),
            ),
            _Stat(
              key: const Key('contest_result_rank'),
              label: l10n.studentContestResultRank,
              value: p?.rank?.toString() ?? l10n.studentContestRankPending,
            ),
          ],
        ),
        if (p?.submittedAt != null) ...[
          AppSpacing.vGap8,
          Text(
            l10n.studentContestSubmittedAt(
              ContestFormat.dateTime(l10n, p!.submittedAt!),
            ),
            style: tt.bodySmall,
          ),
        ],
        AppSpacing.vGap16,
        if (award != null && award.hasAny)
          _AwardCard(contest: contest, award: award)
        else
          Text(
            contest.phase == ContestPhase.finalized
                ? l10n.studentContestNoAwardFinalized
                : l10n.studentContestAwardPending,
          ),
        AppSpacing.vGap16,
        OutlinedButton.icon(
          key: const Key('contest_result_leaderboard'),
          onPressed: () => openContestLeaderboard(context, contest),
          icon: const Icon(Icons.leaderboard_outlined),
          label: Text(l10n.studentContestViewLeaderboard),
        ),
        AppSpacing.vGap24,
        Text(
          l10n.studentContestReviewTitle,
          style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        AppSpacing.vGap8,
        if (questions == null)
          Text(
            availableAt != null
                ? l10n.studentContestAnswersAt(
                    ContestFormat.dateTime(l10n, availableAt),
                  )
                : l10n.studentContestAnswersPending,
          )
        else
          ContestReviewList(items: questions),
      ],
    );
  }
}

class _StatGrid extends StatelessWidget {
  const _StatGrid({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - AppSpacing.sm) / 2;
        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Container(
      padding: AppSpacing.paddingSm,
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: tt.labelSmall, textAlign: TextAlign.center),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _AwardCard extends StatelessWidget {
  const _AwardCard({required this.contest, required this.award});

  final ContestSummary contest;
  final ContestAward award;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final voucher = award.voucher;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: AppSpacing.paddingLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.studentContestAwardTitle,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            if (award.certificateNumber != null) ...[
              AppSpacing.vGap8,
              Text(
                l10n.studentContestAwardCertificate(award.certificateNumber!),
              ),
              TextButton.icon(
                key: const Key('contest_result_certificate'),
                onPressed: () => openContestCertificate(context, contest),
                icon: const Icon(Icons.workspace_premium_outlined),
                label: Text(l10n.studentContestViewCertificate),
              ),
            ],
            if (voucher != null) ...[
              AppSpacing.vGap8,
              Text(l10n.studentContestPrizeVoucher(voucher.name)),
              if (voucher.code != null)
                SelectableText(
                  l10n.studentContestAwardVoucherCode(voucher.code!),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
