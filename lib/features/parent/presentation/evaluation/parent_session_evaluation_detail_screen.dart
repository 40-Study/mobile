import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/parent/bloc/evaluation/parent_session_evaluation_detail_cubit.dart';
import 'package:study/features/parent/data/evaluation/parent_session_evaluation_models.dart';
import 'package:study/features/parent/presentation/attendance/child_records_common.dart';
import 'package:study/features/parent/presentation/evaluation/parent_evaluation_labels.dart';
import 'package:study/features/parent/presentation/widgets/parent_section.dart';
import 'package:study/features/parent/presentation/widgets/parent_summary_block.dart';
import 'package:study/features/parent/presentation/widgets/parent_tab_hero.dart';
import 'package:study/features/parent/repository/evaluation/parent_child_sessions_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Chi tiết đánh giá buổi của con (màn 25): điểm, thành phần, nhận xét AI,
/// chỉ số, lời nhắn phụ huynh, tạo lại đánh giá.
class ParentSessionEvaluationDetailScreen extends StatelessWidget {
  const ParentSessionEvaluationDetailScreen({
    super.key,
    required this.childId,
    required this.evaluationId,
    this.repository,
  });

  final String childId;
  final String evaluationId;

  /// Inject cho test; mặc định dựng từ Dio trong DI.
  final ParentChildSessionsRepository? repository;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocProvider(
      create: (_) => ParentSessionEvaluationDetailCubit(
        repository ?? ParentChildSessionsRepository.fromDi(),
        childId: childId,
        evaluationId: evaluationId,
      )..load(),
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.parentEvalDetailTitle)),
        body: const _DetailBody(),
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<
      ParentSessionEvaluationDetailCubit,
      ParentEvalDetailState
    >(
      listenWhen: (a, b) =>
          a.regenerateSucceeded != b.regenerateSucceeded ||
          (b.regenerateFailure != null &&
              a.regenerateFailure != b.regenerateFailure),
      listener: (context, state) {
        final failure = state.regenerateFailure;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                failure == null
                    ? l10n.parentEvalRegenerated
                    : parentEvalFailureText(l10n, failure),
              ),
            ),
          );
      },
      builder: (context, state) {
        final cubit = context.read<ParentSessionEvaluationDetailCubit>();
        final detail = state.detail;
        if (detail == null) {
          if (state.status == ParentEvalDetailStatus.failure) {
            return ChildRecordsError(
              message: parentEvalFailureText(l10n, state.failure!),
              onRetry: cubit.load,
            );
          }
          return const Center(child: CircularProgressIndicator());
        }
        return RefreshIndicator(
          onRefresh: cubit.load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: AppSpacing.xl),
            children: [
              if (state.failure != null)
                ChildRecordsStaleBanner(onRetry: cubit.load),
              _Summary(detail: detail),
              _Components(evaluation: detail.evaluation),
              _Comment(detail: detail),
              _Metrics(detail: detail),
              _NoteField(
                // Phiếu mới (tạo lại) → field nhận lại ghi chú từ server
                key: ValueKey(detail.evaluation.parentNoteAt),
                evaluation: detail.evaluation,
                status: state.noteStatus,
                failureText: state.noteFailure == null
                    ? null
                    : parentEvalFailureText(l10n, state.noteFailure!),
                onSave: cubit.saveNote,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  kParentSectionHPadding,
                  AppSpacing.sm,
                  kParentSectionHPadding,
                  0,
                ),
                child: AppButton(
                  key: const Key('parent_eval_regenerate'),
                  label: state.regenerateLimited
                      ? l10n.parentEvalRegenerateLimitedButton
                      : l10n.parentEvalRegenerate,
                  icon: state.regenerateLimited ? null : Icons.replay_rounded,
                  variant: AppButtonVariant.secondary,
                  loading: state.regenerating,
                  onPressed: state.regenerating || state.regenerateLimited
                      ? null
                      : cubit.regenerate,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.detail});

  final ParentSessionEvaluationDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final e = detail.evaluation;
    final title = [
      if (e.contextTitle != null) e.contextTitle!,
      if (e.sessionTitle.isNotEmpty) e.sessionTitle,
    ].join(' · ');
    final minutes = (e.activeSeconds / 60).round();
    final total = (e.durationSeconds / 60).round();
    return ParentSummaryBlock(
      title: title.isEmpty ? l10n.parentEvalUntitled : title,
      subtitle: [
        [
          parentEvalSourceLabel(l10n, e.source),
          parentEvalDay(e.sessionEndedAt),
        ].join(' '),
        if (e.studentName != null) e.studentName!,
      ].join(' · '),
      stats: [
        ParentSummaryStat(
          value: '${e.overallScore}',
          label: l10n.parentEvalOverall,
        ),
        ParentSummaryStat(
          value: parentEvalRiskShort(l10n, e.risk),
          label: l10n.parentEvalRisk,
          tone: parentEvalRiskTone(e.risk),
        ),
        ParentSummaryStat(
          value: total > 0 ? '$minutes/$total' : null,
          label: l10n.parentEvalMinutes,
        ),
      ],
    );
  }
}

/// 4 điểm thành phần dạng thanh mảnh; thiếu dữ liệu → "—".
class _Components extends StatelessWidget {
  const _Components({required this.evaluation});

