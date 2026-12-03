import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/features/student/data/submissions/code_draft_storage.dart';
import 'package:study/features/student/data/submissions/code_submission_models.dart';
import 'package:study/features/student/presentation/assignments/student_assignment_detail_screen.dart';
import 'package:study/features/student/presentation/code_editor/code_editor_screen.dart';
import 'package:study/features/student/presentation/code_editor/submission_result_screen.dart';
import 'package:study/features/student/presentation/code_editor/widgets/code_text.dart';
import 'package:study/features/student/presentation/code_editor/widgets/code_widgets.dart';

import '../../../../support/code_submission_fixtures.dart';

Widget _app(Widget home) => MaterialApp(
  locale: const Locale('vi'),
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: home,
);

// Màn điện thoại dọc, đủ cao để danh sách test dựng hết
void _phone(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 1400);
  addTearDown(tester.view.reset);
}

void main() {
  group('CodeEditorScreen', () {
    Future<FakeCodeSubmissionRepository> pump(
      WidgetTester tester, {
      FakeCodeSubmissionRepository? fake,
      CodeJudgeResult? initial,
    }) async {
      _phone(tester);
      final repo = fake ?? FakeCodeSubmissionRepository();
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => CodeEditorScreen(
                        target: const AssignmentCodeTarget('a1'),
                        title: 'Bài 3',
                        problem: sampleProblem,
                        repository: repo,
                        initialSubmission: initial,
                      ),
                    ),
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      return repo;
    }

    testWidgets('should insert quick keys at the cursor', (tester) async {
      await pump(tester);
      await tester.tap(find.byKey(const Key('code_tab_1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('code_editor_field')));
      await tester.pumpAndSettle();
      final field = tester.widget<TextField>(
        find.byKey(const Key('code_editor_field')),
      );
      field.controller!.selection = const TextSelection.collapsed(offset: 0);
      await tester.tap(find.bySemanticsLabel('Chèn {'));
      await tester.pump();
      expect(field.controller!.text.startsWith('{'), isTrue);
    });

    testWidgets('should ask before leaving with unsubmitted code', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(find.byKey(const Key('code_tab_1')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('code_editor_field')),
        'print(42)',
      );
      // Back ngay, chưa qua debounce lưu nháp
      final nav = tester.state<NavigatorState>(find.byType(Navigator));
      await nav.maybePop();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('code_confirm_ok')), findsOneWidget);
      await tester.tap(find.byKey(const Key('code_confirm_ok')));
      await tester.pumpAndSettle();
      expect(find.byType(CodeEditorScreen), findsNothing);
    });

    testWidgets('should leave directly when nothing changed', (tester) async {
      await pump(tester);
      final nav = tester.state<NavigatorState>(find.byType(Navigator));
      await nav.maybePop();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('code_confirm_ok')), findsNothing);
      expect(find.byType(CodeEditorScreen), findsNothing);
    });

    testWidgets('should show the same submit error every time', (tester) async {
      await pump(
        tester,
        fake: FakeCodeSubmissionRepository(
          submitFailure: const ServerFailure(
            code: 'JUDGE_BUSY',
            statusCode: 409,
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('code_tab_1')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('code_editor_field')),
        'print(42)',
      );
      const msg = 'Bài trước đang được chấm, chờ chút rồi gửi lại.';
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.byKey(const Key('code_submit')));
        await tester.pump();
        await tester.pump();
        expect(find.text(msg), findsOneWidget, reason: 'lần ${i + 1}');
        ScaffoldMessenger.of(
          tester.element(find.byType(CodeEditorScreen)),
        ).removeCurrentSnackBar();
        await tester.pumpAndSettle();
        expect(find.text(msg), findsNothing);
      }
    });

    testWidgets('should ask before replacing a draft with an old submission', (
      tester,
    ) async {
      final fake = FakeCodeSubmissionRepository()
        ..draft = CodeDraft(
          language: 'python',
          code: 'draft()',
          savedAt: DateTime(2026),
        );
      await pump(tester, fake: fake, initial: sampleJudgeResult);
      expect(find.byKey(const Key('code_confirm_cancel')), findsOneWidget);
      await tester.tap(find.byKey(const Key('code_confirm_cancel')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('code_tab_1')));
      await tester.pumpAndSettle();
      final field = tester.widget<TextField>(
        find.byKey(const Key('code_editor_field')),
      );
      expect(field.controller!.text, 'draft()');
    });

    testWidgets('should refuse an old submission in a removed language', (
      tester,
    ) async {
      final old = CodeJudgeResult(
        verdict: CodeVerdict.accepted,
        language: 'java',
        code: 'class Main {}',
        createdAt: DateTime(2026),
      );
      await pump(tester, initial: old);
      expect(find.text('Bài này không còn cho ngôn ngữ Java.'), findsOneWidget);
      await tester.tap(find.byKey(const Key('code_tab_1')));
      await tester.pumpAndSettle();
      final field = tester.widget<TextField>(
        find.byKey(const Key('code_editor_field')),
      );
      expect(field.controller!.text, sampleProblem.starterCode);
    });

    testWidgets('should open the result screen after submit', (tester) async {
      final repo = await pump(tester);
      await tester.tap(find.byKey(const Key('code_tab_1')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('code_editor_field')),
        'print(42)',
      );
      await tester.tap(find.byKey(const Key('code_submit')));
      await tester.pumpAndSettle();
      expect(repo.submitted.single.code, 'print(42)');
      expect(find.byType(SubmissionResultScreen), findsOneWidget);
    });
  });

  group('SubmissionResultScreen', () {
    testWidgets('should show late chip and hide details of hidden tests', (
      tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(
        _app(
          SubmissionResultScreen(
            result: sampleJudgeResult,
            repository: FakeCodeSubmissionRepository(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Wrong Answer'), findsOneWidget);
      expect(find.text('Nộp trễ −10%'), findsOneWidget);
      expect(find.text('Test ẩn'), findsOneWidget);
      // Test sai công khai mở sẵn Input / Thực tế
      expect(find.text('-6'), findsOneWidget);
      expect(find.text('72'), findsOneWidget);
    });

    testWidgets('should show compile output instead of tests', (tester) async {
      _phone(tester);
      await tester.pumpWidget(
        _app(
          SubmissionResultScreen(
            repository: FakeCodeSubmissionRepository(),
            result: const CodeJudgeResult(
              verdict: CodeVerdict.compilationError,
              language: 'python',
              compileOutput: 'SyntaxError: line 6',
              tests: [
                CodeTestResult(
                  number: 1,
                  hidden: false,
                  verdict: CodeVerdict.compilationError,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('SyntaxError: line 6'), findsOneWidget);
      expect(find.text('Test 1'), findsNothing);
    });
  });

  group('StudentAssignmentDetailScreen', () {
    testWidgets('should offer the editor only for code assignments', (
      tester,
    ) async {
      const code = StudentAssignment(
        id: 'a',
        title: 'Code',
        languages: ['python'],
      );
      await tester.pumpWidget(
        _app(const StudentAssignmentDetailScreen(assignment: code)),
      );
      expect(find.byKey(const Key('assignment_detail_solve')), findsOneWidget);
      expect(find.text('Chưa nộp bài'), findsOneWidget);

      const essay = StudentAssignment(
        id: 'b',
        title: 'Essay',
        languages: ['text'],
      );
      await tester.pumpWidget(
        _app(const StudentAssignmentDetailScreen(assignment: essay)),
      );
      expect(find.byKey(const Key('assignment_detail_solve')), findsNothing);
    });
  });

  group('code helpers', () {
    test('should find compile error line for python and gcc', () {
      expect(compileErrorLine('File "main.py", line 6\n  ^'), 6);
      expect(compileErrorLine('main.cpp:12:5: error: x'), 12);
      expect(compileErrorLine('no line'), isNull);
    });

    test('should insert tab as four spaces', () {
      final c = TextEditingController(text: 'ab')
        ..selection = const TextSelection.collapsed(offset: 1);
      insertCodeKey(c, 'Tab');
      expect(c.text, 'a    b');
      expect(c.selection.baseOffset, 5);
    });
  });
}
