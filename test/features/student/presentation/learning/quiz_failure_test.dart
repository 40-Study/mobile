import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/quiz/quiz_bloc.dart';
import 'package:study/features/student/bloc/quiz/quiz_event.dart';
import 'package:study/features/student/bloc/quiz/quiz_state.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/features/student/presentation/learning/widgets/quiz/quiz_view.dart';
import 'package:study/features/student/repository/student_repository.dart';

class _Repository extends Mock implements StudentRepository {}

// Bloc đã ở QuizFailure do tải bài lỗi
Future<QuizBloc> _startFailedBloc(Failure failure) async {
  final repository = _Repository();
  when(
    () => repository.startQuiz('quiz'),
  ).thenAnswer((_) async => Result.failure(failure));
  final bloc = QuizBloc(repository);
  bloc.add(const QuizStarted('quiz'));
  await bloc.stream.firstWhere((s) => s is QuizFailure);
  return bloc;
}

// Bloc đã báo lỗi nộp bài: QuizFailure (403/404) hoặc QuizReady.submitFailure
Future<QuizBloc> _submitFailedBloc(Failure failure) async {
  final repository = _Repository();
  when(() => repository.startQuiz('quiz')).thenAnswer(
    (_) async => const Result.success((
      attemptId: 'attempt',
      questions: [QuizQuestionModel(id: 'question')],
      timeLimitMinutes: 10,
    )),
  );
  when(
    () => repository.submitQuiz('quiz', 'attempt', any()),
  ).thenAnswer((_) async => Result.failure(failure));
  final bloc = QuizBloc(repository);
  bloc.add(const QuizStarted('quiz'));
  await bloc.stream.firstWhere((s) => s is QuizReady);
  bloc.add(const QuizSubmitted());
  await bloc.stream.firstWhere(
    (s) => s is QuizFailure || (s is QuizReady && s.submitFailure != null),
  );
  return bloc;
}

Future<void> _pump(
  WidgetTester tester,
  QuizBloc bloc, {
  Locale locale = const Locale('vi'),
}) {
  return tester.pumpWidget(
    MaterialApp(
      locale: locale,
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      home: BlocProvider<QuizBloc>.value(
        value: bloc,
        child: const QuizView(quizId: 'quiz', title: 'Quiz', duration: 10),
      ),
    ),
  );
}

void main() {
  group('QuizView', () {
    for (final entry in <int, String>{
      403: 'Bạn chưa ghi danh hoặc bài kiểm tra đang bị khóa.',
      404: 'Không tìm thấy bài kiểm tra.',
    }.entries) {
      testWidgets('should explain quiz HTTP ${entry.key}', (tester) async {
        final bloc = await tester.runAsync(
          () => _startFailedBloc(ServerFailure(statusCode: entry.key)),
        );
        addTearDown(bloc!.close);
        await _pump(tester, bloc);
        expect(find.text(entry.value), findsOneWidget);
      });
    }

    for (final entry in <int, String>{
      403: 'Không thể nộp bài: bạn chưa ghi danh hoặc bài kiểm tra đã bị khóa.',
      404: 'Không tìm thấy lượt làm bài để nộp. Vui lòng làm lại bài kiểm tra.',
    }.entries) {
      testWidgets('should explain submit HTTP ${entry.key} separately', (
        tester,
      ) async {
        final bloc = await tester.runAsync(
          () => _submitFailedBloc(ServerFailure(statusCode: entry.key)),
        );
        addTearDown(bloc!.close);
        await _pump(tester, bloc);
        expect(find.text(entry.value), findsOneWidget);
        // Không dùng lại câu của lúc tải bài
        expect(find.text('Không tìm thấy bài kiểm tra.'), findsNothing);
        expect(
          find.text('Bạn chưa ghi danh hoặc bài kiểm tra đang bị khóa.'),
          findsNothing,
        );
      });
    }

    testWidgets('should explain quiz locked by contest at start', (
      tester,
    ) async {
      final bloc = await tester.runAsync(
        () => _startFailedBloc(
          const ServerFailure(statusCode: 403, code: 'QUIZ_LOCKED_BY_CONTEST'),
        ),
      );
      addTearDown(bloc!.close);
      await _pump(tester, bloc);
      expect(
        find.text(
          'Bài kiểm tra này đang được dùng cho một cuộc thi. '
          'Hãy làm bài trong mục Cuộc thi.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('should retry resume without starting a new attempt', (
      tester,
    ) async {
      final repository = _Repository();
      when(
        () => repository.resumeQuiz('quiz'),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      // Tạo bloc trong runAsync như helper khác (stream chạy zone thật)
      final bloc = await tester.runAsync(() async {
        final b = QuizBloc(repository)..add(const QuizStarted('quiz'));
        await b.stream.firstWhere((s) => s is QuizFailure);
        return b;
      });
      addTearDown(bloc!.close);
      await _pump(tester, bloc);

      await tester.tap(find.byKey(const Key('quiz_error_retry')));
      await tester.runAsync(
        () => bloc.stream.firstWhere((s) => s is QuizFailure),
      );

      verify(() => repository.resumeQuiz('quiz')).called(2);
      verifyNever(() => repository.startQuiz(any()));
    });

    testWidgets('should hide retry for non-resume failures', (tester) async {
      final bloc = await tester.runAsync(
        () => _startFailedBloc(const ServerFailure(statusCode: 404)),
      );
      addTearDown(bloc!.close);
      await _pump(tester, bloc);
      expect(find.byKey(const Key('quiz_error_retry')), findsNothing);
    });

    testWidgets('should explain unknown submit failure', (tester) async {
      final bloc = await tester.runAsync(
        () => _submitFailedBloc(const UnknownFailure()),
      );
      addTearDown(bloc!.close);
      await _pump(tester, bloc);
      expect(find.text('Không thể nộp bài. Vui lòng thử lại.'), findsOneWidget);
    });

    testWidgets('should localize quiz failures in English', (tester) async {
      final loadBloc = await tester.runAsync(
        () => _startFailedBloc(const ServerFailure(statusCode: 404)),
      );
      addTearDown(loadBloc!.close);
      await _pump(tester, loadBloc, locale: const Locale('en'));
      expect(find.text('Quiz not found.'), findsOneWidget);

      final submitBloc = await tester.runAsync(
        () => _submitFailedBloc(const ServerFailure(statusCode: 404)),
      );
      addTearDown(submitBloc!.close);
      await _pump(tester, submitBloc, locale: const Locale('en'));
      expect(
        find.text(
          'This attempt could not be found, so it was not submitted. '
          'Please take the quiz again.',
        ),
        findsOneWidget,
      );
    });
  });
}
