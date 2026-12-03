import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/models/student_assignment.dart';
import 'package:study/features/student/data/submissions/code_languages.dart';
import 'package:study/features/student/data/submissions/code_submission_errors.dart';
import 'package:study/features/student/data/submissions/code_submission_models.dart';

void main() {
  group('CodeVerdict', () {
    test('should map assignment and contest verdict strings', () {
      expect(CodeVerdict.parse('time_limit_exceeded'), CodeVerdict.timeLimit);
      expect(CodeVerdict.parse('TIME_LIMIT'), CodeVerdict.timeLimit);
      expect(CodeVerdict.parse('MEMORY_LIMIT'), CodeVerdict.memoryLimit);
      expect(CodeVerdict.parse('JUDGING'), CodeVerdict.pending);
      expect(CodeVerdict.parse('system_error'), CodeVerdict.judgeUnavailable);
      expect(
        CodeVerdict.parse('COMPILATION_ERROR'),
        CodeVerdict.compilationError,
      );
      expect(CodeVerdict.parse('weird'), CodeVerdict.unknown);
    });
  });

  group('CodeJudgeResult', () {
    test(
      'should parse model.Submission JSON with late penalty and hidden tests',
      () {
        // Shape of model.Submission (GET /submissions/:id)
        final r = CodeJudgeResult.fromAssignment({
          'id': 's1',
          'assignment_id': 'a1',
          'user_id': 'u1',
          'language': 'python',
          'code': 'print(1)',
          'verdict': 'wrong_answer',
          'execution_time': 9,
          'memory_used': 3000,
          'test_cases_passed': 8,
          'total_test_cases': 10,
          'is_late': true,
          'score': 72,
          'late_penalty_percent': 10,
          'tests': [
            {
              'number': 1,
              'hidden': false,
              'status': 'accepted',
              'input': '1',
              'output': '1',
              'expected': '1',
              'execution_time_ms': 12,
            },
            {
              'number': 2,
              'hidden': true,
              'status': 'wrong_answer',
              'execution_time_ms': 30,
            },
          ],
          'created_at': '2026-12-06T13:16:00Z',
          'updated_at': '2026-12-06T13:16:00Z',
        })!;
        expect(r.verdict, CodeVerdict.wrongAnswer);
        expect(r.score, 72);
        expect(r.passed, 8);
        expect(r.total, 10);
        expect(r.isLate, isTrue);
        expect(r.latePenaltyPercent, 10);
        expect(r.tests[1].hidden, isTrue);
        expect(r.tests[1].input, isNull);
        expect(r.slowestMs, 30);
      },
    );

    test(
      'should take compile output from first public test for contest results',
      () {
        final r = CodeJudgeResult.fromContest({
          'id': 'r1',
          'problem_id': 'p1',
          'language': 'cpp',
          'status': 'COMPILATION_ERROR',
          'score': 0,
          'max_score': 100,
          'passed': 0,
          'total': 2,
          'execution_time_ms': 0,
          'memory_used_kb': 0,
          'tests': [
            {
              'number': 1,
              'hidden': false,
              'status': 'COMPILATION_ERROR',
              'error': 'main.cpp:6:5: error',
            },
            {'number': 2, 'hidden': true, 'status': 'COMPILATION_ERROR'},
          ],
          'created_at': '2026-12-06T13:16:00Z',
          'is_passed': false,
        })!;
        expect(r.verdict, CodeVerdict.compilationError);
        expect(r.compileOutput, 'main.cpp:6:5: error');
        expect(r.maxScore, 100);
        expect(r.isPassed, isFalse);
      },
    );
  });

  group('CodeRunOutput', () {
    test('should mark a contest sample run wrong when output differs', () {
      final raw = {
        'status': 'ACCEPTED',
        'tests': [
          {
            'number': 1,
            'hidden': false,
            'status': 'ACCEPTED',
            'output': '13\n',
            'execution_time_ms': 5,
          },
        ],
      };
      const sample = CodeSample(input: '5', expected: '12');
      expect(
        CodeRunOutput.fromContestRun(raw, sample: sample)!.verdict,
        CodeVerdict.wrongAnswer,
      );
      const same = CodeSample(input: '5', expected: '13  \n');
      expect(
        CodeRunOutput.fromContestRun(raw, sample: same)!.verdict,
        CodeVerdict.accepted,
      );
    });

    test('should parse RunCodeResponseDTO', () {
      final out = CodeRunOutput.fromAssignmentRun({
        'output': '12',
        'verdict': 'accepted',
        'exec_time': 12,
        'mem_used': 3174,
      })!;
      expect(out.verdict, CodeVerdict.accepted);
      expect(out.timeMs, 12);
      expect(out.memoryKb, 3174);
    });
  });

  group('ContestCodeSession', () {
    test('should parse session and compute best score per problem', () {
      final s = ContestCodeSession.tryParse({
        'problems': [
          {
            'id': 'p1',
            'title': 'A',
            'description': 'd',
            'difficulty': 'EASY',
            'points': 100,
            'time_limit_seconds': 1,
            'memory_limit_mb': 256,
            'samples': [
              {'input': '1', 'expected_output': '1', 'hidden': false},
            ],
          },
        ],
        'submissions': [
          {
            'id': 'x',
            'problem_id': 'p1',
            'language': 'python',
            'status': 'WRONG_ANSWER',
            'score': 50,
            'max_score': 100,
            'passed': 1,
            'total': 2,
            'execution_time_ms': 1,
            'memory_used_kb': 1,
            'tests': <Object>[],
            'created_at': '2026-12-06T13:16:00Z',
          },
          {
            'id': 'y',
            'problem_id': 'p1',
            'language': 'python',
            'status': 'ACCEPTED',
            'score': 100,
            'max_score': 100,
            'passed': 2,
            'total': 2,
            'execution_time_ms': 1,
            'memory_used_kb': 1,
            'tests': <Object>[],
            'created_at': '2026-12-06T13:17:00Z',
          },
        ],
        'started_at': '2026-12-06T13:00:00Z',
        'deadline_at': '2026-12-06T14:30:00Z',
        'finished_at': null,
        'server_time': '2026-12-06T13:20:00Z',
        'score': 100,
        'total_points': 100,
        'can_submit': true,
      })!;
      expect(s.problems.single.difficulty, 'easy');
      expect(s.problems.single.samples.single.expected, '1');
      expect(s.bestScore('p1'), 100);
      expect(s.bestScore('p2'), isNull);
      expect(s.started, isTrue);
      expect(s.finished, isFalse);
    });
  });

  group('LessonCodeExercise', () {
    test('should keep only judgeable languages and public samples', () {
      final ex = LessonCodeExercise.tryParse({
        'exercise': {
          'id': 'e1',
          'title': 'Ex',
          'description': 'd',
          'language': ['python', 'python3', 'dart', 'cpp'],
          'starter_code': 'x',
          'time_limit': 2,
          'memory_limit': 128,
          'test_cases': [
            {'input': '1', 'expected_output': '2', 'is_hidden': false},
            {'input': '3', 'is_hidden': true},
          ],
        },
      })!;
      expect(ex.problem.languages, ['python', 'cpp']);
      expect(ex.problem.samples.length, 1);
      expect(ex.lastResult, isNull);
    });
  });

  group('StudentAssignment', () {
    test('should be code only when a judgeable language is present', () {
      final code = StudentAssignment.tryParse({
        'id': 'a',
        'title': 't',
        'language': ['python'],
        'starter_code': 's',
        'time_limit': 2,
        'memory_limit': 256,
      })!;
      final essay = StudentAssignment.tryParse({
        'id': 'b',
        'title': 't',
        'language': ['text'],
      })!;
      expect(code.isCode, isTrue);
      expect(code.starterCode, 's');
      expect(essay.isCode, isFalse);
      expect(isJudgeableLanguage('json'), isFalse);
    });
  });

  group('codeErrorOf', () {
    test('should map backend codes and validation fields', () {
      expect(
        codeErrorOf(const ServerFailure(code: 'JUDGE_BUSY', statusCode: 409)),
        CodeErrorKind.judgeBusy,
      );
      expect(
        codeErrorOf(
          const ServerFailure(
            code: 'ASSIGNMENT_LATE_WINDOW_CLOSED',
            statusCode: 409,
          ),
        ),
        CodeErrorKind.lateWindowClosed,
      );
      expect(
        codeErrorOf(
          const ServerFailure(
            statusCode: 400,
            errors: [ValidationError(field: 'code', message: 'x')],
          ),
        ),
        CodeErrorKind.invalidCode,
      );
      expect(
        codeErrorOf(const ServerFailure(statusCode: 404)),
        CodeErrorKind.notFound,
      );
      expect(codeErrorOf(const NetworkFailure()), CodeErrorKind.network);
    });
  });
}
