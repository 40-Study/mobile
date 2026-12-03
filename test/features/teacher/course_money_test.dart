import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/teacher/data/teacher_preview_api.dart';
import 'package:study/features/teacher/presentation/courses/teacher_courses_screen.dart';

void main() {
  group('TeacherCoursesScreen', () {
    testWidgets('should hide every price until visibility is toggled', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: TeacherCoursesScreen(api: TeacherPreviewApi()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('•••••• đ'), findsWidgets);
      await tester.tap(find.byTooltip('Hiện số tiền'));
      await tester.pumpAndSettle();
      expect(find.textContaining('•••••• đ'), findsNothing);
      expect(find.textContaining('₫'), findsWidgets);
      await tester.tap(find.byTooltip('Ẩn số tiền'));
      await tester.pumpAndSettle();
      expect(find.textContaining('•••••• đ'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  });
}
