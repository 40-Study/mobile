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
