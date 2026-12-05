import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/data/ai/ai_errors.dart';
import 'package:study/features/student/data/ai/code_hint_repository.dart';
import 'package:study/features/student/data/submissions/code_submission_models.dart';
import 'package:study/features/student/presentation/code_editor/code_editor_screen.dart';
import 'package:study/features/student/presentation/code_editor/cubit/code_hint_cubit.dart';

import '../../../../support/code_submission_fixtures.dart';

class _FakeHints implements CodeHintRepository {
  _FakeHints([this.reply]);

  /// Null → trả gợi ý "Gợi ý mức N".
  final ApiResult<CodeHint> Function(CodeHintRequest r)? reply;
  final requests = <CodeHintRequest>[];

  @override
  Future<ApiResult<CodeHint>> codeHint(CodeHintRequest request) async {
    requests.add(request);
    return reply?.call(request) ??
        Result.success(
          CodeHint(
            level: request.hintLevel,
            hint: 'Gợi ý mức ${request.hintLevel}',
            category: CodeHintCategory.wrongAnswer,
          ),
        );
  }
}

const _base = CodeHintRequest(
  assignmentId: 'a1',
  language: 'python',
  sourceCode: 'print(1)',
  hintLevel: 1,
);

Widget _app(Widget home) => MaterialApp(
  locale: const Locale('vi'),
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: home,
);

void main() {
  group('CodeHintCubit', () {
    test('should ask level 1 then go deeper and reuse cached levels', () async {
      final repo = _FakeHints();
      final cubit = CodeHintCubit(repo, _base);
      addTearDown(cubit.close);

      await cubit.start();
      expect(cubit.state.hint, 'Gợi ý mức 1');
      expect(cubit.state.category, CodeHintCategory.wrongAnswer);
      expect(cubit.state.canGoDeeper, isTrue);

      await cubit.deeper();
      await cubit.deeper();
      expect(cubit.state.level, 3);
      expect(cubit.state.canGoDeeper, isFalse);
      expect(repo.requests.map((r) => r.hintLevel), [1, 2, 3]);

      await cubit.select(1);
      expect(cubit.state.hint, 'Gợi ý mức 1');
      expect(repo.requests, hasLength(3));
    });

    test('should not call the server for empty code', () async {
      final repo = _FakeHints();
      final cubit = CodeHintCubit(
        repo,
        const CodeHintRequest(
          assignmentId: 'a1',
          language: 'python',
          sourceCode: '  \n',
          hintLevel: 1,
        ),
      );
      addTearDown(cubit.close);

      await cubit.start();

      expect(cubit.state.problem, CodeHintProblem.emptyCode);
      expect(repo.requests, isEmpty);
    });

    test('should report busy AI but keep the error category', () async {
      final cubit = CodeHintCubit(
        _FakeHints(
          (r) => const Result.success(
            CodeHint(level: 1, category: CodeHintCategory.syntax),
          ),
        ),
        _base,
      );
      addTearDown(cubit.close);

      await cubit.start();

      expect(cubit.state.problem, CodeHintProblem.busy);
      expect(cubit.state.category, CodeHintCategory.syntax);
      expect(cubit.state.hint, isNull);
    });
  });

  group('CodeEditorScreen hint', () {
    Future<void> pump(
      WidgetTester tester, {
      required CodeTarget target,
      required CodeHintRepository hints,
    }) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 800);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          CodeEditorScreen(
            target: target,
            title: 'Bài 3',
            problem: sampleProblem,
            repository: FakeCodeSubmissionRepository(),
            hintRepository: hints,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('code_tab_1')));
      await tester.pumpAndSettle();
    }

    testWidgets('should show hints for class assignments', (tester) async {
      final hints = _FakeHints();
      await pump(
        tester,
        target: const AssignmentCodeTarget('a1'),
        hints: hints,
      );
      await tester.enterText(
        find.byKey(const Key('code_editor_field')),
        'print(2)',
      );
      await tester.tap(find.byKey(const Key('code_hint')));
      await tester.pumpAndSettle();

      expect(find.text('Gợi ý mức 1'), findsOneWidget);
      expect(find.textContaining('Sai kết quả'), findsOneWidget);
      final first = hints.requests.single;
      expect(first.assignmentId, 'a1');
      expect(first.lessonContentId, isNull);
      expect(first.language, 'python');
      expect(first.sourceCode, 'print(2)');

      await tester.tap(find.byKey(const Key('code_hint_deeper')));
      await tester.pumpAndSettle();
      expect(find.text('Gợi ý mức 2'), findsOneWidget);
      expect(hints.requests.last.hintLevel, 2);
      expect(tester.takeException(), isNull);
    });

    testWidgets('should tell the student to slow down on rate limit', (
      tester,
    ) async {
      await pump(
        tester,
        target: const AssignmentCodeTarget('a1'),
        hints: _FakeHints((_) => Result.failure(aiRateLimitedFailure(null))),
      );
      await tester.tap(find.byKey(const Key('code_hint')));
      await tester.pumpAndSettle();

      expect(find.text('Bạn hỏi hơi nhanh'), findsOneWidget);
      expect(find.byKey(const Key('code_hint_deeper')), findsNothing);
      expect(find.byKey(const Key('code_hint_retry')), findsNothing);
    });

    testWidgets('should offer retry when the request fails', (tester) async {
      var calls = 0;
      final hints = _FakeHints(
        (r) => ++calls == 1
            ? const Result.failure(NetworkFailure())
            : Result.success(CodeHint(level: r.hintLevel, hint: 'Đã ổn')),
      );
      await pump(
        tester,
        target: const AssignmentCodeTarget('a1'),
        hints: hints,
      );
      await tester.tap(find.byKey(const Key('code_hint')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('code_hint_retry')));
      await tester.pumpAndSettle();
      expect(find.text('Đã ổn'), findsOneWidget);
    });

    testWidgets('should send lesson content id for lesson exercises', (
      tester,
    ) async {
      final hints = _FakeHints();
      await pump(
        tester,
        target: const LessonCodeTarget(
          lessonId: 'l1',
          exerciseId: 'e1',
          contentId: 'c1',
        ),
        hints: hints,
      );
      await tester.tap(find.byKey(const Key('code_hint')));
      await tester.pumpAndSettle();

      expect(hints.requests.single.lessonContentId, 'c1');
      expect(hints.requests.single.assignmentId, isNull);
    });

    testWidgets('should not offer hints in contests', (tester) async {
      await pump(
        tester,
        target: const ContestCodeTarget(contestId: 'k1', problemId: 'p1'),
        hints: _FakeHints(),
      );

      expect(find.byKey(const Key('code_hint')), findsNothing);
      // Cuộc thi giữ nút input riêng ở đáy như cũ
      expect(find.byKey(const Key('code_custom_toggle')), findsOneWidget);
    });

    testWidgets('should keep custom input reachable next to the hint', (
      tester,
    ) async {
      await pump(
        tester,
        target: const AssignmentCodeTarget('a1'),
        hints: _FakeHints(),
      );

      await tester.tap(find.byKey(const Key('code_custom_toggle')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('code_hint')), findsOneWidget);
      expect(find.text('Chạy với input riêng'), findsWidgets);
    });
  });
}
