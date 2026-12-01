import 'package:intl/intl.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/l10n/app_localizations.dart';

String teacherAssignmentDeadline(AppLocalizations l10n, dynamic value) {
  final date = DateTime.tryParse('$value');
  return date == null
      ? l10n.teacherAssignmentNoDeadline
      : l10n.teacherAssignmentDeadline(
          DateFormat('dd/MM/yyyy · HH:mm').format(date.toLocal()),
        );
}

String teacherAssignmentDifficulty(AppLocalizations l10n, dynamic value) =>
    switch (value) {
      'easy' => l10n.teacherDifficultyEasy,
      'medium' => l10n.teacherDifficultyMedium,
      'hard' => l10n.teacherDifficultyHard,
      _ => '$value',
    };

String? teacherAssignmentDateError(
  String start,
  String end, {
  AppLocalizations? l10n,
}) {
  final t = teacherL10n(l10n);
  final startDate = DateTime.tryParse(start);
  final endDate = DateTime.tryParse(end);
  if ((start.isNotEmpty && startDate == null) ||
      (end.isNotEmpty && endDate == null)) {
    return t.teacherAssignmentInvalidTimes;
  }
  if (startDate != null && endDate != null && !endDate.isAfter(startDate)) {
    return t.teacherAssignmentDeadlineAfterStart;
  }
  return null;
}

String teacherAssignmentLocalTime(dynamic value) {
  final date = DateTime.tryParse('$value');
  return date == null
      ? 'Chưa đặt'
      : DateFormat('dd/MM/yyyy · HH:mm').format(date.toLocal());
}

String teacherAssignmentVerdict(dynamic value) => switch (value) {
  'pending' => 'Đang chờ chấm',
  'accepted' => 'Đạt',
  'wrong_answer' => 'Sai kết quả',
  'compilation_error' => 'Lỗi biên dịch',
  'runtime_error' => 'Lỗi khi chạy',
  'time_limit_exceeded' => 'Quá thời gian',
  'memory_limit_exceeded' => 'Vượt giới hạn bộ nhớ',
  _ => 'Chưa rõ kết quả',
};
