import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/bloc/live/student_live_sessions_cubit.dart';
import 'package:study/features/student/data/live/student_live_models.dart';
import 'package:study/features/student/presentation/live/open_live.dart';
import 'package:study/features/student/presentation/live/student_live_failure_text.dart';
import 'package:study/l10n/app_localizations.dart';

/// Nút "Vào lớp trực tiếp" cho một livestream session (UUID backend).
class StudentLiveJoinButton extends StatelessWidget {
  const StudentLiveJoinButton({super.key, required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FilledButton.icon(
      onPressed: () => openStudentLiveRoom(context, sessionId: sessionId),
      icon: const Icon(Icons.live_tv),
      label: Text(
        l10n.studentLiveJoinButton,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

/// Khối "Đang diễn ra" trong lịch học: buổi live của lớp mình kèm nút vào lớp.
/// Timetable không có livestream_id nên lấy riêng từ `/api/livestream?status=live`.
class LiveNowSection extends StatelessWidget {
  const LiveNowSection({super.key, this.create});

  /// Override cubit cho test; mặc định lấy từ DI
  final StudentLiveSessionsCubit Function()? create;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<StudentLiveSessionsCubit>(
      create: (_) =>
          (create?.call() ?? diContainer<StudentLiveSessionsCubit>())..load(),
      child: const LiveNowList(),
    );
  }
}

/// Phần hiển thị, cần `StudentLiveSessionsCubit` phía trên.
class LiveNowList extends StatelessWidget {
  const LiveNowList({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return BlocBuilder<StudentLiveSessionsCubit, StudentLiveSessionsState>(
      builder: (context, state) {
        final failure = state.failure;
        if (state.status == StudentLiveSessionsStatus.failure &&
            failure != null) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${l10n.studentLiveSessionsError} '
                    '${studentLiveFailureText(l10n, failure)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      context.read<StudentLiveSessionsCubit>().load(),
                  child: Text(l10n.tryAgainButton),
                ),
              ],
            ),
          );
        }
        // Không có buổi live thì ẩn hẳn, tránh chiếm chỗ lịch học
        if (state.sessions.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.sensors, size: 18, color: theme.colorScheme.error),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      l10n.studentLiveNowTitle,
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              for (final session in state.sessions) _LiveCard(session: session),
            ],
          ),
        );
      },
    );
  }
}

class _LiveCard extends StatelessWidget {
  const _LiveCard({required this.session});

  final StudentLiveSession session;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        // Wrap để nút xuống dòng khi màn hẹp / text scale lớn, tránh overflow
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              session.title.isEmpty ? l10n.studentLiveUntitled : session.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            StudentLiveJoinButton(sessionId: session.id),
          ],
        ),
      ),
    );
  }
}
