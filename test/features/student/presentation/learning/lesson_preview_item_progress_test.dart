import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/student/presentation/learning/widgets/course_detail/lesson_preview_item.dart';

Widget _wrap(LessonModel lesson) => MaterialApp(
  locale: const Locale('vi'),
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: Scaffold(
    body: LessonPreviewItem(index: 0, lesson: lesson, onTap: () {}),
  ),
);

void main() {
  group('LessonPreviewItem', () {
    testWidgets('should show watched bar for partially watched lesson', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          LessonModel.fromJson({
            'id': 'l1',
            'title': 'Vòng lặp while',
            'duration_minutes': 14,
            'progress': {
              'status': 'in_progress',
              'watched_pct': 44,
              'last_position_seconds': 372,
            },
          }),
        ),
      );

      expect(find.byKey(const Key('lesson_watch_progress_l1')), findsOneWidget);
      expect(find.textContaining('Đã xem 44%'), findsOneWidget);
    });

    testWidgets('should hide bar when lesson is completed', (tester) async {
      await tester.pumpWidget(
        _wrap(
          LessonModel.fromJson({
            'id': 'l2',
            'title': 'Vòng lặp for',
            'progress': {'status': 'completed', 'watched_pct': 100},
          }),
        ),
      );

      expect(find.byKey(const Key('lesson_watch_progress_l2')), findsNothing);
    });
  });
}
