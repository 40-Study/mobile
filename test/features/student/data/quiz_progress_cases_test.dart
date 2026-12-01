import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/data/models/quiz_progress.dart';

Map<String, Object?> _row(
  String id, {
  Object? mode,
  Object? percentage = 80,
  bool passed = true,
  String? completedAt = '2026-11-20T08:00:00Z',
}) => {
  'id': id,
  'mode': mode,
  'percentage': percentage,
  'is_passed': passed,
  'completed_at': completedAt,
};

void main() {
  group('QuizAttemptMode', () {
    test('should treat missing or empty mode as official', () {
      expect(QuizAttemptMode.parse(null), QuizAttemptMode.official);
      expect(QuizAttemptMode.parse(''), QuizAttemptMode.official);
      expect(QuizAttemptMode.parse('practice'), QuizAttemptMode.practice);
      expect(QuizAttemptMode.parse('contest'), QuizAttemptMode.contest);
      expect(QuizAttemptMode.parse('weird'), QuizAttemptMode.unknown);
    });
  });

  group('QuizAttemptSummary', () {
    test('should drop unsubmitted, id-less and non-map rows', () {
      expect(QuizAttemptSummary.tryParse(_row('a', completedAt: null)), isNull);
      expect(QuizAttemptSummary.tryParse(_row('')), isNull);
      expect(QuizAttemptSummary.tryParse('oops'), isNull);
      expect(QuizAttemptSummary.tryParse(_row('a', completedAt: 'x')), isNull);
    });

    test('should parse percentage from string and default bad values to 0', () {
      expect(QuizAttemptSummary.tryParse(_row('a', percentage: '85.5'))!
          .percentage, 85.5);
      expect(QuizAttemptSummary.tryParse(_row('a', percentage: 'x'))!
          .percentage, 0);
      expect(QuizAttemptSummary.tryParse(_row('a', percentage: null))!
          .percentage, 0);
    });

    test('should count only official passed attempts toward completion', () {
      bool counts(Object? mode, bool passed) =>
          QuizAttemptSummary.tryParse(
            _row('a', mode: mode, passed: passed),
          )!.countsTowardCompletion;
      expect(counts('official', true), isTrue);
      expect(counts(null, true), isTrue);
      expect(counts('official', false), isFalse);
      expect(counts('practice', true), isFalse);
      expect(counts('contest', true), isFalse);
      expect(counts('weird', true), isFalse);
    });

    test('should round-trip through toJson', () {
      final a = QuizAttemptSummary.tryParse({
        ..._row('a', mode: 'practice', percentage: 42),
        'time_spent_seconds': 95,
      })!;
      expect(QuizAttemptSummary.tryParse(a.toJson()), a);
    });
  });

  group('QuizProgress', () {
    test('should sort newest first and prefer latest official pass', () {
      final p = QuizProgress.fromAttempts('q', [
        _row('old-pass', completedAt: '2026-11-01T00:00:00Z'),
        _row('new-fail', passed: false, completedAt: '2026-11-03T00:00:00Z'),
        _row('mid-practice', mode: 'practice', completedAt: '2026-11-02T00:00:00Z'),
        'garbage',
      ], isVerified: true);

      expect(p.attempts.map((a) => a.id), [
        'new-fail',
        'mid-practice',
        'old-pass',
      ]);
      expect(p.displayAttempt!.id, 'old-pass');
      expect(p.isCompleted, isTrue);
    });

    test('should be empty and not completed with no attempts', () {
      final p = QuizProgress.fromAttempts('q', const [], isVerified: true);
      expect(p.hasSubmitted, isFalse);
      expect(p.displayAttempt, isNull);
      expect(p.isCompleted, isFalse);
    });

    test('should never be completed when unverified (cache)', () {
      final p = QuizProgress.fromAttempts('q', [_row('a')], isVerified: true);
      expect(p.isCompleted, isTrue);
      expect(p.asUnverified().isCompleted, isFalse);
    });

    test('should show newest attempt when only practice exists', () {
      final p = QuizProgress.fromAttempts('q', [
        _row('p1', mode: 'practice', completedAt: '2026-11-01T00:00:00Z'),
        _row('p2', mode: 'practice', completedAt: '2026-11-05T00:00:00Z'),
      ], isVerified: true);
      expect(p.displayAttempt!.id, 'p2');
      expect(p.isCompleted, isFalse);
    });
  });
}
