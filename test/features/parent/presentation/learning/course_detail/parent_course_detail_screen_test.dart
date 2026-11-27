import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/config/preview_flags.dart';
import 'package:study/features/parent/presentation/learning/course_detail/parent_course_detail_screen.dart';
import 'package:study/features/parent/repository/parent_learning_repository_impl.dart';

void main() {
  group('ParentCourseDetailScreen', () {
    Future<void> pump(WidgetTester tester, String childId) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: ParentCourseDetailScreen(
            courseId: 'course-1',
            childName: 'An',
            childId: childId,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('should show no-data state for real child', (tester) async {
      await pump(tester, 'real-child');

      expect(
        find.text('Chưa có dữ liệu khóa học gợi ý cho con.'),
        findsOneWidget,
      );
      expect(find.textContaining('Algebra'), findsNothing);
    });

    testWidgets(
      'should label demo detail for mock child',
      (tester) async {
        await pump(tester, ParentLearningRepositoryImpl.studentMinhId);

        expect(find.textContaining('DỮ LIỆU DEMO'), findsOneWidget);
      },
      // Repo mặc định chỉ trả demo khi build bật preview
      skip: !kPreviewDataEnabled,
    );
  });
}
