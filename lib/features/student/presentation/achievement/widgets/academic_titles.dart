import 'package:study/l10n/app_localizations.dart';

/// Danh hiệu học thuật theo level (1..9+), dùng chung cho Thành tích.
String academicTitleForLevel(AppLocalizations l10n, int level) {
  if (level <= 1) return l10n.studentW2AcademicTitle1;
  if (level <= 2) return l10n.studentW2AcademicTitle2;
  if (level <= 3) return l10n.studentW2AcademicTitle3;
  if (level <= 4) return l10n.studentW2AcademicTitle4;
  if (level <= 5) return l10n.studentW2AcademicTitle5;
  if (level <= 6) return l10n.studentW2AcademicTitle6;
  if (level <= 7) return l10n.studentW2AcademicTitle7;
  if (level <= 8) return l10n.studentW2AcademicTitle8;
  return l10n.studentW2AcademicTitle9;
}

/// Danh xưng rút gọn cho node bản đồ cấp bậc.
String academicShortTitleForLevel(AppLocalizations l10n, int level) {
  if (level <= 1) return l10n.studentW2AcademicShort1;
  if (level <= 2) return l10n.studentW2AcademicShort2;
  if (level <= 3) return l10n.studentW2AcademicShort3;
  if (level <= 4) return l10n.studentW2AcademicShort4;
  if (level <= 5) return l10n.studentW2AcademicShort5;
  if (level <= 6) return l10n.studentW2AcademicShort6;
  if (level <= 7) return l10n.studentW2AcademicShort7;
  return l10n.studentW2AcademicShort8;
}
