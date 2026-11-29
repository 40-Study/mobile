import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/course/data/models/lesson_attachment.dart';
import 'package:study/features/course/repository/course_repository.dart';
import 'package:study/features/student/presentation/learning/course_detail/widgets/course_enrollment_bar.dart';
import 'package:study/features/student/presentation/learning/lesson_detail/widgets/lesson_documents_section.dart';

class _Repository extends Mock implements CourseRepository {}

Widget _wrap(Widget child) => MaterialApp(
  locale: const Locale('vi'),
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: Scaffold(body: child),
);

void main() {
  group('LessonDocumentsSection', () {
    testWidgets(
      'should show real document name type size and enabled open action',
      (tester) async {
        final repository = _Repository();
        when(() => repository.getLessonAttachments('lesson')).thenAnswer(
          (_) async => Result.success([
            LessonAttachment(
              id: 'file',
              fileName: 'Real.pdf',
              mimeType: 'application/pdf',
              fileSize: 2048,
              url: 'https://files.example/file',
              urlExpiresAt: DateTime.now().add(const Duration(hours: 1)),
            ),
          ]),
        );
        await tester.pumpWidget(
          _wrap(
            LessonDocumentsSection(lessonId: 'lesson', repository: repository),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Real.pdf'), findsOneWidget);
        expect(find.text('application/pdf • 2.0 KB'), findsOneWidget);
        expect(
          tester.widget<IconButton>(find.byType(IconButton)).onPressed,
          isNotNull,
        );
        verify(() => repository.getLessonAttachments('lesson')).called(1);
      },
    );

    for (final (failure, message) in [
      (
        const ServerFailure(statusCode: 403, code: 'LESSON_LOCKED'),
        'Hãy hoàn thành bài học bắt buộc hoặc ghi danh để xem tài liệu.',
      ),
      (
        const ServerFailure(statusCode: 403),
        'Bạn không có quyền xem tài liệu này.',
      ),
    ]) {
      testWidgets('should localize attachment error $failure and allow retry', (
        tester,
      ) async {
        final repository = _Repository();
        var calls = 0;
        when(() => repository.getLessonAttachments('lesson')).thenAnswer(
          (_) async => ++calls == 1
              ? Result.failure(failure)
              : const Result.success(<LessonAttachment>[]),
        );
        await tester.pumpWidget(
          _wrap(
            LessonDocumentsSection(lessonId: 'lesson', repository: repository),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(message), findsOneWidget);
        await tester.tap(find.text('Tải lại tài liệu'));
        await tester.pumpAndSettle();
        expect(find.text('Chưa có tài liệu'), findsOneWidget);
        expect(find.text(message), findsNothing);
      });
    }

    testWidgets(
      'should show honest empty state without sample docs for real lesson',
      (tester) async {
        await tester.pumpWidget(_wrap(const LessonDocumentsSection()));

        expect(find.text('Chưa có tài liệu'), findsOneWidget);
        expect(find.textContaining('Slide - Giới thiệu'), findsNothing);
        expect(find.text('Tải tất cả tài liệu'), findsNothing);
        expect(find.text('Đã tải'), findsNothing);
        expect(find.byIcon(Icons.download_rounded), findsNothing);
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
