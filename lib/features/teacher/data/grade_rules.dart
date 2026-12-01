import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/l10n/app_localizations.dart';

const teacherGradeTypes = [
  'assignment',
  'quiz',
  'midterm',
  'final',
  'attendance',
  'participation',
  'project',
  'other',
];
String? teacherScoreError(
  String score,
  dynamic maxScore, {
  AppLocalizations? l10n,
}) {
  final value = num.tryParse(score.trim());
  final max = num.tryParse('$maxScore');
  if (value == null ||
      !value.isFinite ||
      max == null ||
      !max.isFinite ||
      max <= 0 ||
      value < 0 ||
      value > max) {
    return teacherL10n(l10n).teacherScoreRange('$maxScore');
  }
  return null;
}

List<Map<String, dynamic>> teacherDraftGrades(
  Map<String, String> scores,
  Map<String, dynamic> column,
) {
  return [
    for (final entry in scores.entries)
      if (entry.value.trim().isNotEmpty)
        {
          'student_id': entry.key,
          'title': column['name'],
          'grade_type': column['grade_type'],
          'score': num.parse(entry.value),
          'max_score': num.parse('${column['max_score']}'),
          'weight': num.parse('${column['weight']}'),
        },
  ];
}
