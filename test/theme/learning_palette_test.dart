import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/features/student/presentation/learning/widgets/quiz/question_review_card.dart';
import 'package:study/theme/theme.dart';

// WCAG relative luminance / contrast ratio.
double _luminance(Color c) {
  double ch(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
}

double _contrast(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

const _review = QuizReviewItemModel(
  index: 1,
  questionId: 'q1',
  questionText: 'Lệnh nào dùng để khởi tạo một Git repo?',
  answers: [
    QuizAnswerModel(id: 'a1', answerText: 'git init'),
    QuizAnswerModel(id: 'a2', answerText: 'git start'),
  ],
  selectedAnswerIds: ['a1'],
  correctAnswerIds: ['a1'],
  isCorrect: true,
  isSkipped: false,
  pointsEarned: 1,
);

Widget _host(ThemeData theme) => MaterialApp(
  theme: theme,
  locale: const Locale('vi'),
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: const Scaffold(
    body: SingleChildScrollView(
      child: QuestionReviewCard(index: 1, reviewItem: _review),
    ),
  ),
);

void main() {
  const theme = MaterialTheme(TextTheme());

  group('LearningPalette registration', () {
    test('should be registered in light and dark themes', () {
      expect(theme.light().extension<LearningPalette>(), LearningPalette.light);
      expect(theme.dark().extension<LearningPalette>(), LearningPalette.dark);
    });

    test('should survive parent theme rebuild', () {
      expect(
        MaterialTheme.parentTheme(theme.dark()).extension<LearningPalette>(),
        LearningPalette.dark,
      );
    });

    test('should keep legacy light colors', () {
      // Màu cũ viết cứng trong widget/repository, light không đổi
      expect(LearningPalette.light.success, const Color(0xFF059669));
      expect(LearningPalette.light.goldText, const Color(0xFFB45309));
      expect(LearningPalette.light.bannerStart, const Color(0xFF3D5FC4));
    });

    test('lerp should reach the other palette at t=1', () {
      final mid = LearningPalette.light.lerp(LearningPalette.dark, 1);
      expect(mid.success, LearningPalette.dark.success);
      expect(mid.goldSurface, LearningPalette.dark.goldSurface);
      expect(mid.honorCanvasBorder, LearningPalette.dark.honorCanvasBorder);
    });
  });

  group('LearningPalette dark contrast', () {
    final surface = theme.dark().colorScheme.surface;
    final dark = LearningPalette.dark;
    final textTokens = <String, Color>{
      'success': dark.success,
      'successText': dark.successText,
      'successTextStrong': dark.successTextStrong,
      'danger': dark.danger,
      'dangerText': dark.dangerText,
      'warning': dark.warning,
      'warningText': dark.warningText,
      'info': dark.info,
      'infoStrong': dark.infoStrong,
      'tagText': dark.tagText,
      'difficultyHard': dark.difficultyHard,
      'streakAccent': dark.streakAccent,
      'goldText': dark.goldText,
      'goldTextStrong': dark.goldTextStrong,
      'goldMutedText': dark.goldMutedText,
    };

    for (final entry in textTokens.entries) {
      test('${entry.key} should meet WCAG AA on dark surface', () {
        expect(_contrast(entry.value, surface), greaterThanOrEqualTo(4.5));
      });
    }

    // Viền khay danh dự ở dark phải mờ, không phải viền trắng đặc
    test('honorCanvasBorder should be translucent on dark', () {
      expect(dark.honorCanvasBorder.a, lessThan(0.5));
    });

    test('infoFill should keep white text readable', () {
      expect(_contrast(Colors.white, dark.infoFill), greaterThanOrEqualTo(4.5));
    });
  });

  group('Widget reads LearningPalette', () {
    testWidgets('should use success color from the theme extension', (
      tester,
    ) async {
      const marker = Color(0xFFAA00AA);
      await tester.pumpWidget(
        _host(
          theme.light().copyWith(
            extensions: [
              AppTokens.light,
              LearningPalette.light.copyWith(success: marker),
            ],
          ),
        ),
      );

      final icon = tester.widget<Icon>(
        find.byIcon(Icons.check_circle_rounded).first,
      );
      expect(icon.color, marker);
    });

    testWidgets('should fall back when the extension is missing', (
      tester,
    ) async {
      await tester.pumpWidget(_host(ThemeData.dark()));

      expect(tester.takeException(), isNull);
      final icon = tester.widget<Icon>(
        find.byIcon(Icons.check_circle_rounded).first,
      );
      expect(icon.color, LearningPalette.dark.success);
    });
  });
}
