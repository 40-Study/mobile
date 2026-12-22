// Chủ đề mùa: classic giữ nguyên màu gốc, các cặp chữ/nền đạt WCAG AA.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/theme/theme.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void _expectAA(Color fg, Color bg, String label) {
  expect(
    _contrast(fg, bg),
    greaterThanOrEqualTo(4.5),
    reason: '$label: ${_contrast(fg, bg).toStringAsFixed(2)}:1',
  );
}

void main() {
  const theme = MaterialTheme(TextTheme());
  final seasons = AppThemeVariant.values.where((v) => v.isSeasonal);

  group('classic', () {
    test('should keep the original light and dark schemes', () {
      expect(theme.light().colorScheme, MaterialTheme.lightScheme());
      expect(theme.dark().colorScheme, MaterialTheme.darkScheme());
    });

    test('should keep original role tokens and add no scene', () {
      expect(theme.light().extension<AppTokens>(), AppTokens.light);
      expect(theme.dark().extension<AppTokens>(), AppTokens.dark);
      expect(theme.light().extension<SeasonDecor>(), isNull);
    });

    test('should keep the teal parent scheme', () {
      final parent = MaterialTheme.parentTheme(theme.light());
      expect(parent.colorScheme.primary, const Color(0xFF0F7A6E));
    });
  });

  for (final variant in seasons) {
    group(variant.name, () {
      final seasonal = MaterialTheme(const TextTheme(), variant: variant);

      for (final data in [seasonal.light(), seasonal.dark()]) {
        final cs = data.colorScheme;
        final mode = cs.brightness.name;

        test('$mode: brand pairs meet AA', () {
          _expectAA(cs.onPrimary, cs.primary, 'onPrimary');
          _expectAA(cs.onPrimaryContainer, cs.primaryContainer, 'container');
          _expectAA(cs.onSecondary, cs.secondary, 'onSecondary');
          _expectAA(
            cs.onSecondaryContainer,
            cs.secondaryContainer,
            'secondaryContainer',
          );
          _expectAA(cs.onSurface, cs.surface, 'onSurface');
          _expectAA(cs.onSurfaceVariant, cs.surface, 'onSurfaceVariant');
          _expectAA(cs.primary, cs.surfaceContainerLowest, 'primary text');
        });

        test('$mode: error and semantic tokens stay unchanged', () {
          final base = cs.brightness == Brightness.dark
              ? MaterialTheme.darkScheme()
              : MaterialTheme.lightScheme();
          expect(cs.error, base.error);
          expect(cs.errorContainer, base.errorContainer);
          final tokens = data.extension<AppTokens>()!;
          final baseTokens = cs.brightness == Brightness.dark
              ? AppTokens.dark
              : AppTokens.light;
          expect(tokens.success, baseTokens.success);
          expect(tokens.streak, baseTokens.streak);
          expect(tokens.medalGold, baseTokens.medalGold);
        });

        test('$mode: role bands meet AA', () {
          final tokens = data.extension<AppTokens>()!;
          for (final role in [AppRole.parent, AppRole.teacher]) {
            _expectAA(
              tokens.onRoleBand(role, cs),
              tokens.roleBand(role, cs),
              '${role.name} band',
            );
          }
        });

        test('$mode: header text on the sky meets AA', () {
          final decor = data.extension<SeasonDecor>()!;
          expect(decor.variant, variant);
          for (final sky in [decor.skyTop, decor.skyBottom]) {
            _expectAA(decor.onSky, sky, 'onSky');
            _expectAA(decor.onSkyMuted, sky, 'onSkyMuted');
          }
        });

        test('$mode: parent area follows the chosen theme', () {
          final parent = MaterialTheme.parentTheme(data);
          final spec = SeasonalPalettes.spec(variant, cs.brightness)!;
          final pcs = parent.colorScheme;
          expect(pcs.primary, spec.parent);
          _expectAA(pcs.onPrimary, pcs.primary, 'parent onPrimary');
          _expectAA(
            pcs.onPrimaryContainer,
            pcs.primaryContainer,
            'parent container',
          );
          expect(parent.extension<SeasonDecor>()?.variant, variant);
        });
      }
    });
  }

  // Dải slate giờ suy từ scheme: chữ phụ/chữ chính phải đọc được ở mọi chủ đề.
  group('neutral slate tokens', () {
    for (final variant in AppThemeVariant.values) {
      for (final mode in Brightness.values) {
        test('${variant.name} $mode: slate text meets AA on surfaces', () {
          final base = mode == Brightness.light
              ? MaterialTheme.lightScheme()
              : MaterialTheme.darkScheme();
          final cs = SeasonalPalettes.apply(variant, base);
          for (final bg in [cs.surface, cs.slate50, cs.surfaceCanvas]) {
            _expectAA(cs.slate500, bg, 'slate500');
            _expectAA(cs.slate700, bg, 'slate700');
            _expectAA(cs.slate900, bg, 'slate900');
          }
        });
      }
    }
  });

  test('fromName should map unknown values to classic', () {
    expect(AppThemeVariant.fromName('winter'), AppThemeVariant.winter);
    expect(AppThemeVariant.fromName('monsoon'), AppThemeVariant.classic);
    expect(AppThemeVariant.fromName(null), AppThemeVariant.classic);
  });
}
