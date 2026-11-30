import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/data/daily_goals_storage.dart';
import 'package:study/features/student/presentation/schedule/widgets/daily_goals_section.dart';

import '../../../../integration/student/support/student_it_harness.dart';

void main() {
  group('DailyGoalsSection', () {
    setUp(() async => DailyGoalsStorage.instance.clear());
    tearDown(DailyGoalsStorage.instance.clear);
    for (final viewport in kStudentViewports.entries) {
      for (final scale in [1.0, 1.3, 2.0]) {
        testWidgets('should fit goals ${viewport.key} scale $scale dark', (
          tester,
        ) async {
          setViewport(tester, viewport.value, textScale: scale);
          SharedPreferences.setMockInitialValues({
            'daily_goals': jsonEncode({
              '2026-12-1': [
                {'id': 'a', 'title': 'Ôn tập 🎓', 'category': 'Học tập'},
              ],
            }),
          });
          await DailyGoalsStorage.instance.init(
            await SharedPreferences.getInstance(),
          );
          await tester.pumpWidget(
            studentApp(
              Scaffold(
                body: SingleChildScrollView(
                  child: DailyGoalsSection(date: DateTime(2026, 12, 1)),
                ),
              ),
              themeMode: ThemeMode.dark,
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text('Ôn tập 🎓'), findsOneWidget);
          expectNoRenderErrors(tester);
        });
      }
    }
  });
}
