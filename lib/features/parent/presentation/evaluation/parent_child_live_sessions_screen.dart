import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/parent/bloc/evaluation/parent_child_live_sessions_cubit.dart';
import 'package:study/features/parent/data/evaluation/parent_child_live_session_model.dart';
import 'package:study/features/parent/presentation/attendance/child_records_common.dart';
import 'package:study/features/parent/presentation/evaluation/parent_evaluation_labels.dart';
import 'package:study/features/parent/presentation/evaluation/parent_live_session_detail_screen.dart';
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';
import 'package:study/features/parent/presentation/widgets/parent_section.dart';
import 'package:study/features/parent/presentation/widgets/parent_status_row.dart';
import 'package:study/features/parent/presentation/widgets/parent_summary_block.dart';
import 'package:study/features/parent/presentation/widgets/parent_tab_hero.dart';
import 'package:study/features/parent/presentation/widgets/parent_theme.dart';
import 'package:study/features/parent/repository/evaluation/parent_child_sessions_repository.dart';
import 'package:study/features/student/data/live/student_live_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Buổi live của con (màn 26): phụ huynh chỉ xem, không vào phòng.
class ParentChildLiveSessionsScreen extends StatelessWidget {
  const ParentChildLiveSessionsScreen({
    super.key,
    this.childId,
    this.repository,
    this.recordingsRepository,
    this.clock = DateTime.now,
  });

  /// null = con đang chọn ở [ParentChildBar].
  final String? childId;
  final ParentChildSessionsRepository? repository;

  /// Bản ghi ở màn chi tiết buổi; null = lấy từ DI khi mở.
  final StudentLiveRepository? recordingsRepository;
  final DateTime Function() clock;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final repo = repository ?? ParentChildSessionsRepository.fromDi();
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.parentLiveTitle),
        bottom: const ParentChildBar(),
      ),
      body: ParentSingleChildBuilder(
        childId: childId,
        builder: (context, id) => BlocProvider(
          key: ValueKey(id),
          create: (_) =>
              ParentChildLiveSessionsCubit(repo, childId: id)..load(),
          child: _LiveView(
            childId: id,
            repository: repo,
            recordingsRepository: recordingsRepository,
            clock: clock,
          ),
        ),
      ),
    );
  }
}

class _LiveView extends StatelessWidget {
  const _LiveView({
    required this.childId,
    required this.repository,
    required this.recordingsRepository,
    required this.clock,
  });

  final String childId;
  final ParentChildSessionsRepository repository;
  final StudentLiveRepository? recordingsRepository;
  final DateTime Function() clock;

