import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/presentation/learning/quiz_focus/quiz_focus_header.dart';
import 'package:study/l10n/app_localizations.dart';

Widget _wrap(Widget child) => MaterialApp(
  locale: const Locale('vi'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

void main() {
  group('QuizFocusHeader', () {
    testWidgets('should show "Không giới hạn" and never time out', (
      tester,
    ) async {
      var timedOut = false;
      await tester.pumpWidget(
        _wrap(
          QuizFocusHeader(
            duration: 0,
            totalQuestions: 3,
            answered: const {},
            onTimeUp: () => timedOut = true,
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 5));

      expect(find.text('Không giới hạn'), findsOneWidget);
      expect(find.textContaining(':'), findsNothing);
      expect(timedOut, isFalse);
    });

    testWidgets('should count down when quiz has a time limit', (tester) async {
      await tester.pumpWidget(
        _wrap(
          QuizFocusHeader(
            duration: 1,
            totalQuestions: 3,
            answered: const {},
            onTimeUp: () {},
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('00:59'), findsOneWidget);
      expect(find.text('Không giới hạn'), findsNothing);
    });
  });
}
