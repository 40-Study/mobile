import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/bloc/lesson/lesson_bloc.dart';
import 'package:study/features/student/bloc/lesson/lesson_event.dart';
import 'package:study/features/student/bloc/lesson/lesson_state.dart';
import 'package:study/features/student/presentation/learning/lesson_detail/widgets/lesson_content_section.dart';
import 'package:study/features/student/presentation/learning/lesson_detail/widgets/lesson_article_view.dart';

import '../support/student_it_harness.dart';
import 't4_fixture.dart';

const _lessonId = '7f1c2a9e-0000-4000-8000-000000000004';
const _lessonPath = '/api/lessons/$_lessonId';

void main() {
  group('LessonContentSection', () {
    late FakeBackend backend;

    setUp(() {
      backend = FakeBackend()
        ..reply('GET', '$_lessonPath/quizzes', 200, ok(<Object>[]));
    });

    Future<LessonBloc> pumpLesson(WidgetTester tester) async {
      final bloc = LessonBloc(await t4Repository(backend));
      addTearDown(bloc.close);
      await tester.pumpWidget(
        studentApp(
          BlocProvider.value(
            value: bloc,
            child: Scaffold(
              body: BlocBuilder<LessonBloc, LessonState>(
                builder: (context, state) => state is LessonSuccess
                    ? LessonContentSection(
                        state: state,
                        sectionNumber: 1,
                        lessonInSection: 1,
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      );
      bloc.add(const LessonStarted(_lessonId));
      await tester.pumpAndSettle();
      return bloc;
    }

    testWidgets('should render article and watched percentage from HTTP', (
      tester,
    ) async {
      backend.reply(
        'GET',
        _lessonPath,
        200,
        ok({
          'id': _lessonId,
          'title': 'Hàm số',
          'progress': {'watched_pct': '40', 'status': 'in_progress'},
          'contents': [
            {
              'id': 'article',
              'type': 'article',
              'article_body': '<p>Xin chào 🧮</p><p>Hàm số</p>',
            },
          ],
        }),
      );
      final bloc = await pumpLesson(tester);

      final request = backend.callsTo('GET', _lessonPath).single;
      expect(request.queryParameters, isEmpty);
      expect(backend.callsTo('GET', '$_lessonPath/quizzes'), hasLength(1));
      expect((bloc.state as LessonSuccess).lesson.contents!.single.title, '');
      expect(find.text('Tiến độ bài học: 40%'), findsOneWidget);
      // Parser HTML tách mỗi <p> thành một khối rich text
      Finder inArticle(String text) => find.descendant(
        of: find.byType(LessonArticleView),
        matching: find.textContaining(text, findRichText: true),
      );
      expect(inArticle('Xin chào 🧮'), findsOneWidget);
      expect(inArticle('Hàm số'), findsOneWidget);
      expectNoRenderErrors(tester);
    });

    testWidgets('should hide progress when HTTP omits optional lesson fields', (
      tester,
    ) async {
      backend.reply(
        'GET',
        _lessonPath,
        200,
        ok({'id': _lessonId, 'title': 'Bài trống'}),
      );
      final bloc = await pumpLesson(tester);

      expect(backend.callsTo('GET', _lessonPath), hasLength(1));
      expect(backend.callsTo('GET', '$_lessonPath/quizzes'), hasLength(1));
      expect((bloc.state as LessonSuccess).lesson.contents, isNull);
      expect(find.text('Đang học'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(find.byType(SelectableText), findsNothing);
      expectNoRenderErrors(tester);
    });

    testWidgets('should send played ranges and render server completion', (
      tester,
    ) async {
      backend
        ..reply(
          'GET',
          _lessonPath,
          200,
          ok({
            'id': _lessonId,
            'title': 'Bài cuối',
            'progress': {'watched_pct': 40},
          }),
        )
        ..reply(
          'PUT',
          '$_lessonPath/progress',
          200,
          ok({'status': 'completed', 'course_completed': true}),
        );
      final bloc = await pumpLesson(tester);
      bloc.add(
        const LessonCompleted(
          playedRanges: [
            [0, 90],
          ],
          durationSeconds: 100,
        ),
      );
      await tester.pumpAndSettle();

      final request = backend.callsTo('PUT', '$_lessonPath/progress').single;
      expect(request.data, {
        'status': 'completed',
        'progress_percentage': 100,
        'played_ranges': [
          [0, 90],
        ],
        'duration_seconds': 100,
      });
      final state = bloc.state as LessonSuccess;
      expect(state.isCompleted, isTrue);
      expect(state.courseCompleted, isTrue);
      expect(find.text('Tiến độ bài học: 100%'), findsOneWidget);
      expectNoRenderErrors(tester);
    });
  });
}
