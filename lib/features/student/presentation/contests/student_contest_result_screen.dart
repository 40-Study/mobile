import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/contests/contest_result_cubit.dart';
import 'package:study/features/student/data/contests/contest_models.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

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
          final footer = _ResultFooter(contest: contest, result: result);
          // Refresh lỗi: giữ kết quả cũ, báo lỗi phía trên
          final inlineError =
              state.status == ContestResultStatus.failure && failure != null;
          return Column(
            children: [
              if (inlineError)
                ContestInlineError(
                  failure: failure,
                  onRetry: context.read<ContestResultCubit>().retry,
                ),
              Expanded(child: body),
              footer,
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
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final p = result.participation;
    final award = p?.award;
    final questions = result.questions;
    final availableAt = result.answersAvailableAt;
    final score = p?.score;
    final total = p?.totalPoints;
    // Vòng chỉ vẽ tỉ lệ server trả, không tự chấm
    final ratio = (p?.percentage ?? 0) / 100;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      children: [
        Center(
          child: Stack(
            alignment: Alignment.center,
            children: [
              ScoreRing(
                value: ratio,
                size: 128,
                stroke: 12,
                color: cs.primary,
                label: (_) => '',
              ),
              SizedBox(
                width: 96,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '${ContestFormat.score(l10n, score)}/'
                        '${ContestFormat.score(l10n, total)}',
                        style: tt.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    Text(
                      l10n.studentContestResultScore,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tt.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        AppSpacing.vGap16,
        // Dải Tỉ lệ – Thời gian – Hạng thay lưới 2×2
        AppStatStrip(
          stats: [
            AppStat(
              label: l10n.studentContestResultPercent,
              value: ContestFormat.percent(l10n, p?.percentage),
            ),
            AppStat(
              label: l10n.studentContestResultTime,
              value: ContestFormat.seconds(p?.timeSpentSeconds),
            ),
            AppStat(
              label: l10n.studentContestResultRank,
              value: p?.rank?.toString() ?? l10n.studentContestRankPending,
            ),
          ],
        ),
        AppSpacing.vGap16,
        Text(
          contest.title,
          textAlign: TextAlign.center,
          style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w900),
        ),
        if (p?.submittedAt != null) ...[
          AppSpacing.vGap4,
          Text(
            l10n.studentContestSubmittedAt(
              ContestFormat.dateTime(l10n, p!.submittedAt!),
            ),
            textAlign: TextAlign.center,
            style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        ],
        AppSpacing.vGap16,
        if (award != null && award.hasAny)
          _AwardBox(award: award)
        else
          _Note(
            icon: Icons.schedule_rounded,
            text: contest.phase == ContestPhase.finalized
                ? l10n.studentContestNoAwardFinalized
                : l10n.studentContestAwardPending,
          ),
        AppSpacing.vGap24,
        Text(
          l10n.studentContestReviewTitle,
          style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        AppSpacing.vGap8,
        if (questions == null)
          Text(
            availableAt != null
                ? l10n.studentContestAnswersAt(
                    ContestFormat.dateTime(l10n, availableAt),
                  )
                : l10n.studentContestAnswersPending,
            style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
          )
        else
          ContestReviewList(items: questions),
      ],
    );
  }
}

/// Đáy: Bảng xếp hạng + Xem chứng nhận (không có "Làm lại" vì chỉ nộp 1 lần).
class _ResultFooter extends StatelessWidget {
  const _ResultFooter({required this.contest, required this.result});

  final ContestSummary contest;
  final ContestMyResult? result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final hasCertificate =
        result?.participation?.award?.certificateNumber != null;
    final leaderboard = AppButton(
      key: const Key('contest_result_leaderboard'),
      label: l10n.studentContestViewLeaderboard,
      icon: Icons.leaderboard_outlined,
      variant: AppButtonVariant.secondary,
      onPressed: () => openContestLeaderboard(context, contest),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(top: BorderSide(color: cs.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (hasCertificate) ...[
                AppButton(
                  key: const Key('contest_result_certificate'),
                  label: l10n.studentContestViewCertificate,
                  icon: Icons.workspace_premium_outlined,
                  onPressed: () => openContestCertificate(context, contest),
                ),
                AppSpacing.vGap8,
              ],
              leaderboard,
            ],
          ),
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: AppSpacing.paddingMd,
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        borderRadius: AppRadius.borderMd,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: AppIconSize.md, color: cs.onSurfaceVariant),
          AppSpacing.hGap8,
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

/// Giải thưởng gom 1 hộp: chứng nhận + phiếu giảm giá kèm mã.
class _AwardBox extends StatelessWidget {
  const _AwardBox({required this.award});

  final ContestAward award;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = context.tokens;
    final tt = Theme.of(context).textTheme;
    final voucher = award.voucher;
    return Container(
      padding: AppSpacing.paddingLg,
      decoration: BoxDecoration(
        color: t.streakContainer,
        borderRadius: AppRadius.borderLg,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.military_tech_rounded, color: t.streak),
          AppSpacing.hGap12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.studentContestAwardTitle,
                  style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                if (award.certificateNumber != null) ...[
                  AppSpacing.vGap4,
                  Text(
                    l10n.studentContestAwardCertificate(
                      award.certificateNumber!,
                    ),
                  ),
                ],
                if (voucher != null) ...[
                  AppSpacing.vGap4,
                  Text(l10n.studentContestPrizeVoucher(voucher.name)),
                  if (voucher.code != null)
                    SelectableText(
                      l10n.studentContestAwardVoucherCode(voucher.code!),
                      style: tt.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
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
