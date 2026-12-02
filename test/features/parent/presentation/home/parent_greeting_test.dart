import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/parent/presentation/home/parent_greeting.dart';
import 'package:study/l10n/app_localizations_vi.dart';

void main() {
  group('getDynamicGreeting', () {
    final l10n = AppLocalizationsVi();
    String at(int hour) =>
        getDynamicGreeting(l10n, 'A', now: DateTime(2026, 12, 3, hour));

    test('should greet evening after midnight before 5h', () {
      expect(at(1), contains(l10n.goodEvening));
      expect(at(4), contains(l10n.goodEvening));
    });

    test('should greet by time of day for the rest of the day', () {
      expect(at(5), contains(l10n.goodMorning));
      expect(at(11), contains(l10n.goodAfternoon));
      expect(at(18), contains(l10n.goodEvening));
    });
  });
}
