import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/student/presentation/learning/widgets/quiz/quiz_header.dart';

void main() {
  group('QuizHeader', () {
    testWidgets('should not time out when duration is 0 (unlimited)', (
      tester,
    ) async {
      var timedOut = false;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: Scaffold(
            body: QuizHeader(
              title: 'Quiz',
              duration: 0,
              totalQuestions: 3,
              onTimeUp: () => timedOut = true,
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 3));

      expect(timedOut, isFalse);
      expect(find.text('Không giới hạn'), findsOneWidget);
    });
  });
}
