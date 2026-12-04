import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/quiz/quiz_bloc.dart';
import 'package:study/features/student/bloc/quiz/quiz_event.dart';
import 'package:study/features/student/bloc/quiz/quiz_state.dart';
import 'package:study/features/student/data/models/quiz_progress.dart';
import 'package:study/features/student/data/quiz_history/quiz_history_repository.dart';
import 'package:study/features/student/presentation/learning/quiz_history/student_quiz_history_screen.dart';
import 'package:study/features/student/presentation/learning/quiz_result_screen.dart';
import 'package:study/features/student/presentation/learning/quiz_screen.dart';

class _MockQuizBloc extends MockBloc<QuizEvent, QuizState>
    implements QuizBloc {}

class _FakeRepo implements QuizHistoryRepository {
  _FakeRepo(this.pages);

  /// Trang thứ i (1-based) → kết quả; thiếu trang → lỗi mạng.
  final Map<int, ApiResult<QuizHistoryPage>> pages;
  final requested = <int>[];

  @override
  Future<ApiResult<QuizHistoryPage>> fetch({
    int page = 1,
    int pageSize = QuizHistoryRepository.defaultPageSize,
  }) async {
    requested.add(page);
    return pages[page] ?? const Result.failure(NetworkFailure());
  }
}

QuizHistoryItem _item(
  String id, {
  String title = 'Quiz vòng lặp',
  QuizAttemptMode mode = QuizAttemptMode.official,
  double? percentage = 85,
  bool? passed = true,
  DateTime? completedAt,
  bool inProgress = false,
  String? course = 'Python cơ bản',
  String? lesson = 'Bài 9',
  int? spent = 360,
}) => QuizHistoryItem(
  id: id,
  quizId: 'quiz-$id',
  mode: mode,
  quizTitle: title,
  startedAt: DateTime(2026, 12, 5, 19, 2),
  completedAt: inProgress
      ? null
      : (completedAt ?? DateTime(2026, 12, 4, 20, 41)),
  percentage: inProgress ? null : percentage,
  isPassed: inProgress ? null : passed,
  timeSpentSeconds: inProgress ? null : spent,
  lessonTitle: lesson,
  courseTitle: course,
);

ApiResult<QuizHistoryPage> _page(
  List<QuizHistoryItem> items, {
  int page = 1,
  int total = 0,
}) => Result.success(
  QuizHistoryPage(
    items: items,
    total: total == 0 ? items.length : total,
    page: page,
    pageSize: 20,
  ),
);