  final ParentSessionEvaluation evaluation;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final e = evaluation;
    return ParentSection(
      title: l10n.parentEvalComponents,
      children: [
        _ScoreBar(label: l10n.parentEvalFocus, value: e.focusScore),
        _ScoreBar(label: l10n.parentEvalEngagement, value: e.engagementScore),
        _ScoreBar(
          label: l10n.parentEvalComprehension,
          value: e.comprehensionScore,
          hidden: e.gradesHidden,
        ),
        _ScoreBar(label: l10n.parentEvalDiscipline, value: e.disciplineScore),
      ],
    );
  }
}

class _ScoreBar extends StatelessWidget {
  const _ScoreBar({required this.label, this.value, this.hidden = false});

  final String label;
  final int? value;

  /// Con tắt quyền xem điểm → "Ẩn" thay vì "—".
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final v = value;
    final text = v == null ? (hidden ? l10n.parentEvalHidden : '—') : '$v';
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs + 2),
        child: Row(
          children: [
            Expanded(
              flex: 4,
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: tt.bodySmall?.copyWith(color: cs.onSurface),
              ),
            ),
            AppSpacing.hGap8,
            Expanded(
              flex: 5,
              child: ExcludeSemantics(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  child: LinearProgressIndicator(
                    value: (v ?? 0) / 100,
                    minHeight: 6,
                    color: cs.primary,
                    backgroundColor: cs.surfaceContainerHighest,
                  ),
                ),
              ),
            ),
            AppSpacing.hGap8,
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 32),
              child: Text(
                text,
                textAlign: TextAlign.end,
                style: tt.labelLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Comment extends StatelessWidget {
  const _Comment({required this.detail});

  final ParentSessionEvaluationDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final e = detail.evaluation;
    final actions = detail.parentActionItems;
    if (e.headline == null && e.summary == null && actions.isEmpty) {
      return const SizedBox.shrink();
    }
    return ParentSection(
      title: l10n.parentEvalComment,
      children: [
        if (e.headline != null)
          Text(
            e.headline!,
            style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
        if (e.summary != null) ...[
          AppSpacing.vGap4,
          Text(e.summary!, style: tt.bodyMedium?.copyWith(height: 1.5)),
        ],
        if (actions.isNotEmpty) ...[
          AppSpacing.vGap12,
          Text(
            l10n.parentEvalParentActions,
            style: tt.labelLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          for (final a in actions)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text('• $a', style: tt.bodyMedium),
            ),
        ],
      ],
    );
  }
}

/// Chỉ số hành vi theo loại buổi (live: trễ/sớm, chat; video: tua, dừng).
class _Metrics extends StatelessWidget {
  const _Metrics({required this.detail});

  final ParentSessionEvaluationDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final m = detail.metrics;
    final live = detail.evaluation.source == ParentEvalSource.live;
    final rows = live
        ? [
            (
              l10n.parentEvalLateEarly,
              l10n.parentEvalLateEarlyValue(
                m.joinedLateMinutes,
                m.leftEarlyMinutes,
              ),
            ),
            (l10n.parentEvalChatMessages, '${m.chatMessagesCount}'),
          ]
        : [
            (l10n.parentEvalRewinds, '${m.rewindCount}'),
            (l10n.parentEvalPauses, '${m.pauseCount}'),
            (l10n.parentEvalTabSwitches, '${m.tabSwitches}'),
          ];
    return ParentSection(
      title: l10n.parentEvalMetrics,
      children: [
        for (final (label, value) in rows) _Kv(label: label, value: value),
      ],
    );
  }
}

class _Kv extends StatelessWidget {
  const _Kv({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs + 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                label,
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
            ),
            AppSpacing.hGap8,
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lời nhắn phụ huynh: lưu khi rời ô (backend gửi thông báo cho con).
class _NoteField extends StatefulWidget {
  const _NoteField({
    super.key,
    required this.evaluation,
    required this.status,
    required this.failureText,
    required this.onSave,
  });

  final ParentSessionEvaluation evaluation;
  final ParentEvalNoteStatus status;
  final String? failureText;
  final Future<void> Function(String note) onSave;

  @override
  State<_NoteField> createState() => _NoteFieldState();
}

class _NoteFieldState extends State<_NoteField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.evaluation.parentNote ?? '',
  );
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    if (!_focus.hasFocus) widget.onSave(_controller.text);
  }

  @override
  void dispose() {
    // Rời màn khi còn focus → vẫn gửi lời nhắn
    if (_focus.hasFocus) widget.onSave(_controller.text);
    _focus
      ..removeListener(_onFocusChanged)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final savedAt = widget.evaluation.parentNoteAt;
    final helper = switch (widget.status) {
      ParentEvalNoteStatus.saving => l10n.parentEvalNoteSaving,
      _ when savedAt != null && widget.evaluation.parentNote != null =>
        l10n.parentEvalNoteSavedAt(parentEvalDayTime(savedAt)),
      _ => l10n.parentEvalNoteHint,
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        kParentSectionHPadding,
        AppSpacing.md,
        kParentSectionHPadding,
        AppSpacing.sm,
      ),
      child: TextField(
        key: const Key('parent_eval_note'),
        controller: _controller,
        focusNode: _focus,
        minLines: 2,
        maxLines: 5,
        maxLength: kParentEvalNoteMaxLength,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _focus.unfocus(),
        onTapOutside: (_) => _focus.unfocus(),
        decoration: InputDecoration(
          labelText: l10n.parentEvalNoteLabel,
          hintText: l10n.parentEvalNotePlaceholder,
          helperText: helper,
          errorText: widget.status == ParentEvalNoteStatus.failure
              ? widget.failureText
              : null,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
