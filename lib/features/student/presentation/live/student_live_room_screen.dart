import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:livekit_client/livekit_client.dart' as lk;
import 'package:study/features/student/bloc/live/student_live_room_cubit.dart';
import 'package:study/features/student/bloc/live/student_live_room_state.dart';
import 'package:study/features/student/data/live/student_live_connector.dart';
import 'package:study/features/student/presentation/live/student_live_failure_text.dart';
import 'package:study/l10n/app_localizations.dart';

/// Phòng học trực tiếp của học sinh: chỉ xem/nghe giáo viên + màn hình chia sẻ.
/// Cần `BlocProvider<StudentLiveRoomCubit>` phía trên (`openStudentLiveRoom`).
class StudentLiveRoomScreen extends StatelessWidget {
  const StudentLiveRoomScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<StudentLiveRoomCubit, StudentLiveRoomState>(
      builder: (context, state) {
        final inRoom =
            state.status == StudentLiveRoomStatus.connected ||
            state.status == StudentLiveRoomStatus.reconnecting;
        return Scaffold(
          appBar: AppBar(
            title: Text(
              state.title ?? l10n.studentLiveRoomTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          body: SafeArea(
            child: inRoom
                ? _LiveStage(state: state)
                : _StatusView(state: state),
          ),
        );
      },
    );
  }
}

class _StatusView extends StatelessWidget {
  const _StatusView({required this.state});

  final StudentLiveRoomState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final cubit = context.read<StudentLiveRoomCubit>();
    final failure = state.failure;
    final List<Widget> children;
    switch (state.status) {
      case StudentLiveRoomStatus.failure when failure != null:
        children = [
          Icon(Icons.error_outline, size: 48, color: theme.colorScheme.error),
          const SizedBox(height: 16),
          Text(
            studentLiveFailureText(l10n, failure),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 24),
          if (studentLiveFailureRetryable(failure))
            FilledButton(
              onPressed: cubit.retry,
              child: Text(l10n.tryAgainButton),
            ),
          TextButton(
            onPressed: () => Navigator.of(context).maybePop(),
            child: Text(l10n.studentLiveBackButton),
          ),
        ];
      case StudentLiveRoomStatus.disconnected:
        children = [
          Icon(Icons.wifi_off, size: 48, color: theme.colorScheme.error),
          const SizedBox(height: 16),
          Text(
            l10n.studentLiveDisconnected,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: cubit.retry,
            child: Text(l10n.studentLiveReconnectButton),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).maybePop(),
            child: Text(l10n.studentLiveLeaveButton),
          ),
        ];
      default:
        children = [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(
            state.status == StudentLiveRoomStatus.connecting
                ? l10n.studentLiveConnecting
                : l10n.studentLiveLoading,
            textAlign: TextAlign.center,
          ),
        ];
    }
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: children),
      ),
    );
  }
}

class _LiveStage extends StatelessWidget {
  const _LiveStage({required this.state});

  final StudentLiveRoomState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final main = state.videos.isEmpty ? null : state.videos.first;
    final others = state.videos.length > 1
        ? state.videos.sublist(1)
        : const <StudentLiveVideo>[];
    return Column(
      children: [
        if (state.status == StudentLiveRoomStatus.reconnecting)
          MaterialBanner(
            leading: const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            content: Text(l10n.studentLiveReconnecting),
            actions: const [SizedBox.shrink()],
          ),
        Expanded(
          child: ColoredBox(
            color: theme.colorScheme.scrim,
            child: main == null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        l10n.studentLiveWaitingTeacher,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onInverseSurface,
                        ),
                      ),
                    ),
                  )
                : _VideoTile(video: main),
          ),
        ),
        if (others.isNotEmpty)
          SizedBox(
            height: 96,
            child: ListView.separated(
              padding: const EdgeInsets.all(8),
              scrollDirection: Axis.horizontal,
              itemCount: others.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) => AspectRatio(
                aspectRatio: 4 / 3,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: _VideoTile(video: others[i]),
                ),
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.studentLiveViewOnlyHint,
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 16,
                runSpacing: 4,
                children: [
                  if (state.hasRemoteAudio)
                    _InfoChip(
                      icon: Icons.volume_up,
                      text: l10n.studentLiveAudioActive,
                    ),
                  _InfoChip(
                    icon: Icons.people_outline,
                    text: l10n.studentLiveParticipantCount(state.remoteCount),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: theme.colorScheme.error,
                  foregroundColor: theme.colorScheme.onError,
                ),
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.call_end),
                label: Text(l10n.studentLiveLeaveButton),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: style?.color),
        const SizedBox(width: 4),
        Flexible(child: Text(text, style: style)),
      ],
    );
  }
}

class _VideoTile extends StatelessWidget {
  const _VideoTile({required this.video});

  final StudentLiveVideo video;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final track = video.track;
    final label = video.isScreenShare
        ? l10n.studentLiveScreenShareLabel(video.participantName)
        : video.participantName;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (track is lk.VideoTrack)
          lk.VideoTrackRenderer(
            track,
            key: ValueKey(video.id),
            fit: lk.VideoViewFit.contain,
          )
        else
          ColoredBox(color: theme.colorScheme.scrim),
        if (label.isNotEmpty)
          Align(
            alignment: Alignment.bottomLeft,
            child: Container(
              margin: const EdgeInsets.all(6),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: theme.colorScheme.scrim.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onInverseSurface,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
