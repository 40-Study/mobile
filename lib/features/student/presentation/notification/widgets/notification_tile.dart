import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/notification/notification_bloc.dart';
import 'package:study/features/student/bloc/notification/notification_event.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/features/student/presentation/notification/notification_navigation.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

class NotificationTile extends StatelessWidget {
  const NotificationTile({
    super.key,
    required this.notification,
    this.isPending = false,
  });

  final NotificationModel notification;
  final bool isPending;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final typeColor = _getTypeColor(notification.type, cs, context.tokens);
    final unread = !notification.isRead;

    return Dismissible(
      key: Key(notification.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsetsDirectional.only(end: AppSpacing.xl),
        color: cs.error,
        child: Icon(Icons.delete_outline, color: cs.onError),
      ),
      // Không tự remove: bloc chỉ bỏ item sau khi server xác nhận DELETE
      confirmDismiss: (_) async {
        if (!isPending) {
          context.read<NotificationBloc>().add(
            NotificationDeleted(notification.id),
          );
        }
        return false;
      },
      child: Material(
        color: cs.surface,
        child: InkWell(
          onTap: isPending ? null : () => _onTap(context),
          child: Container(
            constraints: const BoxConstraints(minHeight: 64),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: cs.outlineVariant)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppIconBadge(
                  _getTypeIcon(notification.type),
                  color: typeColor,
                  background: typeColor.withValues(alpha: 0.12),
                ),
                AppSpacing.hGap12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notification.title,
                        style: tt.titleSmall?.copyWith(
                          fontWeight: unread
                              ? FontWeight.w800
                              : FontWeight.w500,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        notification.body,
                        style: tt.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                          height: 1.4,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                AppSpacing.hGap8,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _formatTime(
                        AppLocalizations.of(context)!,
                        notification.createdAt,
                      ),
                      style: tt.labelSmall?.copyWith(
                        color: unread ? cs.primary : cs.onSurfaceVariant,
                      ),
                    ),
                    AppSpacing.vGap8,
                    if (isPending)
                      SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(
                          strokeWidth: 1.5,
                          color: cs.primary,
                        ),
                      )
                    else if (unread)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: cs.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _onTap(BuildContext context) {
    if (!notification.isRead) {
      context.read<NotificationBloc>().add(
        NotificationMarkedRead(notification.id),
      );
    }
    final destination = notificationDestinationOf(context, notification);
    if (destination != null) {
      openNotificationDestination(context, destination);
    } else {
      showNotificationContent(context, notification);
    }
  }

  String _formatTime(AppLocalizations l10n, DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);

    if (diff.inMinutes < 1) return l10n.studentNotesJustNow;
    if (diff.inMinutes < 60) return l10n.studentNotifMinutesAgo(diff.inMinutes);
    if (diff.inHours < 24) return l10n.studentNotifHoursAgo(diff.inHours);
    if (diff.inDays < 7) return l10n.studentNotifDaysAgo(diff.inDays);
    // API trả UTC; toLocal() để ngày không lệch
    final local = time.toLocal();
    return '${local.day}/${local.month}';
  }

  IconData _getTypeIcon(NotificationType type) {
    return switch (type) {
      NotificationType.courseUpdate ||
      NotificationType.newLesson => Icons.school_rounded,
      NotificationType.quizReminder => Icons.assignment_rounded,
      NotificationType.lessonReminder => Icons.alarm_rounded,
      NotificationType.certificateEarned => Icons.workspace_premium_rounded,
      NotificationType.paymentSuccess ||
      NotificationType.paymentFailed => Icons.payment_rounded,
      NotificationType.promotion => Icons.local_offer_rounded,
      NotificationType.system => Icons.info_rounded,
      NotificationType.achievement ||
      NotificationType.pointEarned => Icons.emoji_events_rounded,
      NotificationType.streak => Icons.local_fire_department_rounded,
      NotificationType.friendRequest ||
      NotificationType.friendAccepted => Icons.person_add_alt_1_rounded,
      NotificationType.groupAdded => Icons.group_rounded,
      NotificationType.eventReminder => Icons.event_rounded,
      NotificationType.parentInvitationSent ||
      NotificationType.parentInvitationAccepted ||
      NotificationType.parentInvitationRejected =>
        Icons.family_restroom_rounded,
      NotificationType.absenceRequestCreated ||
      NotificationType.absenceRequestApproved ||
      NotificationType.absenceRequestRejected => Icons.event_busy_rounded,
      NotificationType.childAbsent => Icons.person_off_rounded,
      NotificationType.childLate => Icons.schedule_rounded,
      NotificationType.childAchievement => Icons.emoji_events_rounded,
      NotificationType.liveRoomOpened => Icons.videocam_rounded,
      NotificationType.gradePublished ||
      NotificationType.childGradePublished ||
      NotificationType.sessionEvaluated ||
      NotificationType.childSessionEvaluated => Icons.insights_rounded,
      NotificationType.newMessage => Icons.chat_bubble_rounded,
      NotificationType.teacherLeaveApproved ||
      NotificationType.teacherLeaveRejected ||
      NotificationType.childAbsenceRequested => Icons.event_busy_rounded,
      NotificationType.substituteAssigned ||
      NotificationType.sessionSubstituteChanged ||
      NotificationType.childSubstituteChanged => Icons.swap_horiz_rounded,
      NotificationType.childInactive => Icons.hourglass_empty_rounded,
      NotificationType.childDistracted => Icons.visibility_off_rounded,
      NotificationType.assignmentPublished ||
      NotificationType.assignmentExtensionRequested ||
      NotificationType.assignmentReminder ||
      NotificationType.assignmentDeadlineChanged ||
      NotificationType.assignmentExtensionDecided ||
      NotificationType.childAssignmentOverdue => Icons.assignment_late_rounded,
      NotificationType.unknown => Icons.notifications_rounded,
    };
  }

  Color _getTypeColor(NotificationType type, ColorScheme cs, AppTokens t) {
    return switch (type) {
      NotificationType.courseUpdate ||
      NotificationType.newLesson ||
      NotificationType.gradePublished ||
      NotificationType.childGradePublished ||
      NotificationType.sessionEvaluated ||
      NotificationType.childSessionEvaluated ||
      NotificationType.liveRoomOpened => cs.primary,
      NotificationType.quizReminder => cs.tertiary,
      NotificationType.lessonReminder ||
      NotificationType.eventReminder ||
      NotificationType.parentInvitationRejected ||
      NotificationType.absenceRequestRejected ||
      NotificationType.teacherLeaveRejected ||
      NotificationType.childAssignmentOverdue ||
      NotificationType.childAbsent ||
      NotificationType.paymentFailed => cs.error,
      NotificationType.childLate ||
      NotificationType.childInactive ||
      NotificationType.childDistracted ||
      NotificationType.assignmentPublished ||
      NotificationType.assignmentExtensionRequested ||
      NotificationType.assignmentReminder ||
      NotificationType.assignmentDeadlineChanged => cs.tertiary,
      NotificationType.certificateEarned ||
      NotificationType.achievement ||
      NotificationType.pointEarned ||
      NotificationType.childAchievement ||
      NotificationType.streak => t.streak,
      NotificationType.absenceRequestApproved ||
      NotificationType.teacherLeaveApproved ||
      NotificationType.paymentSuccess ||
      NotificationType.parentInvitationAccepted => t.success,
      NotificationType.promotion ||
      NotificationType.friendRequest ||
      NotificationType.friendAccepted ||
      NotificationType.groupAdded ||
      NotificationType.newMessage ||
      NotificationType.absenceRequestCreated ||
      NotificationType.childAbsenceRequested ||
      NotificationType.substituteAssigned ||
      NotificationType.sessionSubstituteChanged ||
      NotificationType.childSubstituteChanged ||
      NotificationType.assignmentExtensionDecided ||
      NotificationType.parentInvitationSent => cs.secondary,
      NotificationType.system ||
      NotificationType.unknown => cs.onSurfaceVariant,
    };
  }
}
