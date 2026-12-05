import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/data/evaluation/parent_child_live_session_model.dart';
import 'package:study/features/parent/presentation/attendance/child_records_common.dart';
import 'package:study/features/parent/presentation/children/widgets/parent_flat_section.dart';
import 'package:study/features/parent/presentation/evaluation/parent_session_evaluation_detail_screen.dart';
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';
import 'package:study/features/parent/repository/evaluation/parent_child_sessions_repository.dart';
import 'package:study/features/student/bloc/live/student_live_recordings_cubit.dart';
import 'package:study/features/student/data/live/student_live_models.dart';
import 'package:study/features/student/data/live/student_live_repository.dart';
import 'package:study/features/student/presentation/live/widgets/live_recordings_section.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Chi tiết buổi live đã kết thúc của con: thông tin buổi, bản ghi (dùng chung
/// cubit + trình phát với học viên), phiếu đánh giá. Chỉ xem, không vào phòng.
class ParentLiveSessionDetailScreen extends StatelessWidget {
  const ParentLiveSessionDetailScreen({
    super.key,
    required this.childId,
    required this.session,
    this.evaluationId,
    this.repository,
    this.recordingsRepository,
    this.onLoadEvaluations,
    this.loadingEvaluations = false,
    this.evaluationFailed = false,
  });

  final Future<void> Function()? onLoadEvaluations;
  final bool loadingEvaluations;
  final bool evaluationFailed;
  final String childId;
  final ParentChildLiveSession session;

  /// Phiếu đánh giá live của buổi (nếu có) → dòng mở màn 25.
  final String? evaluationId;
  final ParentChildSessionsRepository? repository;