Future<void> _pump(WidgetTester tester, QuizHistoryRepository repo) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      home: StudentQuizHistoryScreen(
        repository: repo,
        clock: () => DateTime(2026, 12, 5, 21),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  tearDown(() => GetIt.instance.reset());

  testWidgets('nhóm theo tháng, hiện %, trạng thái và quiz độc lập', (
    tester,
  ) async {
    await _pump(
      tester,
      _FakeRepo({
        1: _page([
          _item('passed'),
          _item(
            'practice',
            mode: QuizAttemptMode.practice,
            percentage: 60,
            passed: false,
          ),
          _item(
            'failed',
            title: 'Từ vựng Unit 3',
            percentage: 45,
            passed: false,
          ),
          _item('doing', title: 'Kiểm tra hàm', inProgress: true),
          _item(
            'nov',
            title: 'Quiz làm quen',
            course: null,
            lesson: null,
            completedAt: DateTime(2026, 11, 20, 9, 30),
            spent: 180,
          ),
        ]),
      }),
    );

    expect(find.text('Tháng 12'), findsOneWidget);
    expect(find.text('Tháng 11'), findsOneWidget);
    expect(find.text('85%'), findsNWidgets(2));
    expect(find.text('60%'), findsOneWidget);
    expect(find.text('—'), findsOneWidget);
    expect(find.text('Đạt'), findsNWidgets(2));
    expect(find.text('Chưa đạt'), findsOneWidget);
    expect(find.text('Đang làm'), findsOneWidget);
    // Lượt luyện tập: nhãn Luyện tập thay vì Đạt/Chưa đạt (+1 ở chip lọc)
    expect(find.text('Luyện tập'), findsNWidgets(2));
    expect(
      find.text('Python cơ bản · Bài 9 · 04/12 20:41 · 6 phút'),
      findsNWidgets(3),
    );
    expect(find.text('Python cơ bản · Bài 9 · hôm nay 19:02'), findsOneWidget);
    expect(find.text('Quiz độc lập · 20/11 09:30 · 3 phút'), findsOneWidget);
  });

  testWidgets('lọc Luyện tập / Chính thức ngay trên máy', (tester) async {
    final repo = _FakeRepo({
      1: _page([
        _item('official', title: 'Quiz chính'),
        _item('practice', title: 'Quiz tập', mode: QuizAttemptMode.practice),
      ]),
    });
    await _pump(tester, repo);

    await tester.tap(
      find.byKey(const Key('student_quiz_history_filter_practice')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Quiz tập'), findsOneWidget);
    expect(find.text('Quiz chính'), findsNothing);

    await tester.tap(
      find.byKey(const Key('student_quiz_history_filter_official')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Quiz chính'), findsOneWidget);
    expect(find.text('Quiz tập'), findsNothing);
    expect(repo.requested, [1]);
  });

  testWidgets('Xem thêm tải trang kế và ẩn khi hết', (tester) async {
    final repo = _FakeRepo({
      1: _page([_item('p1', title: 'Trang một')], total: 21),
      2: _page([_item('p2', title: 'Trang hai')], page: 2, total: 21),
    });
    await _pump(tester, repo);

    expect(find.text('Trang hai'), findsNothing);
    await tester.tap(find.byKey(const Key('student_quiz_history_load_more')));
    await tester.pumpAndSettle();

    expect(repo.requested, [1, 2]);
    expect(find.text('Trang một'), findsOneWidget);
    expect(find.text('Trang hai'), findsOneWidget);
    expect(
      find.byKey(const Key('student_quiz_history_load_more')),
      findsNothing,
    );
  });

  testWidgets('trống khi chưa làm quiz nào', (tester) async {
    await _pump(tester, _FakeRepo({1: _page(const [])}));

    expect(find.text('Chưa làm quiz nào'), findsOneWidget);
  });

  testWidgets('lỗi → Thử lại tải lại trang đầu', (tester) async {
    final repo = _FakeRepo({});
    await _pump(tester, repo);

    expect(find.text('Không tải được lịch sử'), findsOneWidget);
    repo.pages[1] = _page([_item('a')]);
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();

    expect(repo.requested, [1, 1]);
    expect(find.text('Quiz vòng lặp'), findsOneWidget);
  });

  testWidgets('bấm lượt đã nộp → màn kết quả đúng lượt', (tester) async {
    await _pump(
      tester,
      _FakeRepo({
        1: _page([_item('done', percentage: 72.4)]),
      }),
    );

    await tester.tap(find.byKey(const Key('student_quiz_history_done')));
    await tester.pumpAndSettle();

    final result = tester.widget<QuizResultScreen>(
      find.byType(QuizResultScreen),
    );
    expect(result.quizId, 'quiz-done');
    expect(result.attemptId, 'done');
    expect(result.score, 72.4);
    expect(result.timeSpentSeconds, 360);
  });

  testWidgets('bấm lượt đang làm → mở lại quiz để làm tiếp', (tester) async {
    registerFallbackValue(const QuizStarted(''));
    final bloc = _MockQuizBloc();
    whenListen(
      bloc,
      const Stream<QuizState>.empty(),
      initialState: const QuizLoading(),
    );
    GetIt.instance.registerFactory<QuizBloc>(() => bloc);
    await _pump(
      tester,
      _FakeRepo({
        1: _page([_item('doing', inProgress: true)]),
      }),
    );

    await tester.tap(find.byKey(const Key('student_quiz_history_doing')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(QuizResultScreen), findsNothing);
    final screen = tester.widget<QuizScreen>(find.byType(QuizScreen));
    expect(screen.quizId, 'quiz-doing');
    verify(() => bloc.add(const QuizStarted('quiz-doing'))).called(1);
  });
}
