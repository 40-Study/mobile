import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/data/models/student_assignment.dart';

void main() {
  final due = DateTime.utc(2026, 12, 1, 12);
  const tick = Duration(microseconds: 1);

  StudentAssignment parse(Map<String, Object?> extra) =>
      StudentAssignment.tryParse({
        'id': 'a',
        'title': 'A',
        'end_time': due.toIso8601String(),
        ...extra,
      })!;

  group('StudentAssignment deadline', () {
    test(
      'should keep the assignment on time within grace, boundary included',
      () {
        final item = parse({'grace_period_minutes': 15});
        final graceEnd = due.add(const Duration(minutes: 15));
        expect(item.statusAt(graceEnd), StudentAssignmentStatus.todo);
        expect(
          item.statusAt(graceEnd.add(tick)),
          StudentAssignmentStatus.overdue,
        );
      },
    );

    test('should count late window from end_time, boundary included', () {
      final item = parse({
        'allow_late_submission': true,
        'max_late_days': 3,
        'grace_period_minutes': 15,
      });
      final windowEnd = due.add(const Duration(days: 3));
      expect(item.acceptsLateAt(windowEnd), isTrue);
      expect(item.acceptsLateAt(windowEnd.add(tick)), isFalse);
    });

    test('should treat max_late_days 0 as unlimited', () {
      final item = parse({'allow_late_submission': true, 'max_late_days': 0});
      expect(item.acceptsLateAt(due.add(const Duration(days: 999))), isTrue);
    });

    test('should never accept late work when late submission is off', () {
      expect(parse({'max_late_days': 3}).acceptsLateAt(due.add(tick)), isFalse);
    });

    test(
      'should fall back to no grace, no limit on missing or invalid settings',
      () {
        final item = parse({'grace_period_minutes': 'x', 'max_late_days': -1});
        expect(item.gracePeriod, Duration.zero);
        expect(item.maxLateDays, 0);
      },
    );

    test(
      'early closure overrides future deadline and grace without active extension',
      () {
        final before = due.subtract(const Duration(hours: 1));
        final item = parse({
          'closed_at': before.toIso8601String(),
          'allow_late_submission': true,
          'grace_period_minutes': 15,
        });
        expect(item.closedForSubmissionsAt(before.subtract(tick)), isFalse);
        expect(item.acceptsSubmissionAt(before), isFalse);
        expect(item.withCourse(courseName: 'Course').closedAt, before);
      },
    );

    test(
      'active personal extension bypasses early closure only until its exact expiry',
      () {
        final until = due.add(const Duration(days: 2));
        final item = parse({
          'closed_at': due.subtract(const Duration(hours: 1)).toIso8601String(),
          'extension_until': until.toIso8601String(),
          'effective_end_time': until.toIso8601String(),
          'has_extension': true,
          'allow_late_submission': true,
        });
        expect(item.acceptsSubmissionAt(until.subtract(tick)), isTrue);
        expect(item.acceptsSubmissionAt(until), isFalse);
        expect(item.withCourse(courseName: 'Course').extensionUntil, until);
      },
    );

    test(
      'approved extension still reopens closed work after teacher moves base deadline later',
      () {
        final now = due.subtract(const Duration(hours: 2));
        final until = due.subtract(const Duration(hours: 1));
        final item = parse({
          'closed_at': now.toIso8601String(),
        }).withEffectiveDeadline(until);
        expect(item.dueDate, due);
        expect(item.acceptsSubmissionAt(now), isTrue);
        expect(item.acceptsSubmissionAt(until), isFalse);
      },
    );

    test('should keep the deadline settings through withCourse', () {
      final item = parse({
        'grace_period_minutes': 15,
        'max_late_days': 3,
      }).withCourse(courseName: 'Toán');
      expect(item.gracePeriod, const Duration(minutes: 15));
      expect(item.maxLateDays, 3);
    });
  });
}
