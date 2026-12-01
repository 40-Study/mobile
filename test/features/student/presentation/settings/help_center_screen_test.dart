import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/student/presentation/settings/help_center_screen.dart';
import 'package:study/l10n/app_localizations.dart';

void main() {
  group('HelpCenterScreen', () {
    for (final language in ['vi', 'en']) {
      testWidgets(
        'should hide hotline and disable unavailable chat in $language',
        (tester) async {
          await tester.pumpWidget(
            MaterialApp(
              locale: Locale(language),
              supportedLocales: appSupportedLocales,
              localizationsDelegates: appLocalizationsDelegates,
              home: const HelpCenterScreen(),
            ),
          );
          await tester.pumpAndSettle();
          final l10n = AppLocalizations.of(
            tester.element(find.byType(HelpCenterScreen)),
          )!;
          expect(find.text('1900 xxxx xx'), findsNothing);
          expect(find.byIcon(Icons.phone_outlined), findsNothing);
          expect(find.text(l10n.studentHelpEmailAddress), findsOneWidget);
          final chat = find.text(l10n.studentHelpUnavailable);
          expect(chat, findsOneWidget);
          final ink = tester.widget<InkWell>(
            find.ancestor(of: chat, matching: find.byType(InkWell)).first,
          );
          expect(ink.onTap, isNull);
          await tester.tap(find.text(l10n.helpFaqPasswordChange));
          await tester.pump();
          expect(find.text(l10n.helpFaqPasswordChangeAnswer), findsOneWidget);
        },
      );
    }
  });
}
