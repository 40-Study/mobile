import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/course/data/models/enrollment_model.dart';
import 'package:study/features/student/presentation/learning/widgets/course_card.dart';
import 'package:study/features/student/presentation/learning/widgets/learning_cards.dart';
import 'package:study/features/student/presentation/learning/widgets/recent_learning_item.dart';

void main() {
  final sampleEnrollment = const EnrollmentModel(
    id: 'enroll-1',
    courseId: 'course-1',
    userId: 'user-1',
    progressPercentage: 50.0,
    completedLessons: 2,
    totalLessons: 6,
    course: CourseModel(
      id: 'course-1',
      title: 'Khóa học Flutter nâng cao',
      categoryName: 'Mobile',
      instructorName: 'Thầy Nam',
      totalDurationMins: 90,
    ),
  );

  final sampleEnrollmentNoInstructor = const EnrollmentModel(
    id: 'enroll-2',
    courseId: 'course-2',
    userId: 'user-1',
    progressPercentage: 20.0,
    completedLessons: 1,
    totalLessons: 5,
    course: CourseModel(
      id: 'course-2',
      title: 'Khóa học Python căn bản',
      categoryName: 'Data',
      instructorName: null,
      totalDurationMins: 60,
    ),
  );

  group('MyCourseCard Instructor Info', () {
    testWidgets('hiển thị avatar và tên giảng viên khi có thông tin', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: Scaffold(
            body: SizedBox(
              height: 240,
              child: MyCourseCard(enrollment: sampleEnrollment, onTap: () {}),
            ),
          ),
        ),
      );

      expect(find.text('Khóa học Flutter nâng cao'), findsOneWidget);
      expect(find.text('Thầy Nam'), findsOneWidget);
      expect(find.text('N'), findsOneWidget); // Initial của Nam

      final titleBottom = tester
          .getBottomLeft(find.text('Khóa học Flutter nâng cao'))
          .dy;
      final instructorTop = tester.getTopLeft(find.text('Thầy Nam')).dy;
      final progressTop = tester
          .getTopLeft(find.byType(LinearProgressIndicator))
          .dy;

      // Giảng viên nằm sau tiêu đề và ngay trên thanh tiến trình
      expect(instructorTop, greaterThan(titleBottom));
      expect(progressTop, greaterThan(instructorTop));
      expect(progressTop - instructorTop, lessThanOrEqualTo(25));
    });

    testWidgets('hiển thị Giảng viên và initial T khi instructorName là null', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: Scaffold(
            body: SizedBox(
              height: 240,
              child: MyCourseCard(
                enrollment: sampleEnrollmentNoInstructor,
                onTap: () {},
              ),
            ),
          ),
        ),
      );

      expect(find.text('Khóa học Python căn bản'), findsOneWidget);
      expect(find.text('Giảng viên'), findsOneWidget);
      expect(find.text('T'), findsOneWidget);
    });
  });

  group('ContinueLearningCard Instructor Info in Learning Tab', () {
    testWidgets('hiển thị tên giảng viên trong thẻ tiếp tục học', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: Scaffold(
            body: ContinueLearningCard(
              enrollment: sampleEnrollment,
              onContinue: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Thầy Nam'), findsOneWidget);
      expect(find.text('N'), findsOneWidget);
      expect(find.text('Bài 3 · 90 phút'), findsOneWidget);
      // Chỉ có hành động tiếp tục học nên không còn nút more
      expect(find.byIcon(Icons.more_horiz_rounded), findsNothing);
    });

    testWidgets('should call onContinue when continue button tapped', (
      tester,
    ) async {
      var continued = 0;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: Scaffold(
            body: SingleChildScrollView(
              child: ContinueLearningCard(
                enrollment: sampleEnrollment,
                onContinue: () => continued++,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Lesson 3 · 90 min'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Continue Learning'));
      expect(continued, 1);
    });
  });

  group('CourseCard Instructor Info', () {
    testWidgets('hiển thị tên giảng viên ở dòng phụ', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: Scaffold(
            body: CourseCard(enrollment: sampleEnrollment, onTap: () {}),
          ),
        ),
      );

      // Dòng phẳng: giảng viên nằm ở dòng phụ "giảng viên · số bài", không avatar
      expect(find.textContaining('Thầy Nam'), findsOneWidget);
      expect(find.text('N'), findsNothing);
    });

    testWidgets('hiển thị Giảng viên khi không có tên giảng viên', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: Scaffold(
            body: CourseCard(
              enrollment: sampleEnrollmentNoInstructor,
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.textContaining('Giảng viên'), findsOneWidget);
    });
  });

  group('RecentLearningItem Instructor Info', () {
    testWidgets('hiển thị tên giảng viên trong dòng thông tin', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: Scaffold(
            body: RecentLearningItem(
              enrollment: sampleEnrollment,
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.text('Mobile • Thầy Nam'), findsOneWidget);
    });

    testWidgets('hiển thị Giảng viên khi không có tên giảng viên', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: Scaffold(
            body: RecentLearningItem(
              enrollment: sampleEnrollmentNoInstructor,
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.text('Data • Giảng viên'), findsOneWidget);
    });
  });
}
