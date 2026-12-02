import 'package:study/l10n/app_localizations.dart';

// Map DateTime.weekday (1 = Thứ Hai) sang tên thứ theo locale
String parentWeekdayName(AppLocalizations l10n, int weekday) {
  switch (weekday) {
    case DateTime.monday:
      return l10n.studentWeekdayMonday;
    case DateTime.tuesday:
      return l10n.studentWeekdayTuesday;
    case DateTime.wednesday:
      return l10n.studentWeekdayWednesday;
    case DateTime.thursday:
      return l10n.studentWeekdayThursday;
    case DateTime.friday:
      return l10n.studentWeekdayFriday;
    case DateTime.saturday:
      return l10n.studentWeekdaySaturday;
    default:
      return l10n.studentWeekdaySunday;
  }
}

// Tên thứ ngắn: T2…CN (vi) / Mon…Sun (en)
String parentWeekdayShort(AppLocalizations l10n, int weekday) =>
    switch (weekday) {
      DateTime.monday => l10n.studentAchievementWeekdayMon,
      DateTime.tuesday => l10n.studentAchievementWeekdayTue,
      DateTime.wednesday => l10n.studentAchievementWeekdayWed,
      DateTime.thursday => l10n.studentAchievementWeekdayThu,
      DateTime.friday => l10n.studentAchievementWeekdayFri,
      DateTime.saturday => l10n.studentAchievementWeekdaySat,
      _ => l10n.studentAchievementWeekdaySun,
    };

const _viWeekdayCodes = {
  'T2': DateTime.monday,
  'T3': DateTime.tuesday,
  'T4': DateTime.wednesday,
  'T5': DateTime.thursday,
  'T6': DateTime.friday,
  'T7': DateTime.saturday,
  'CN': DateTime.sunday,
};

// BE trả schedule_summary "T3, T5 · 19:30–21:30" => đổi thứ theo locale
String localizeScheduleSummary(AppLocalizations l10n, String summary) {
  final sep = summary.indexOf(' · ');
  final daysPart = sep < 0 ? summary : summary.substring(0, sep);
  final codes = daysPart.split(',').map((e) => e.trim()).toList();
  final days = codes.map((c) => _viWeekdayCodes[c]).toList();
  // Format lạ => giữ nguyên, không đoán
  if (days.isEmpty || days.contains(null)) return summary;
  final names = days.map((d) => parentWeekdayShort(l10n, d!)).join(', ');
  return sep < 0 ? names : '$names${summary.substring(sep)}';
}
