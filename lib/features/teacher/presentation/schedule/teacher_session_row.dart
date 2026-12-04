import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/schedule_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_session_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/app_spacing.dart';

/// Trạng thái buổi theo góc nhìn giáo viên.
enum TeacherSessionPhase { projected, upcoming, inProgress, done, cancelled }

TeacherSessionPhase teacherSessionPhase({
  required String status,
  required bool projected,
  required DateTime start,
  required DateTime end,
  DateTime? now,
}) {
  if (status == 'cancelled') return TeacherSessionPhase.cancelled;
  if (projected) return TeacherSessionPhase.projected;
  if (status == 'completed') return TeacherSessionPhase.done;
  final clock = now ?? DateTime.now();
  if (!clock.isBefore(end)) return TeacherSessionPhase.done;
  if (status == 'in_progress' || !clock.isBefore(start)) {
    return TeacherSessionPhase.inProgress;
  }
  return TeacherSessionPhase.upcoming;
}

TeacherSessionPhase teacherOccurrencePhase(
  TeacherOccurrence s, {
  DateTime? now,
}) => teacherSessionPhase(
  status: s.status,
  projected: s.projected,
  start: teacherOccurrenceStart(s),
  end: teacherOccurrenceEnd(s),
  now: now,
);

extension TeacherSessionPhaseX on TeacherSessionPhase {
  String label(AppLocalizations l10n) => switch (this) {
    TeacherSessionPhase.projected => l10n.teacherSchedProjected,
    TeacherSessionPhase.upcoming => l10n.teacherSchedUpcoming,
    TeacherSessionPhase.inProgress => l10n.teacherSchedInProgress,
    TeacherSessionPhase.done => l10n.teacherSchedDone,
    TeacherSessionPhase.cancelled => l10n.teacherSchedCancelled,
  };

  TeacherTone get tone => switch (this) {
    TeacherSessionPhase.upcoming => TeacherTone.primary,
    TeacherSessionPhase.inProgress ||
    TeacherSessionPhase.done => TeacherTone.success,
    _ => TeacherTone.neutral,
  };
}

/// Các buổi trùng giờ nhau trong cùng ngày (bỏ buổi đã huỷ).
Set<TeacherOccurrence> teacherSessionConflicts(List<TeacherOccurrence> rows) {
  final live = rows.where((s) => s.status != 'cancelled').toList();
  final out = <TeacherOccurrence>{};
  for (var i = 0; i < live.length; i++) {
    for (var j = i + 1; j < live.length; j++) {
      final a = live[i], b = live[j];
      if (teacherDate(a.date) != teacherDate(b.date)) continue;
      if (teacherOccurrenceStart(a).isBefore(teacherOccurrenceEnd(b)) &&
          teacherOccurrenceStart(b).isBefore(teacherOccurrenceEnd(a))) {
        out
          ..add(a)
          ..add(b);
      }
    }
  }
  return out;
}

/// Dòng phụ ngắn: "Buổi 13 · Phòng 203" hoặc chủ đề.
String teacherSessionSubtitle(
  Map<String, dynamic> json,
  AppLocalizations l10n,
) {
  final number = (json['session_number'] as num?)?.toInt();
  final room = '${json['room'] ?? ''}'.trim();
  final topic = '${json['topic'] ?? ''}'.trim();
  return [
    if (number != null && number > 0)
      l10n.teacherSchedSessionNo(number)
    else if (topic.isNotEmpty)
      topic,
    if (room.isNotEmpty) l10n.teacherSchedRoomValue(room),
  ].join(' · ');
}

/// Buổi dạy thay chưa tới cửa sổ truy cập (access_opens_at ở /classes/me):
/// GET /classes/:id còn 404 → báo "Mở lúc …" như màn Lớp, trả true = đã chặn.
bool teacherSessionLockedTap(
  BuildContext context,
  TeacherOccurrence session, {
  DateTime? now,
}) {
  final opensAt = session.classData.accessOpensAt;
  if (opensAt == null || !(now ?? DateTime.now()).isBefore(opensAt)) {
    return false;
  }
  final l10n = AppLocalizations.of(context)!;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(l10n.teacherClassOpensAt(teacherVnClock(opensAt))),
      ),
    );
  return true;
}

/// Dòng giờ học phẳng: giờ bắt đầu/kết thúc · lớp · trạng thái chữ màu.
class TeacherSessionRow extends StatelessWidget {
  const TeacherSessionRow({
    super.key,
    required this.session,
    required this.api,
    required this.workplaceLabel,
    this.compact = false,
    this.conflict = false,
    this.onChanged,
  });
  final TeacherOccurrence session;
  final TeacherApi api;
  final String workplaceLabel;
  final bool compact;
  final bool conflict;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final phase = teacherOccurrencePhase(session);
    final cancelled = phase == TeacherSessionPhase.cancelled;
    final muted = cs.onSurfaceVariant;
    // Chỉ hiện trạng thái khi cần chú ý; buổi sắp tới để trống cho đỡ rối
    final Widget? status = cancelled
        ? TeacherStatus(phase.label(l10n))
        : conflict
        ? TeacherStatus(l10n.teacherSchedConflict, tone: TeacherTone.warning)
        : phase == TeacherSessionPhase.upcoming
        ? null
        : TeacherStatus(phase.label(l10n), tone: phase.tone);
    final subtitle = teacherSessionSubtitle(session.json, l10n);
    return InkWell(
      onTap: () async {
        if (teacherSessionLockedTap(context, session)) return;
        await teacherPush<Object?>(
          context,
          TeacherSessionScreen(
            api: api,
            classId: session.classId,
            sessionId: session.sessionId,
            occurrence: session,
            workplaceLabel: workplaceLabel,
          ),
        );
        onChanged?.call();
      },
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
                      session.start,
                      style: tt.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: cancelled ? muted : null,
                      ),
                    ),
                    if (!compact)
                      Text(
                        session.end,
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
                      session.classData.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tt.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: cancelled ? muted : null,
                        decoration: cancelled
                            ? TextDecoration.lineThrough
                            : null,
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
              // Trạng thái giới hạn bề rộng, tên lớp giữ 1 dòng + ellipsis
              if (status != null) ...[
                const SizedBox(width: AppSpacing.sm),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 120),
                  child: status,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
