import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/student/bloc/bookmark/course_wishlist_cubit.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_bloc.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_event.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_state.dart';
import 'package:study/features/student/bloc/lesson/lesson_bloc.dart';
import 'package:study/features/student/bloc/lesson/lesson_event.dart';
import 'package:study/features/student/bloc/lesson/lesson_state.dart';
import 'package:study/features/student/bloc/quiz/quiz_bloc.dart';
import 'package:study/features/student/bloc/quiz/quiz_event.dart';
import 'package:study/features/student/bloc/quiz/quiz_state.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/features/student/presentation/learning/course_detail/course_detail_screen.dart';
import 'package:study/features/student/presentation/learning/lesson_detail/lesson_detail_screen.dart';
import 'package:study/features/student/presentation/learning/quiz_result_screen.dart';
import 'package:study/features/student/presentation/learning/widgets/learning_failure_message.dart';
import 'package:study/features/student/presentation/learning/widgets/open_lesson_certificate.dart';
import 'package:study/features/student/repository/wishlist_repository.dart';

class _LessonBloc extends MockBloc<LessonEvent, LessonState>
    implements LessonBloc {}

class _CourseBloc extends MockBloc<CourseDetailEvent, CourseDetailState>
    implements CourseDetailBloc {}

class _QuizBloc extends MockBloc<QuizEvent, QuizState> implements QuizBloc {}

class _WishlistRepo extends Mock implements WishlistRepository {}

