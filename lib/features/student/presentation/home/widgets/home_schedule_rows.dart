import 'package:study/features/student/data/models/models.dart';
import 'package:study/l10n/app_localizations.dart';

/// HH:mm theo giờ máy.
String homeTime(DateTime time) {
  final local = time.toLocal();
  return '${local.hour.toString().padLeft(2, '0')}:'
      '${local.minute.toString().padLeft(2, '0')}';
}

/// Dòng phụ buổi học: GV / địa điểm / tự học trực tuyến.
String homeScheduleSubtitle(AppLocalizations l10n, ScheduleItemModel item) {
  final teacher = item.instructorName;
  if (teacher != null && teacher.isNotEmpty) {
    return l10n.studentScheduleTeacherShort(teacher);
  }
  final location = item.location;
  if (location != null && location.isNotEmpty) return location;
  return l10n.studentScheduleSelfStudyOnline;
}
