import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/student/bloc/lesson/lesson_state.dart';
import 'package:study/features/student/presentation/learning/lesson_detail/widgets/lesson_article_view.dart';
import 'package:study/features/student/presentation/learning/lesson_detail/widgets/lesson_content_section.dart';

Widget _wrap(Widget child, {String locale = 'vi'}) => MaterialApp(
  locale: Locale(locale),
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: Scaffold(body: child),
);

LessonContentModel _content({
  String id = 'c1',
  String type = 'video',
  String title = 'Content',
  int duration = 0,
  String? articleBody,
}) => LessonContentModel(
  id: id,
  type: type,
  title: title,
  duration: duration,
  articleBody: articleBody,
);

LessonSuccess _state({
  String? description,
  LessonProgressModel? progress,
  List<LessonContentModel>? contents,
  bool isCompleted = false,
}) => LessonSuccess(
  lesson: LessonModel(
    id: 'lesson',
    title: 'Bài 1',
    description: description,
    progress: progress,
    contents: contents,
  ),
  isCompleted: isCompleted,
);

Future<void> _pump(
  WidgetTester tester,
  LessonSuccess state, {
  String locale = 'vi',
}) async {
  await tester.pumpWidget(
    _wrap(
      LessonContentSection(state: state, sectionNumber: 1, lessonInSection: 2),
      locale: locale,
    ),
  );
  await tester.pumpAndSettle();
}

const _fakeStrings = [
  'Mục tiêu bài học (Key Takeaways)',
  'Hiểu rõ cấu trúc và phương pháp tiếp cận các thành phần cốt lõi.',
  'Dễ học, dễ đọc',
  'Đa nền tảng',
  'Thư viện phong phú',
  'Tiến độ bài học: 65%',
];

void main() {
  group('LessonContentSection', () {
    testWidgets('should hide percent and bar when lesson has no progress', (
      tester,
    ) async {
      await _pump(tester, _state(contents: [_content()]));

      expect(find.text('Đang học'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(find.textContaining('Tiến độ bài học'), findsNothing);
      expect(find.textContaining('%'), findsNothing);
      for (final s in _fakeStrings) {
        expect(find.text(s), findsNothing, reason: s);
      }
    });

    testWidgets('should show real progress percentage from lesson.progress', (
      tester,
    ) async {
      await _pump(
        tester,
        _state(
          progress: const LessonProgressModel(progressPercentage: 40),
          contents: [_content(duration: 90)],
        ),
      );

      expect(find.text('Tiến độ bài học: 40%'), findsOneWidget);
      final bar = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(bar.value, closeTo(0.4, 1e-9));
      expect(find.text('Tổng thời lượng: 1:30'), findsOneWidget);
    });

    testWidgets('should show 100% once server marks the lesson completed', (
      tester,
    ) async {
      await _pump(
        tester,
        _state(
          progress: const LessonProgressModel(progressPercentage: 40),
          contents: [_content()],
          isCompleted: true,
        ),
      );

      expect(find.text('Tiến độ bài học: 100%'), findsOneWidget);
      expect(find.text('Tiến độ bài học: 40%'), findsNothing);
    });

    testWidgets('should show completed status in English', (tester) async {
      await _pump(
        tester,
        _state(isCompleted: true, contents: [_content()]),
        locale: 'en',
      );

      expect(find.text('Completed'), findsOneWidget);
      expect(find.text('Section 1 • Lesson 2'), findsOneWidget);
      expect(find.text('Viewed'), findsOneWidget);
      // Đã hoàn thành theo server → thanh đầy, không giữ số cũ
      final bar = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(bar.value, 1.0);
    });

    testWidgets('should show lesson description when present', (tester) async {
      await _pump(tester, _state(description: 'Mô tả thật của bài'));

      expect(find.text('Giới thiệu bài học'), findsOneWidget);
      expect(find.text('Mô tả thật của bài'), findsOneWidget);
    });

    testWidgets('should hide description block when description is empty', (
      tester,
    ) async {
      await _pump(tester, _state(description: '  '), locale: 'en');

      expect(find.text('About this lesson'), findsNothing);
      expect(find.text('This lesson has no content yet'), findsOneWidget);
    });

    testWidgets('should render article body for article content', (
      tester,
    ) async {
      await _pump(
        tester,
        _state(
          contents: [
            _content(
              type: 'article',
              title: 'Bài đọc',
              articleBody: '<p>Nội dung bài học dùng để kiểm thử.</p>',
            ),
          ],
        ),
      );

      expect(find.text('Nội dung bài học dùng để kiểm thử.'), findsOneWidget);
      expect(find.text('Bài viết'), findsOneWidget);
      expect(find.text('0:30'), findsNothing);
      for (final s in _fakeStrings) {
        expect(find.text(s), findsNothing, reason: s);
      }
    });

    testWidgets('should not render article body for non-article content', (
      tester,
    ) async {
      await _pump(
        tester,
        _state(contents: [_content(articleBody: 'Hidden body')]),
      );

      expect(find.text('Hidden body'), findsNothing);
      expect(find.byType(LessonArticleView), findsNothing);
    });

    testWidgets('should show correct type labels in English', (tester) async {
      await _pump(
        tester,
        _state(
          contents: [
            _content(id: '1', type: 'video', duration: 125),
            _content(id: '2', type: 'article'),
            _content(id: '3', type: 'exercise'),
            _content(id: '4', type: 'quiz'),
            _content(id: '5', type: 'livestream'),
          ],
        ),
        locale: 'en',
      );

      expect(find.text('Video • 2:05'), findsOneWidget);
      expect(find.text('Article'), findsOneWidget);
      expect(find.text('Exercise'), findsOneWidget);
      expect(find.text('Quiz'), findsOneWidget);
      expect(find.text('Live'), findsOneWidget);
      expect(find.text('5 parts'), findsOneWidget);
    });
  });

  group('articleBodyToPlainText', () {
    test('should convert html blocks to plain text with line breaks', () {
      expect(
        articleBodyToPlainText(
          '<h2>Tiêu đề</h2><p>Dòng 1<br>Dòng 2</p>'
          '<ul><li>A &amp; B</li><li>&lt;x&gt;</li></ul>',
        ),
        'Tiêu đề\nDòng 1\nDòng 2\n• A & B\n• <x>',
      );
    });

    test('should keep plain text line breaks unchanged', () {
      expect(articleBodyToPlainText('Một\n\nHai'), 'Một\n\nHai');
    });
  });
}