  /// Inject cho test; mặc định lấy repository live của DI.
  final StudentLiveRepository? recordingsRepository;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocProvider(
      create: (_) => StudentLiveRecordingsCubit(
        recordingsRepository ?? diContainer<StudentLiveRepository>(),
      )..load(session.id),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            session.title.isEmpty ? l10n.parentLiveUntitled : session.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        body: _DetailBody(
          childId: childId,
          session: session,
          evaluationId: evaluationId,
          repository: repository,
          onLoadEvaluations: onLoadEvaluations,
          loadingEvaluations: loadingEvaluations,
          evaluationFailed: evaluationFailed,
        ),
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({
    required this.childId,
    required this.session,
    required this.evaluationId,
    required this.repository,
    required this.onLoadEvaluations,
    required this.loadingEvaluations,
    required this.evaluationFailed,
  });

  final Future<void> Function()? onLoadEvaluations;
  final bool loadingEvaluations;
  final bool evaluationFailed;
  final String childId;
  final ParentChildLiveSession session;
  final String? evaluationId;
  final ParentChildSessionsRepository? repository;

  void _openEvaluation(BuildContext context, String evalId) {
    Navigator.of(context).push<void>(
      parentScopedRoute<void>(
        context,
        (_) => ParentSessionEvaluationDetailScreen(
          childId: childId,
          evaluationId: evalId,
          repository: repository,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final evalId = evaluationId;
    final time = parentRecordingSessionTime(
      l10n.localeName,
      session.startTime,
      session.endTime,
    );
    return RefreshIndicator(
      onRefresh: context.read<StudentLiveRecordingsCubit>().retry,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        children: [
          AppSpacing.vGap8,
          if (session.className != null)
            ParentKeyValueRow(
              label: l10n.parentRecordingInfoClass,
              value: session.className!,
            ),
          if (time != null)
            ParentKeyValueRow(label: l10n.parentRecordingInfoTime, value: time),
          const _RecordingsSection(),
          if (evalId == null &&
              (onLoadEvaluations != null || loadingEvaluations))
            ParentFlatSection(
              title: l10n.parentRecordingEvalSection,
              children: [
                if (loadingEvaluations)
                  const Center(child: CircularProgressIndicator())
                else
                  TextButton(
                    key: const Key('parent_recording_load_evaluations'),
                    onPressed: onLoadEvaluations,
                    child: Text(
                      evaluationFailed
                          ? l10n.tryAgainButton
                          : l10n.parentP4LoadMore,
                    ),
                  ),
              ],
            ),
          if (evalId != null)
            ParentFlatSection(
              title: l10n.parentRecordingEvalSection,
              children: [
                AppListRow(
                  key: const Key('parent_recording_eval_row'),
                  leading: const AppIconBadge(Icons.description_outlined),
                  title: l10n.parentRecordingEvalRow,
                  subtitle: l10n.parentRecordingEvalSub,
                  onTap: () => _openEvaluation(context, evalId),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _RecordingsSection extends StatelessWidget {
  const _RecordingsSection();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return BlocBuilder<StudentLiveRecordingsCubit, StudentLiveRecordingsState>(
      builder: (context, state) {
        final cubit = context.read<StudentLiveRecordingsCubit>();
        final failure = state.failure;
        // 403: con bị mời ra khỏi buổi / không còn trong lớp → không thử lại
        if (state.status == StudentLiveRecordingsStatus.failure &&
            failure is ServerFailure &&
            failure.statusCode == 403) {
          return _ForbiddenNote(childName: parentSingleChildOf(context)?.name);
        }
        final rows = switch (state.status) {
          StudentLiveRecordingsStatus.initial ||
          StudentLiveRecordingsStatus.loading => const <Widget>[
            Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Center(child: CircularProgressIndicator()),
            ),
          ],
          StudentLiveRecordingsStatus.failure => <Widget>[
            ChildRecordsError(
              key: const Key('parent_recordings_failed'),
              message: l10n.parentRecordingLoadFailed,
              onRetry: cubit.retry,
            ),
          ],
          StudentLiveRecordingsStatus.success when state.recordings.isEmpty =>
            <Widget>[
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                child: Text(
                  l10n.parentRecordingEmpty,
                  key: const Key('parent_recordings_empty'),
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                ),
              ),
            ],
          StudentLiveRecordingsStatus.success => _rows(
            context,
            state.recordings,
          ),
        };
        return ParentFlatSection(
          title: l10n.parentRecordingSection,
          children: rows,
        );
      },
    );
  }

  List<Widget> _rows(BuildContext context, List<StudentLiveRecording> list) {
    final l10n = AppLocalizations.of(context)!;
    // Nhiều phần: Phần 1, 2… theo thứ tự GV nhập, rồi theo giờ bắt đầu
    final sorted = [...list]..sort(_byPartThenStart);
    final multi = sorted.length > 1;
    return [
      for (var i = 0; i < sorted.length; i++)
        _RecordingRow(
          recording: sorted[i],
          title: multi
              ? l10n.parentRecordingPart(sorted[i].part ?? i + 1)
              : l10n.parentRecordingItem,
        ),
    ];
  }
}

int _byPartThenStart(StudentLiveRecording a, StudentLiveRecording b) {
  final byPart = (a.part ?? 1 << 30).compareTo(b.part ?? 1 << 30);
  if (byPart != 0) return byPart;
  final sa = a.startedAt, sb = b.startedAt;
  if (sa == null || sb == null) return 0;
  return sa.compareTo(sb);
}

class _RecordingRow extends StatelessWidget {
  const _RecordingRow({required this.recording, required this.title});

  final StudentLiveRecording recording;
  final String title;

  void _play(BuildContext context) {
    final cubit = context.read<StudentLiveRecordingsCubit>();
    Navigator.of(context).push<void>(
      parentScopedRoute<void>(
        context,
        (_) => BlocProvider.value(
          value: cubit,
          child: LiveRecordingPlayerScreen(
            recordingId: recording.id,
            title: title,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final playable = recording.canPlay;
    final subtitle = switch (recording.status) {
      _ when playable => _playableSubtitle(l10n),
      StudentLiveRecordingStatus.active => l10n.parentRecordingProcessing,
      StudentLiveRecordingStatus.failed => l10n.parentRecordingFailed,
      _ => l10n.parentRecordingUnavailable,
    };
    final row = AppListRow(
      key: Key('parent_recording_${recording.id}'),
      leading: AppIconBadge(
        playable
            ? Icons.play_arrow_rounded
            : (recording.status == StudentLiveRecordingStatus.active
                  ? Icons.schedule_rounded
                  : Icons.videocam_off_outlined),
        color: playable ? cs.onPrimaryContainer : cs.onSurfaceVariant,
        background: playable ? cs.primaryContainer : cs.surfaceContainerHigh,
      ),
      title: title,
      subtitle: subtitle,
      onTap: playable ? () => _play(context) : null,
    );
    // Chưa phát được: dòng mờ
    return playable ? row : Opacity(opacity: 0.6, child: row);
  }

  String? _playableSubtitle(AppLocalizations l10n) {
    final start = recording.startedAt;
    final parts = [
      if (start != null) DateFormat('HH:mm').format(start),
      ?parentRecordingDuration(l10n, recording.durationSeconds),
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }
}

class _ForbiddenNote extends StatelessWidget {
  const _ForbiddenNote({required this.childName});

  final String? childName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final name = childName;
    return Padding(
      key: const Key('parent_recordings_forbidden'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      // Dòng báo chữ màu, không khung
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lock_outline_rounded, size: 20, color: cs.error),
          AppSpacing.hGap12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.parentRecordingForbiddenTitle,
                  style: tt.titleSmall?.copyWith(
                    color: cs.error,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                AppSpacing.vGap4,
                Text(
                  name == null || name.isEmpty
                      ? l10n.parentRecordingForbiddenText
                      : l10n.parentRecordingForbiddenTextNamed(name),
                  style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "Thứ Hai 02/12, 18:00–19:30"; null khi buổi chưa có giờ.
String? parentRecordingSessionTime(
  String locale,
  DateTime? start,
  DateTime? end,
) {
  if (start == null) return null;
  final day = DateFormat('EEEE dd/MM', locale).format(start);
  final hm = DateFormat('HH:mm');
  final range = end == null
      ? hm.format(start)
      : '${hm.format(start)}–${hm.format(end)}';
  return '$day, $range';
}

/// "1 giờ 24 phút" / "42 phút"; null khi server chưa có thời lượng.
String? parentRecordingDuration(AppLocalizations l10n, int? seconds) {
  if (seconds == null) return null;
  final h = seconds ~/ 3600;
  final m = (seconds % 3600) ~/ 60;
  if (h > 0) return l10n.parentRecordingDurationHm(h, m);
  // Dưới 1 phút vẫn ghi 1 phút cho dễ đọc
  return l10n.parentRecordingDurationM(m == 0 ? 1 : m);
}
