import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/student/bloc/live/student_live_recordings_cubit.dart';
import 'package:study/features/student/data/live/student_live_models.dart';
import 'package:study/features/student/presentation/learning/widgets/lesson_video_player.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Danh sách bản ghi ở màn "buổi học đã kết thúc"; bấm bản ghi xong để phát.
class LiveRecordingsSection extends StatelessWidget {
  const LiveRecordingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return BlocBuilder<StudentLiveRecordingsCubit, StudentLiveRecordingsState>(
      builder: (context, state) {
        final body = switch (state.status) {
          StudentLiveRecordingsStatus.initial ||
          StudentLiveRecordingsStatus.loading => const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          ),
          StudentLiveRecordingsStatus.failure => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.studentLiveRecordingsLoadFailed,
                key: const Key('live_recordings_failed'),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
              TextButton(
                key: const Key('live_recordings_retry'),
                onPressed: context.read<StudentLiveRecordingsCubit>().retry,
                child: Text(l10n.tryAgainButton),
              ),
            ],
          ),
          StudentLiveRecordingsStatus.success when state.recordings.isEmpty =>
            Text(
              l10n.studentLiveRecordingsEmpty,
              key: const Key('live_recordings_empty'),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          // Dòng phẳng, kẻ mảnh giữa các bản ghi
          StudentLiveRecordingsStatus.success => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < state.recordings.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: theme.colorScheme.outlineVariant,
                  ),
                _RecordingTile(recording: state.recordings[i]),
              ],
            ],
          ),
        };
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.studentLiveRecordingsTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            AppSpacing.vGap8,
            body,
          ],
        );
      },
    );
  }
}

class _RecordingTile extends StatelessWidget {
  const _RecordingTile({required this.recording});

  final StudentLiveRecording recording;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final started = recording.startedAt;
    final title = started == null
        ? l10n.studentLiveRecordingsTitle
        : l10n.studentLiveRecordingItem(
            DateFormat('HH:mm dd/MM/yyyy').format(started.toLocal()),
          );
    final subtitle = switch (recording.status) {
      StudentLiveRecordingStatus.completed when recording.canPlay =>
        formatRecordingDuration(recording.durationSeconds),
      StudentLiveRecordingStatus.active => l10n.studentLiveRecordingProcessing,
      StudentLiveRecordingStatus.failed => l10n.studentLiveRecordingFailed,
      _ => l10n.studentLiveRecordingUnavailable,
    };
    final playable = recording.canPlay;
    return ListTile(
      key: Key('live_recording_${recording.id}'),
      enabled: playable,
      contentPadding: EdgeInsets.zero,
      leading: AppIconBadge(
        playable ? Icons.play_arrow_rounded : Icons.videocam_off_outlined,
        color: playable ? cs.onPrimaryContainer : cs.onSurfaceVariant,
        background: playable ? cs.primaryContainer : cs.surfaceContainerHigh,
      ),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle),
      trailing: playable
          ? Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant)
          : null,
      onTap: playable
          ? () {
              final cubit = context.read<StudentLiveRecordingsCubit>();
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => BlocProvider.value(
                    value: cubit,
                    child: LiveRecordingPlayerScreen(
                      recordingId: recording.id,
                      title: title,
                    ),
                  ),
                ),
              );
            }
          : null,
    );
  }
}

/// `1:02:03` / `12:05`; null khi server chưa có thời lượng.
String? formatRecordingDuration(int? seconds) {
  if (seconds == null) return null;
  final h = seconds ~/ 3600;
  final m = (seconds % 3600) ~/ 60;
  final s = (seconds % 60).toString().padLeft(2, '0');
  return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$s' : '$m:$s';
}

/// Phát một bản ghi; link lỗi (hết hạn) → cubit lấy link mới một lần.
class LiveRecordingPlayerScreen extends StatelessWidget {
  const LiveRecordingPlayerScreen({
    super.key,
    required this.recordingId,
    required this.title,
  });

  final String recordingId;
  final String title;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Màn tập trung: ✕, tên bản ghi, trình phát ở đầu màn
    return Scaffold(
      appBar: AppBar(
        leading: const CloseButton(),
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: SafeArea(
        child:
            BlocSelector<
              StudentLiveRecordingsCubit,
              StudentLiveRecordingsState,
              String?
            >(
              selector: (state) => state.byId(recordingId)?.playbackUrl,
              builder: (context, url) {
                if (url == null) {
                  return SingleChildScrollView(
                    child: AppStateView(
                      icon: Icons.videocam_off_outlined,
                      title: l10n.studentLiveRecordingUnavailable,
                    ),
                  );
                }
                return Align(
                  alignment: Alignment.topCenter,
                  // Key theo URL → link mới dựng lại player
                  child: LessonVideoPlayer(
                    key: ValueKey(url),
                    videoUrl: url,
                    allowSampleVideo: false,
                    attachAuth: false,
                    onLoadError: () => context
                        .read<StudentLiveRecordingsCubit>()
                        .refreshPlayback(recordingId),
                  ),
                );
              },
            ),
      ),
    );
  }
}
