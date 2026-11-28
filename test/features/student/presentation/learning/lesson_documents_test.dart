import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/student/presentation/learning/course_detail/widgets/course_enrollment_bar.dart';
import 'package:study/features/student/presentation/learning/lesson_detail/widgets/lesson_documents_section.dart';

Widget _wrap(Widget child) => MaterialApp(
  locale: const Locale('vi'),
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: Scaffold(body: child),
);

void main() {
  group('LessonDocumentsSection', () {
    testWidgets(
      'should show honest empty state without sample docs for real lesson',
      (tester) async {
        await tester.pumpWidget(_wrap(const LessonDocumentsSection()));

        expect(find.text('Chưa có tài liệu cho bài học này'), findsOneWidget);
        expect(find.textContaining('Slide - Giới thiệu'), findsNothing);
        expect(find.text('Tải tất cả tài liệu'), findsNothing);
        expect(find.text('Đã tải'), findsNothing);
        expect(find.byIcon(Icons.download_rounded), findsNothing);
      },
    );

    testWidgets(
      'should label preview samples as demo and keep download disabled',
      (tester) async {
        await tester.pumpWidget(
          _wrap(const LessonDocumentsSection(showPreviewSamples: true)),
        );

        expect(find.textContaining('Dữ liệu mẫu (demo)'), findsOneWidget);
        final buttons = tester.widgetList<IconButton>(find.byType(IconButton));
        expect(buttons, isNotEmpty);
        expect(buttons.every((b) => b.onPressed == null), isTrue);

        await tester.tap(
          find.byIcon(Icons.download_rounded).first,
          warnIfMissed: false,
        );
        await tester.pump();
        expect(find.byType(SnackBar), findsNothing);
        expect(find.textContaining('Đã tải'), findsNothing);
      },
    );
  });

  group('CourseEnrollmentBar', () {
    testWidgets(
      'should disable course download button with unavailable label',
      (tester) async {
        await tester.pumpWidget(_wrap(const CourseEnrollmentBar()));

        expect(find.text('Tài liệu khóa học chưa khả dụng'), findsOneWidget);
        final button = tester.widget<ButtonStyleButton>(
          find.ancestor(
            of: find.text('Tài liệu khóa học chưa khả dụng'),
            matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
          ),
        );
        expect(button.onPressed, isNull);
      },
    );
  });
}
