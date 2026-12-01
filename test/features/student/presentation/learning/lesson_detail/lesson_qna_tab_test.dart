import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/result.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/student/bloc/lesson/lesson_bloc.dart';
import 'package:study/features/student/bloc/lesson/lesson_event.dart';
import 'package:study/features/student/bloc/lesson/lesson_state.dart';
import 'package:study/features/student/data/discussions/discussion_models.dart';
import 'package:study/features/student/data/discussions/discussions_repository.dart';
import 'package:study/features/student/presentation/learning/lesson_detail/lesson_detail_screen.dart';

class _LessonBloc extends MockBloc<LessonEvent, LessonState>
    implements LessonBloc {}

class _Repo extends Mock implements DiscussionsRepository {}

void main() {
  group('LessonDetailScreen Q&A tab', () {
    late _LessonBloc bloc;
    late _Repo repo;

    setUp(() {
      bloc = _LessonBloc();
      repo = _Repo();
      diContainer.registerSingleton<DiscussionsRepository>(repo);
    });

    tearDown(() => diContainer.unregister<DiscussionsRepository>());

    testWidgets('should load lesson questions only when tab opened', (
      tester,
    ) async {
      when(() => bloc.state).thenReturn(
        const LessonSuccess(
          lesson: LessonModel(id: 'lesson-1', title: 'B1'),
        ),
      );
      when(() => repo.listByLesson('lesson-1', page: 1)).thenAnswer(
        (_) async => const Result.success(
          DiscussionPage(posts: [], total: 0, page: 1, pageSize: 20),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: BlocProvider<LessonBloc>.value(
            value: bloc,
            child: const LessonDetailScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      verifyNever(() => repo.listByLesson(any(), page: any(named: 'page')));

      await tester.tap(find.text('Q&A'));
      await tester.pumpAndSettle();

      verify(() => repo.listByLesson('lesson-1', page: 1)).called(1);
      expect(
        find.text('No questions for this lesson yet. Ask the first one!'),
        findsOneWidget,
      );
    });
  });
}
