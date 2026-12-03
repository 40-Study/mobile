import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/parent/presentation/schedule/widgets/parent_weekday_names.dart';
import 'package:study/l10n/app_localizations_en.dart';
import 'package:study/l10n/app_localizations_vi.dart';

void main() {
  group('localizeScheduleSummary', () {
    final en = AppLocalizationsEn();

    test('should translate Vietnamese weekday codes and keep the time', () {
      expect(
        localizeScheduleSummary(en, 'T3, T5 · 19:30–21:30'),
        '${en.studentAchievementWeekdayTue}, '
        '${en.studentAchievementWeekdayThu} · 19:30–21:30',
      );
    });

    test('should map CN to Sunday when there is no time part', () {
      expect(
        localizeScheduleSummary(en, 'T7, CN'),
        '${en.studentAchievementWeekdaySat}, '
        '${en.studentAchievementWeekdaySun}',
      );
    });

    test('should return the summary unchanged when a token is unknown', () {
      const raw = 'Thứ 3 · 19:30–21:30';
      expect(localizeScheduleSummary(en, raw), raw);
    });

    test('should keep Vietnamese codes for the Vietnamese locale', () {
      const raw = 'T2, T4, T6 · 19:00–21:00';
      expect(localizeScheduleSummary(AppLocalizationsVi(), raw), raw);
    });
  });
}
