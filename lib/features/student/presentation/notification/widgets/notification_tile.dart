import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/notification/notification_bloc.dart';
import 'package:study/features/student/bloc/notification/notification_event.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/features/student/presentation/notification/notification_navigation.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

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
    final typeColor = _getTypeColor(notification.type, cs);

    return Dismissible(
      key: Key(notification.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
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
      child: InkWell(
        onTap: isPending ? null : () => _onTap(context),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenPadding,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: notification.isRead
                ? null
                : cs.primaryContainer.withValues(alpha: 0.15),
            border: Border(
              bottom: BorderSide(
                color: cs.outlineVariant.withValues(alpha: 0.3),
              ),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: typeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(
                  _getTypeIcon(notification.type),
                  color: typeColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: tt.bodyMedium?.copyWith(
                              fontWeight: notification.isRead
                                  ? FontWeight.w400
                                  : FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _formatTime(
                            AppLocalizations.of(context)!,
                            notification.createdAt,
                          ),
                          style: tt.labelSmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        if (isPending) ...[
                          const SizedBox(width: 6),
                          SizedBox(
                            width: 12,
                            height: 12,
                            child: CircularProgressIndicator(
                              strokeWidth: 1.5,
                              color: cs.primary,
                            ),
                          ),
                        ] else if (!notification.isRead) ...[
                          const SizedBox(width: 6),
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: cs.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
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
            ],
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
    return '${time.day}/${time.month}';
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
      NotificationType.unknown => Icons.notifications_rounded,
    };
  }

  Color _getTypeColor(NotificationType type, ColorScheme cs) {
    return switch (type) {
      NotificationType.courseUpdate || NotificationType.newLesson => cs.primary,
      NotificationType.quizReminder => cs.tertiary,
      NotificationType.lessonReminder ||
      NotificationType.eventReminder ||
      NotificationType.parentInvitationRejected ||
      NotificationType.paymentFailed => cs.error,
      NotificationType.certificateEarned ||
      NotificationType.achievement ||
      NotificationType.pointEarned ||
      NotificationType.streak => Colors.amber.shade700,
      NotificationType.paymentSuccess ||
      NotificationType.parentInvitationAccepted => Colors.green.shade700,
      NotificationType.promotion ||
      NotificationType.friendRequest ||
      NotificationType.friendAccepted ||
      NotificationType.groupAdded ||
      NotificationType.parentInvitationSent => cs.secondary,
      NotificationType.system ||
      NotificationType.unknown => cs.onSurfaceVariant,
    };
  }
}
