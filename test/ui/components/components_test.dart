import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/theme/theme.dart';
import 'package:study/theme/util.dart';
import 'package:study/ui/components/components.dart';

Widget _host(Widget child, {Brightness brightness = Brightness.light}) {
  return MaterialApp(
    home: Builder(
      builder: (context) {
        final theme = MaterialTheme(createTextTheme(context: context));
        return Theme(
          data: brightness == Brightness.dark ? theme.dark() : theme.light(),
          child: Scaffold(body: Center(child: child)),
        );
      },
    ),
  );
}

void main() {
  group('AppButton', () {
    testWidgets('should call onPressed when tapped', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _host(AppButton(label: 'Đăng nhập', onPressed: () => taps++)),
      );
      await tester.tap(find.text('Đăng nhập'));
      await tester.pumpAndSettle();
      expect(taps, 1);
    });

    testWidgets('should ignore taps while loading', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _host(AppButton(label: 'Gửi', loading: true, onPressed: () => taps++)),
      );
      expect(find.text('Gửi'), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.byType(AppButton));
      await tester.pump();
      expect(taps, 0);
    });

    testWidgets('should expose disabled state to semantics', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(const AppButton(label: 'Lưu', onPressed: null)),
      );
      expect(
        tester.getSemantics(find.byType(AppButton)),
        containsSemantics(isButton: true, isEnabled: false, label: 'Lưu'),
      );
      handle.dispose();
    });

    testWidgets('should keep tap target at least 48dp tall', (tester) async {
      await tester.pumpWidget(_host(AppButton(label: 'OK', onPressed: () {})));
      expect(
        tester.getSize(find.byType(AppButton)).height,
        greaterThanOrEqualTo(48),
      );
    });
  });

  group('AnswerTile', () {
    testWidgets('should report selected state and handle tap', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _host(
          AnswerTile(
            badge: 'B',
            state: AnswerTileState.selected,
            onTap: () => taps++,
            child: const Text('8'),
          ),
        ),
      );
      await tester.tap(find.text('8'));
      await tester.pumpAndSettle();
      expect(taps, 1);
      expect(
        tester.getSemantics(find.byType(AnswerTile)),
        containsSemantics(
          isSelected: true,
          isButton: true,
          hasTapAction: true,
          label: 'B\n8',
        ),
      );
    });
  });

  group('AppStatStrip', () {
    testWidgets('should read each stat as label and value', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 320,
            child: AppStatStrip(
              stats: [
                AppStat(value: '95%', label: 'Chuyên cần'),
                AppStat(value: '3', label: 'Bài chưa nộp'),
              ],
            ),
          ),
        ),
      );
      expect(find.bySemanticsLabel('Chuyên cần: 95%'), findsOneWidget);
      expect(find.bySemanticsLabel('Bài chưa nộp: 3'), findsOneWidget);
      handle.dispose();
    });
  });

  group('AppTokens', () {
    testWidgets('should resolve dark tokens from dark theme', (tester) async {
      late AppTokens tokens;
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (context) {
              tokens = context.tokens;
              return const SizedBox();
            },
          ),
          brightness: Brightness.dark,
        ),
      );
      expect(tokens.success, AppTokens.dark.success);
    });

    test('should lerp between light and dark', () {
      final mid = AppTokens.light.lerp(AppTokens.dark, 1);
      expect(mid.parent, AppTokens.dark.parent);
    });

    test('should map role to its accent color', () {
      final scheme = MaterialTheme.lightScheme();
      expect(
        AppTokens.light.roleColor(AppRole.student, scheme),
        scheme.primary,
      );
      expect(
        AppTokens.light.roleColor(AppRole.teacher, scheme),
        AppTokens.light.teacher,
      );
    });
  });

  group('AppEntrance', () {
    testWidgets('should end fully visible without pending timers', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(const AppEntrance(index: 5, child: Text('Hôm nay'))),
      );
      await tester.pumpAndSettle();
      final fade = tester.widget<FadeTransition>(
        find
            .ancestor(
              of: find.text('Hôm nay'),
              matching: find.byType(FadeTransition),
            )
            .first,
      );
      expect(fade.opacity.value, 1);
    });
  });
}
