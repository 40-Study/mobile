import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/course/data/models/enrollment_model.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_state.dart';
import 'package:study/features/student/presentation/learning/course_detail/widgets/course_content_tab.dart';

const _state = CourseDetailSuccess(
  enrollment: EnrollmentModel(
    id: 'e1',
    courseId: 'c1',
    status: 'active',
    course: CourseModel(
      id: 'c1',
      title: 'Khoá',
      totalLessons: 12,
      sections: [
        SectionModel(id: 's1', title: 'Phần 1'),
        SectionModel(id: 's2', title: 'Phần 2'),
        SectionModel(id: 's3', title: 'Phần 3'),
      ],
    ),
  ),
);

void main() {
  group('CourseContentTab', () {
    testWidgets('should show sections then lessons in summary', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: Scaffold(
            body: CourseContentTab(state: _state, onLessonTap: (_) {}),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Placeholder order: sections trước, lessons sau
      expect(find.text('3 buổi • 12 bài học'), findsOneWidget);
    });
  });
}