  void _openDetail(
    BuildContext context,
    ParentChildLiveSession session,
    String? evalId,
  ) {
    final cubit = context.read<ParentChildLiveSessionsCubit>();
    Navigator.of(context).push<void>(
      parentScopedRoute<void>(
        context,
        (_) => BlocBuilder<ParentChildLiveSessionsCubit, ParentChildLiveState>(
          bloc: cubit,
          builder: (_, state) => ParentLiveSessionDetailScreen(
            childId: childId,
            session: session,
            evaluationId: state.evaluationBySession[session.id] ?? evalId,
            repository: repository,
            recordingsRepository: recordingsRepository,
            loadingEvaluations: state.loadingEvaluations,
            evaluationFailed: state.evaluationFailure != null,
            onLoadEvaluations: state.evaluationHasMore
                ? cubit.loadMoreEvaluations
                : state.evaluationFailure != null
                ? cubit.load
                : null,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<ParentChildLiveSessionsCubit, ParentChildLiveState>(
      builder: (context, state) {
        final cubit = context.read<ParentChildLiveSessionsCubit>();
        final List<Widget> children;
        if (state.status == ParentChildLiveStatus.initial ||
            state.status == ParentChildLiveStatus.loading) {
          children = const [
            Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
              child: Center(child: CircularProgressIndicator()),
            ),
          ];
        } else if (state.status == ParentChildLiveStatus.failure) {
          children = [
            ChildRecordsError(
              message: parentEvalFailureText(l10n, state.failure!),
              onRetry: cubit.load,
            ),
          ];
        } else if (state.sessions.isEmpty) {
          children = [
            ChildRecordsEmpty(
              key: const Key('parent_live_empty'),
              icon: Icons.videocam_outlined,
              message: l10n.parentLiveEmpty,
            ),
          ];
        } else {
          children = _sections(context, state);
        }
        return RefreshIndicator(
          onRefresh: cubit.load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: AppSpacing.xl),
            children: [
              ...children,
              if (state.sessions.isNotEmpty &&
                  (state.loadingEvaluations ||
                      state.evaluationHasMore ||
                      state.evaluationFailure != null))
                Padding(
                  padding: AppSpacing.paddingMd,
                  child: Column(
                    children: [
                      Text(l10n.parentRecordingEvalSection),
                      if (state.loadingEvaluations)
                        const CircularProgressIndicator()
                      else
                        TextButton(
                          key: const Key('parent_live_load_evaluations'),
                          onPressed: state.evaluationHasMore
                              ? cubit.loadMoreEvaluations
                              : cubit.load,
                          child: Text(
                            state.evaluationFailure != null
                                ? l10n.tryAgainButton
                                : l10n.parentP4LoadMore,
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _sections(BuildContext context, ParentChildLiveState state) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<ParentChildLiveSessionsCubit>();
    final now = clock();
    final live = state.sessions
        .where((s) => s.status == ParentLiveStatus.live)
        .toList();
    // Sắp tới: gần nhất lên đầu (API trả mới nhất trước)
    final upcoming =
        state.sessions
            .where((s) => s.status == ParentLiveStatus.scheduled)
            .toList()
          ..sort((a, b) => (a.startTime ?? now).compareTo(b.startTime ?? now));
    final past = state.sessions
        .where(
          (s) =>
              s.status == ParentLiveStatus.ended ||
              s.status == ParentLiveStatus.cancelled,
        )
        .toList();
    final scope = parentSingleChildOf(context);
    Widget rows(List<ParentChildLiveSession> list) => ParentStatusRows(
      children: [
        for (final s in list)
          _LiveRow(
            key: Key('parent_live_row_${s.id}'),
            session: s,
            now: now,
            evaluationId: state.evaluationBySession[s.id],
            onOpen: () =>
                _openDetail(context, s, state.evaluationBySession[s.id]),
          ),
      ],
    );
    return [
      if (state.failure != null) ...[
        AppSpacing.vGap8,
        ChildRecordsStaleBanner(onRetry: cubit.load),
      ],
      ParentSummaryBlock(
        title: scope?.id == childId ? scope!.name : l10n.parentLiveTitle,
        subtitle: l10n.parentLiveSummarySubtitle(state.sessions.length),
        stats: [
          ParentSummaryStat(
            value: '${live.length}',
            label: l10n.parentLiveStatusLive,
            tone: live.isEmpty ? ParentTone.neutral : ParentTone.danger,
          ),
          ParentSummaryStat(
            value: '${upcoming.length}',
            label: l10n.parentLiveStatusUpcoming,
          ),
          ParentSummaryStat(
            value: '${past.where(_isEnded).length}',
            label: l10n.parentLiveStatusDone,
          ),
        ],
      ),
      if (live.isNotEmpty) ...[
        ParentSectionHeader(l10n.parentLiveSectionNow),
        rows(live),
      ],
      if (upcoming.isNotEmpty) ...[
        ParentSectionHeader(l10n.parentLiveSectionUpcoming),
        rows(upcoming),
      ],
      if (past.isNotEmpty) ...[
        ParentSectionHeader(l10n.parentLiveSectionEnded),
        rows(past),
      ],
      if (state.hasMore)
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Center(
            child: state.loadingMore
                ? const CircularProgressIndicator()
                : TextButton(
                    key: const Key('parent_live_load_more'),
                    onPressed: cubit.loadMore,
                    child: Text(l10n.parentEvalLoadMore),
                  ),
          ),
        ),
    ];
  }
}

bool _isEnded(ParentChildLiveSession s) => s.status == ParentLiveStatus.ended;

class _LiveRow extends StatelessWidget {
  const _LiveRow({
    super.key,
    required this.session,
    required this.now,
    required this.evaluationId,
    required this.onOpen,
  });

  final ParentChildLiveSession session;
  final DateTime now;
  final String? evaluationId;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final s = session;
    final start = s.startTime;
    final end = s.endTime;
    final hm = DateFormat('HH:mm');
    final sameDay =
        start != null &&
        start.year == now.year &&
        start.month == now.month &&
        start.day == now.day;
    final evalId = evaluationId;
    final (tone, label) = switch (s.status) {
      ParentLiveStatus.live => (ParentTone.danger, l10n.parentLiveStatusLive),
      ParentLiveStatus.scheduled => (
        ParentTone.info,
        l10n.parentLiveStatusUpcoming,
      ),
      ParentLiveStatus.cancelled => (
        ParentTone.neutral,
        l10n.parentLiveStatusCancelled,
      ),
      _ when evalId != null => (ParentTone.neutral, l10n.parentLiveViewEval),
      _ => (ParentTone.neutral, l10n.parentLiveStatusEnded),
    };
    final subtitle = [
      if (s.className != null) s.className!,
      if (s.status == ParentLiveStatus.ended && evalId != null)
        l10n.parentLiveHasEvaluation,
    ].join(' · ');
    final ended = s.status == ParentLiveStatus.ended;
    return ParentStatusRow(
      title: s.title.isEmpty ? l10n.parentLiveUntitled : s.title,
      subtitle: subtitle.isEmpty ? null : subtitle,
      tone: tone,
      trailingLabel: label,
      // Hôm nay: giờ bắt đầu/kết thúc; ngày khác: giờ + ngày
      leading: start == null
          ? null
          : ParentTimeCell(
              start: hm.format(start),
              end: sameDay
                  ? (end == null ? null : hm.format(end))
                  : parentEvalDay(start),
            ),
      // Có bản ghi: chip "Bản ghi" + "›" thay nhãn đuôi
      trailing: ended && s.hasRecording ? const _RecordingChip() : null,
      // Buổi đã kết thúc → màn chi tiết (bản ghi + phiếu đánh giá)
      onTap: ended ? onOpen : null,
    );
  }
}

class _RecordingChip extends StatelessWidget {
  const _RecordingChip();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Row(
      key: const Key('parent_live_recording_chip'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: cs.primaryContainer,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.play_arrow_rounded,
                size: 14,
                color: cs.onPrimaryContainer,
              ),
              const SizedBox(width: 2),
              Text(
                l10n.parentRecordingChip,
                style: tt.labelSmall?.copyWith(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: cs.onPrimaryContainer,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '›',
          style: tt.labelSmall?.copyWith(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            color: cs.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
