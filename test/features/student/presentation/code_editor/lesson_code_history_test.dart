import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/student/data/submissions/code_submission_models.dart';
import 'package:study/features/student/presentation/code_editor/code_editor_screen.dart';
import 'package:study/features/student/presentation/code_editor/lesson_submission_detail_screen.dart';
import 'package:study/features/student/presentation/code_editor/submission_history_screen.dart';

import '../../../../support/code_submission_fixtures.dart';

Widget _app(Widget home) => MaterialApp(
  locale: const Locale('vi'),
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: home,
);

void _phone(WidgetTester tester, {double height = 1400}) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(390, height);
  addTearDown(tester.view.reset);
}

const _target = LessonCodeTarget(lessonId: 'l1', exerciseId: 'e1');

CodeJudgeResult _sub(int i, {CodeVerdict v = CodeVerdict.wrongAnswer}) =>
    CodeJudgeResult(
      id: 's$i',
      verdict: v,
      language: 'python',
      code: 'print($i)',
      score: 70,
      passed: 7,
      total: 10,
      timeMs: 48,
      memoryKb: 12288,
      createdAt: DateTime(2026, 12, 5, 20, 30),
    );

CodeHistoryPage _page(int page, List<CodeJudgeResult> items, int total) =>
    CodeHistoryPage(items: items, total: total, page: page, pageSize: 20);

void main() {
  testWidgets('should list lesson submissions with percent and pass rule', (
    tester,
  ) async {
    _phone(tester);
    final repo = FakeCodeSubmissionRepository()
      ..lessonPages = {
        1: _page(1, [_sub(1)], 1),
      };
    await tester.pumpWidget(
      _app(
        SubmissionHistoryScreen(
          target: _target,
          exerciseTitle: 'Bài 9',
          passPercentage: 80,
          repository: repo,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(repo.lessonHistoryCalls.single, (exerciseId: 'e1', page: 1));
    expect(find.text('Bài 9 · đạt khi đúng từ 80% test'), findsOneWidget);
    expect(find.text('Wrong Answer'), findsOneWidget);
    expect(find.text('70%'), findsOneWidget);
    expect(find.text('20:30 05/12 · Python 3 · 7/10 test'), findsOneWidget);
  });

  testWidgets('should show the empty state', (tester) async {
    _phone(tester);
    await tester.pumpWidget(
      _app(
        SubmissionHistoryScreen(
          target: _target,
          repository: FakeCodeSubmissionRepository(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('lesson_history_empty')), findsOneWidget);
    expect(find.text('Chưa nộp lần nào'), findsOneWidget);
    expect(find.text('Các lần nộp bài này sẽ hiện ở đây.'), findsOneWidget);
  });

  testWidgets('should load the next page when scrolled to the end', (
    tester,
  ) async {
    _phone(tester, height: 800);
    final repo = FakeCodeSubmissionRepository()
      ..lessonPages = {
        1: _page(1, [for (var i = 0; i < 20; i++) _sub(i)], 25),
        2: _page(2, [for (var i = 20; i < 25; i++) _sub(i)], 25),
      };
    await tester.pumpWidget(
      _app(SubmissionHistoryScreen(target: _target, repository: repo)),
    );
    await tester.pumpAndSettle();
    expect(repo.lessonHistoryCalls.map((c) => c.page), [1]);

    await tester.drag(
      find.byKey(const Key('lesson_submission_history')),
      const Offset(0, -3000),
    );
    await tester.pumpAndSettle();

    expect(repo.lessonHistoryCalls.map((c) => c.page), [1, 2]);
  });

  testWidgets('should show submission detail and return it to reopen', (
    tester,
  ) async {
    _phone(tester);
    CodeJudgeResult? popped;
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              popped = await Navigator.of(context).push<CodeJudgeResult>(
                MaterialPageRoute(
                  builder: (_) => LessonSubmissionDetailScreen(
                    result: _sub(1).copyWithError('Line 2: NameError'),
                  ),
                ),
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Wrong Answer · 7/10 test (70%)'), findsOneWidget);
    expect(find.text('48 ms · 12 MB'), findsOneWidget);
    expect(find.text('20:30 05/12 · Python 3'), findsOneWidget);
    expect(find.text('Line 2: NameError'), findsOneWidget);
    expect(find.text('print(1)'), findsOneWidget);

    await tester.tap(find.byKey(const Key('lesson_submission_reopen')));
    await tester.pumpAndSettle();
    expect(popped?.id, 's1');
  });

  testWidgets('should open lesson history from the editor and reopen code', (
    tester,
  ) async {
    _phone(tester);
    final repo = FakeCodeSubmissionRepository()
      ..lessonPages = {
        1: _page(1, [_sub(1)], 1),
      };
    await tester.pumpWidget(
      _app(CodeEditorScreen(target: _target, title: 'Bài 9', repository: repo)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('code_open_history')));
    await tester.pumpAndSettle();
    expect(repo.lessonHistoryCalls.single.exerciseId, 'e1');

    await tester.tap(find.text('Wrong Answer'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('lesson_submission_reopen')));
    await tester.pumpAndSettle();

    // Về lại editor với code của lượt nộp
    await tester.tap(find.byKey(const Key('code_tab_1')));
    await tester.pumpAndSettle();
    final field = tester.widget<TextField>(
      find.byKey(const Key('code_editor_field')),
    );
    expect(field.controller!.text, 'print(1)');
  });

  testWidgets('should not offer history in contests', (tester) async {
    _phone(tester);
    await tester.pumpWidget(
      _app(
        CodeEditorScreen(
          target: const ContestCodeTarget(contestId: 'c1', problemId: 'p1'),
          title: 'Bài A',
          problem: sampleProblem,
          repository: FakeCodeSubmissionRepository(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('code_open_history')), findsNothing);
  });
}

extension on CodeJudgeResult {
  CodeJudgeResult copyWithError(String error) => CodeJudgeResult(
    id: id,
    verdict: verdict,
    language: language,
    code: code,
    score: score,
    passed: passed,
    total: total,
    timeMs: timeMs,
    memoryKb: memoryKb,
    createdAt: createdAt,
    errorMessage: error,
  );
}
