import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/course/data/models/enrollment_model.dart';
import 'package:study/features/student/presentation/home/widgets/continue_learning_card.dart';
import 'package:study/l10n/app_localizations.dart';

Widget _app(Widget child, {Locale locale = const Locale('vi')}) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: locale,
  home: Scaffold(body: child),
);

EnrollmentModel _enrollment({String? instructor, int completed = 4}) =>
    EnrollmentModel(
      id: 'e1',
      courseId: 'c1',
      userId: 'u1',
      enrolledAt: DateTime(2026, 1, 1),
      progressPercentage: 45,
      completedLessons: completed,
      totalLessons: 10,
      course: CourseModel(
        id: 'c1',
        title: 'Flutter thực chiến',
        instructorName: instructor,
        totalLessons: 10,
      ),
    );

void main() {
  testWidgets('thiếu tên giảng viên → ẩn tên + avatar, không "ForteX"', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(ContinueLearningCard(enrollment: _enrollment())),
    );

    expect(find.textContaining('ForteX'), findsNothing);
    expect(
      find.byKey(const ValueKey('continue_learning_instructor_avatar')),
      findsNothing,
    );
    expect(find.text('F'), findsNothing);
    expect(find.text('Bài 5'), findsOneWidget);
    expect(find.text('Tiếp tục học'), findsOneWidget);
  });

  testWidgets('có tên giảng viên → hiện tên + initial (en)', (tester) async {
    await tester.pumpWidget(
      _app(
        ContinueLearningCard(
          enrollment: _enrollment(instructor: 'Tran Van Nam'),
        ),
        locale: const Locale('en'),
      ),
    );

    expect(find.text('Continue learning'), findsOneWidget);
    expect(find.text('Lesson 5'), findsOneWidget);
    expect(find.text('Tran Van Nam'), findsOneWidget);
    expect(find.text('N'), findsOneWidget);
  });

  testWidgets('số bài kế tiếp không vượt tổng số bài', (tester) async {
    await tester.pumpWidget(
      _app(ContinueLearningCard(enrollment: _enrollment(completed: 10))),
    );
    expect(find.text('Bài 10'), findsOneWidget);
    expect(find.text('Bài 11'), findsNothing);
  });
}
