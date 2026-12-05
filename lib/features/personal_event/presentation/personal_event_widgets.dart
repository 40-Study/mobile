import 'package:flutter/material.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/personal_event/data/personal_event.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/utils/network_failure_text.dart';

String _two(int n) => n.toString().padLeft(2, '0');

String personalEventHm(DateTime t) => '${_two(t.hour)}:${_two(t.minute)}';

String personalEventDmy(DateTime t) =>
    '${_two(t.day)}/${_two(t.month)}/${t.year}';

/// "30 phút" / "1 giờ" / "2 ngày"; 0 hoặc null = "Không nhắc".
String personalEventReminderText(AppLocalizations l10n, int? minutes) {
  final m = minutes ?? 0;
  if (m <= 0) return l10n.personalEventReminderNone;
  if (m % 1440 == 0) return l10n.personalEventReminderDays(m ~/ 1440);
  if (m % 60 == 0) return l10n.personalEventReminderHours(m ~/ 60);
  return l10n.personalEventReminderMinutes(m);
}

/// Thời gian đầy đủ ở sheet chi tiết: "05/12/2026 · 20:00–21:00".
String personalEventTimeText(AppLocalizations l10n, PersonalEvent e) {
  final sameDay =
      e.start.year == e.end.year &&
      e.start.month == e.end.month &&
      e.start.day == e.end.day;
  if (e.isAllDay) {
    return sameDay
        ? '${personalEventDmy(e.start)} · ${l10n.personalEventAllDay}'
        : '${personalEventDmy(e.start)} – ${personalEventDmy(e.end)}';
  }
  return sameDay
      ? '${personalEventDmy(e.start)} · '
            '${personalEventHm(e.start)}–${personalEventHm(e.end)}'
      : '${personalEventDmy(e.start)} ${personalEventHm(e.start)} – '
            '${personalEventDmy(e.end)} ${personalEventHm(e.end)}';
}

/// Dòng phụ ở lịch: "Thư viện tầng 3 · nhắc trước 30 phút".
String personalEventSubtitle(AppLocalizations l10n, PersonalEvent e) {
  final parts = [
    if (e.location != null) e.location!,
    if ((e.reminderMinutes ?? 0) > 0)
      l10n.personalEventRemindBefore(
        personalEventReminderText(l10n, e.reminderMinutes),
      ),
  ];
  return parts.join(' · ');
}

/// BE trả 400 kèm câu tiếng Anh, không có mã: chỉ nhận ra "không còn".
String personalEventFailureText(
  AppLocalizations l10n,
  Failure failure, {
  bool delete = false,
}) {
  if (failure is NetworkFailure) return networkFailureText(l10n, failure);
  final detail = failure is ServerFailure ? failure.detail ?? '' : '';
  if (detail.contains('not found') || detail.contains('do not own')) {
    return l10n.personalEventGone;
  }
  return delete ? l10n.personalEventDeleteError : l10n.personalEventSaveError;
}

/// Nhãn nhỏ "Lịch riêng" ở cuối dòng lịch.
class PersonalEventChip extends StatelessWidget {
  const PersonalEventChip({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: t.streakContainer,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        AppLocalizations.of(context)!.personalEventLabel,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: t.streak,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Dòng phẳng lịch riêng trong lịch dạy (cột giờ 52px như dòng buổi học).
class PersonalEventRow extends StatelessWidget {
  const PersonalEventRow({super.key, required this.event, this.onTap});

  final PersonalEvent event;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final subtitle = personalEventSubtitle(l10n, event);
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Row(
            children: [
              SizedBox(
                width: 52,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.isAllDay
                          ? l10n.personalEventAllDay
                          : personalEventHm(event.start),
                      style: tt.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (!event.isAllDay)
                      Text(
                        personalEventHm(event.end),
                        style: tt.bodySmall?.copyWith(color: muted),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tt.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (subtitle.isNotEmpty)
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tt.bodySmall?.copyWith(color: muted),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              const PersonalEventChip(),
            ],
          ),
        ),
      ),
    );
  }
}