void main() {
  group('LessonDetailScreen', () {
    testWidgets('should report expired session as an error sentence', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: Builder(
            builder: (context) => Text(
              learningFailureMessage(context, const UnauthorizedFailure()),
            ),
          ),
        ),
      );
      expect(
        find.text('Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.'),
        findsOneWidget,
      );
    });

    testWidgets(
      'should explain missing course context without scanning enrollments',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('vi'),
            supportedLocales: appSupportedLocales,
            localizationsDelegates: appLocalizationsDelegates,
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () => openLessonCertificate(
                    context,
                    const LessonModel(id: 'lesson', title: 'Lesson'),
                  ),
                  child: const Text('Certificate'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Certificate'));
        await tester.pump();
        expect(
          find.text(
            'Không xác định được khóa học. Hãy mở chứng chỉ từ trang khóa học.',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('should hide certificate action without course context', (
      tester,
    ) async {
      const lesson = LessonModel(id: 'lesson', title: 'Lesson');
      final bloc = _LessonBloc();
      final states = StreamController<LessonState>();
      addTearDown(states.close);
      whenListen(
        bloc,
        states.stream,
        initialState: const LessonSuccess(lesson: lesson),
      );
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: BlocProvider<LessonBloc>.value(
            value: bloc,
            child: const LessonDetailScreen(),
          ),
        ),
      );
      states.add(
        const LessonSuccess(
          lesson: lesson,
          isCompleted: true,
          courseCompleted: true,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Chúc mừng!'), findsOneWidget);
      expect(find.text('Xem chứng chỉ'), findsNothing);
      expect(find.textContaining('Nhấn "Xem chứng chỉ"'), findsNothing);
    });

    testWidgets(
      'should return certificate request to course detail without IDs',
      (tester) async {
        const lesson = LessonModel(id: 'lesson', title: 'Lesson');
        final bloc = _LessonBloc();
        final states = StreamController<LessonState>();
        addTearDown(states.close);
        whenListen(
          bloc,
          states.stream,
          initialState: const LessonSuccess(lesson: lesson),
        );
        bool? popped;
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('vi'),
            supportedLocales: appSupportedLocales,
            localizationsDelegates: appLocalizationsDelegates,
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () async {
                  popped = await Navigator.of(context).push<bool>(
                    MaterialPageRoute<bool>(
                      builder: (_) => BlocProvider<LessonBloc>.value(
                        value: bloc,
                        child: const LessonDetailScreen(
                          returnCertificateRequest: true,
                        ),
                      ),
                    ),
                  );
                },
                child: const Text('Open lesson'),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Open lesson'));
        await tester.pumpAndSettle();
        states.add(
          const LessonSuccess(
            lesson: lesson,
            isCompleted: true,
            courseCompleted: true,
          ),
        );
        await tester.pumpAndSettle();

        // Course detail tự gửi CourseDetailCertificateRequested từ enrollment
        await tester.tap(find.text('Xem chứng chỉ'));
        await tester.pumpAndSettle();
        expect(popped, isTrue);
      },
    );

    testWidgets(
      'should not warn when automatic completion remains incomplete',
      (tester) async {
        const lesson = LessonModel(id: 'lesson', title: 'Lesson');
        final bloc = _LessonBloc();
        final states = StreamController<LessonState>();
        addTearDown(states.close);
        whenListen(
          bloc,
          states.stream,
          initialState: const LessonSuccess(lesson: lesson),
        );
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('vi'),
            supportedLocales: appSupportedLocales,
            localizationsDelegates: appLocalizationsDelegates,
            home: BlocProvider<LessonBloc>.value(
              value: bloc,
              child: const LessonDetailScreen(totalLessons: 2),
            ),
          ),
        );
        states.add(const LessonSuccess(lesson: lesson, isCompleting: true));
        await tester.pump();
        states.add(const LessonSuccess(lesson: lesson));
        await tester.pump();
        expect(find.textContaining('Bài học chưa hoàn thành.'), findsNothing);
      },
    );

    testWidgets('should explain when server leaves lesson incomplete', (
      tester,
    ) async {
      const lesson = LessonModel(id: 'lesson-1', title: 'Lesson');
      final bloc = _LessonBloc();
      final states = StreamController<LessonState>();
      addTearDown(states.close);
      whenListen(
        bloc,
        states.stream,
        initialState: const LessonSuccess(lesson: lesson),
      );
      var navigations = 0;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: BlocProvider<LessonBloc>.value(
            value: bloc,
            child: LessonDetailScreen(
              totalLessons: 2,
              onNavigate: (_) => navigations++,
            ),
          ),
        ),
      );
      await tester.tap(find.text('Bài tiếp theo'));
      await tester.pump();
      states.add(const LessonSuccess(lesson: lesson, isCompleting: true));
      await tester.pump();
      states.add(const LessonSuccess(lesson: lesson));
      await tester.pump();
      expect(navigations, 0);
      expect(find.textContaining('Bài học chưa hoàn thành.'), findsOneWidget);
    });

    testWidgets(
      'should wait for server completion before navigating to the next lesson',
      (tester) async {
        const lesson = LessonModel(id: 'lesson-1', title: 'Lesson');
        final bloc = _LessonBloc();
        final states = StreamController<LessonState>();
        addTearDown(states.close);
        whenListen(
          bloc,
          states.stream,
          initialState: const LessonSuccess(lesson: lesson),
        );
        final next = <int>[];
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('vi'),
            supportedLocales: appSupportedLocales,
            localizationsDelegates: appLocalizationsDelegates,
            home: BlocProvider<LessonBloc>.value(
              value: bloc,
              child: LessonDetailScreen(totalLessons: 2, onNavigate: next.add),
            ),
          ),
        );

        await tester.tap(find.text('Bài tiếp theo'));
        await tester.pump();
        expect(next, isEmpty);
        verify(() => bloc.add(const LessonCompleted())).called(1);

        states
          ..add(const LessonSuccess(lesson: lesson, isCompleting: true))
          ..add(const LessonSuccess(lesson: lesson, isCompleted: true));
        await tester.pumpAndSettle();
        expect(next, [1]);
      },
    );

    testWidgets(
      'should refresh attempts after returning from the submitted quiz',
      (tester) async {
        const lesson = LessonModel(id: 'lesson-1', title: 'Lesson');
        final lessonBloc = _LessonBloc();
        final quizBloc = _QuizBloc();
        final quizStates = StreamController<QuizState>();
        addTearDown(quizStates.close);
        when(() => lessonBloc.state).thenReturn(
          const LessonSuccess(
            lesson: lesson,
            quizzes: [QuizModel(id: 'quiz-1', title: 'Quiz')],
            quizProgressStatus: LessonQuizProgressStatus.success,
          ),
        );
        whenListen(
          quizBloc,
          quizStates.stream,
          initialState: const QuizInitial(),
        );
        diContainer.registerFactory<QuizBloc>(() => quizBloc);
        addTearDown(() => diContainer.unregister<QuizBloc>());
        final navigator = GlobalKey<NavigatorState>();

        await tester.pumpWidget(
          MaterialApp(
            navigatorKey: navigator,
            locale: const Locale('vi'),
            supportedLocales: appSupportedLocales,
            localizationsDelegates: appLocalizationsDelegates,
            home: BlocProvider<LessonBloc>.value(
              value: lessonBloc,
              child: const LessonDetailScreen(),
            ),
          ),
        );
        await tester.tap(find.text('Bài tập'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Làm bài'));
        await tester.tap(find.text('Làm bài'));
        await tester.pumpAndSettle();
        verify(() => quizBloc.add(const QuizStarted('quiz-1'))).called(1);

        quizStates.add(
          const QuizCompleted(
            attemptId: 'attempt-1',
            correctCount: 1,
            totalCount: 1,
            score: 100,
            timeLimitMinutes: 10,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(QuizResultScreen), findsOneWidget);
        verifyNever(
          () => lessonBloc.add(
            const LessonQuizProgressRefreshed(completeIfAllPassed: true),
          ),
        );

        navigator.currentState!.pop();
        await tester.pumpAndSettle();
        verify(
          () => lessonBloc.add(
            const LessonQuizProgressRefreshed(completeIfAllPassed: true),
          ),
        ).called(1);
      },
    );

    for (final enrollmentId in <String?>[null, 'enrollment-1']) {
      testWidgets('should open certificate flow from a standalone lesson '
          '(enrollmentId=$enrollmentId)', (tester) async {
        const lesson = LessonModel(id: 'lesson-1', title: 'Lesson');
        final lessonBloc = _LessonBloc();
        final courseBloc = _CourseBloc();
        final states = StreamController<LessonState>();
        addTearDown(states.close);
        whenListen(
          lessonBloc,
          states.stream,
          initialState: const LessonSuccess(lesson: lesson),
        );
        when(() => courseBloc.state).thenReturn(const CourseDetailInProgress());
        diContainer.registerFactory<CourseDetailBloc>(() => courseBloc);
        addTearDown(() => diContainer.unregister<CourseDetailBloc>());
        // Header có nút bookmark khi biết courseId
        final wishlist = _WishlistRepo();
        when(() => wishlist.changes).thenAnswer((_) => const Stream.empty());
        when(wishlist.getWishlistIds).thenAnswer((_) async => {});
        diContainer.registerFactory<CourseWishlistCubit>(
          () => CourseWishlistCubit(wishlist),
        );
        addTearDown(() => diContainer.unregister<CourseWishlistCubit>());

        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('vi'),
            supportedLocales: appSupportedLocales,
            localizationsDelegates: appLocalizationsDelegates,
            home: BlocProvider<LessonBloc>.value(
              value: lessonBloc,
              child: LessonDetailScreen(
                courseId: 'course-1',
                enrollmentId: enrollmentId,
              ),
            ),
          ),
        );
        states.add(
          const LessonSuccess(
            lesson: lesson,
            isCompleted: true,
            courseCompleted: true,
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Xem chứng chỉ'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        final detail = tester.widget<CourseDetailScreen>(
          find.byType(CourseDetailScreen),
        );
        expect(detail.openCertificate, isTrue);
        verify(
          () => courseBloc.add(
            CourseDetailStarted(
              enrollmentId ?? 'course-1',
              isEnrollment: enrollmentId != null,
            ),
          ),
        ).called(1);
      });
    }
  });
}
