import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/data/models/student_assignment.dart';
import 'package:study/features/student/presentation/assignments/student_assignment_detail_screen.dart';
import 'package:study/l10n/app_localizations.dart';

import '../../../../integration/student/support/student_it_harness.dart';

void main() {
  group('StudentAssignmentDetailScreen', () {
    for (final viewport in kStudentViewports.entries) {
      for (final scale in [1.0, 1.3, 2.0]) {
        for (final locale in const [Locale('vi'), Locale('en')]) {
          testWidgets('should fit detail ${viewport.key} scale $scale '
              '${locale.languageCode} dark', (tester) async {
            setViewport(tester, viewport.value, textScale: scale);
            final text = List.filled(
              100,
              'Tiếng Việt 🎓 <script>alert(1)</script>',
            ).join(' ');
            await tester.pumpWidget(
              studentApp(
                StudentAssignmentDetailScreen(
                  assignment: StudentAssignment(
                    id: 'a',
                    title: text,
                    description: text,
                  ),
                ),
                locale: locale,
                themeMode: ThemeMode.dark,
              ),
            );
            await tester.pumpAndSettle();
            expect(
              find.text(
                lookupAppLocalizations(locale).studentAssignmentDetailTitle,
              ),
              findsOneWidget,
            );
            expect(find.text(text), findsWidgets);
            // Tiêu đề 4000 ký tự ở màn 320 + chữ 2.0 cao > 20000px: cần cuộn
            // nhiều hơn mặc định 50 lần; SelectableText có Scrollable riêng.
            await tester.scrollUntilVisible(
              find.byType(SelectableText),
              400,
              scrollable: find.byType(Scrollable).first,
              maxScrolls: 300,
            );
            expect(
              tester.widget<SelectableText>(find.byType(SelectableText)).data,
              text,
            );
            expectNoRenderErrors(tester);
          });
        }
      }
    }
  });
}
