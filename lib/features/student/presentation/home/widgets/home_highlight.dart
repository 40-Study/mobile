import 'package:flutter/material.dart';
import 'package:study/features/student/data/live/student_live_models.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/features/student/presentation/home/widgets/home_hero_card.dart';
import 'package:study/features/student/presentation/home/widgets/home_schedule_rows.dart';
import 'package:study/features/student/presentation/live/open_live.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Thẻ live đang diễn ra: buổi đầu nổi bật + "Vào lớp", buổi khác thành dòng.
class HomeLiveHighlight extends StatelessWidget {
  const HomeLiveHighlight({super.key, required this.sessions});

  final List<StudentLiveSession> sessions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final first = sessions.first;
    final started = first.startedAt ?? first.scheduledAt;

    return HomeHeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HomeHeroHeading(
            icon: Icons.videocam_rounded,
            color: cs.error,
            eyebrow: '● ${l10n.studentLiveNowTitle}',
            title: _title(l10n, first),
            subtitle: started == null ? null : homeTime(started),
          ),
          AppSpacing.vGap12,
          AppButton(
            label: l10n.studentLiveJoinButton,
            icon: Icons.play_arrow_rounded,
            onPressed: () => openStudentLiveRoom(context, sessionId: first.id),
          ),
          for (final session in sessions.skip(1)) ...[
            const Divider(height: AppSpacing.xl),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _title(l10n, session),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                AppSpacing.hGap8,
                TextButton.icon(
                  onPressed: () =>
                      openStudentLiveRoom(context, sessionId: session.id),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(l10n.studentLiveJoinButton),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _title(AppLocalizations l10n, StudentLiveSession s) =>
      s.title.isEmpty ? l10n.studentLiveUntitled : s.title;
}

/// Thẻ buổi học đang/sắp diễn ra trong lịch hôm nay.
class HomeSessionHighlight extends StatelessWidget {
  const HomeSessionHighlight({
    super.key,
    required this.item,
    required this.isOngoing,
    required this.onOpen,
  });

  final ScheduleItemModel item;
  final bool isOngoing;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final range = '${homeTime(item.startTime)} - ${homeTime(item.endTime)}';

    return HomeHeroCard(
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HomeHeroHeading(
            icon: Icons.event_rounded,
            color: isOngoing ? cs.error : cs.primary,
            eyebrow: isOngoing
                ? '${l10n.studentLiveNowTitle} · $range'
                : l10n.studentHomeNextSessionEyebrow(range),
            title: item.title,
            subtitle: homeScheduleSubtitle(l10n, item),
          ),
          AppSpacing.vGap12,
          AppButton(
            label: l10n.studentHomeSessionDetails,
            variant: AppButtonVariant.secondary,
            trailingIcon: Icons.arrow_forward_rounded,
            onPressed: onOpen,
          ),
        ],
      ),
    );
  }
}

/// Dòng báo lỗi tải buổi live (không in chi tiết kỹ thuật) + Thử lại.
class HomeLiveErrorLine extends StatelessWidget {
  const HomeLiveErrorLine({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(Icons.sensors_off_rounded, size: AppIconSize.sm, color: cs.error),
        AppSpacing.hGap8,
        Expanded(
          child: Text(
            l10n.studentLiveSessionsError,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: cs.error),
          ),
        ),
        TextButton(onPressed: onRetry, child: Text(l10n.tryAgainButton)),
      ],
    );
  }
}
