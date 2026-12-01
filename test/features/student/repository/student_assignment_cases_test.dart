import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/data/models/student_assignment.dart';

void main() {
  group('StudentAssignment', () {
    final due = DateTime.utc(2026, 12, 1);
    test('should change todo to overdue only after exact deadline', () {
      final item = StudentAssignment(id: 'a', title: 'A', dueDate: due);
      expect(
        item.statusAt(due.subtract(const Duration(microseconds: 1))),
        StudentAssignmentStatus.todo,
      );
      expect(item.statusAt(due), StudentAssignmentStatus.todo);
      expect(
        item.statusAt(due.add(const Duration(microseconds: 1))),
        StudentAssignmentStatus.overdue,
      );
    });
    test(
      'should preserve literal hostile text and normalize blank description',
      () {
        final title = List.filled(
          1000,
          'Tiếng Việt 🎓 <script>alert(1)</script>',
        ).join();
        final item = StudentAssignment.tryParse({
          'id': 'a',
          'title': title,
          'description': '  \n ',
          'end_time': 'not-a-date',
        });
        expect(item, isNotNull);
        expect(item!.title, title);
        expect(item.description, isNull);
        expect(item.dueDate, isNull);
        expect(item.statusAt(due), StudentAssignmentStatus.todo);
      },
    );
    test(
      'should read class_name and course_id, keep them through withCourse',
      () {
        final item = StudentAssignment.tryParse({
          'id': 'a',
          'title': 'A',
          'class_name': ' Lớp 10A1 ',
          'course_id': 'c1',
        })!;
        expect(item.className, 'Lớp 10A1');
        expect(item.courseId, 'c1');
        final merged = item.withCourse(courseName: 'Toán', enrollmentId: 'e1');
        expect(merged.className, 'Lớp 10A1');
        expect(merged.courseId, 'c1');
        expect(merged.courseName, 'Toán');
      },
    );
    test('should leave class fields null when absent or blank', () {
      final item = StudentAssignment.tryParse({
        'id': 'a',
        'title': 'A',
        'class_name': '  ',
      })!;
      expect(item.className, isNull);
      expect(item.courseId, isNull);
    });
    for (final field in ['score', 'max_score']) {
      test('should ignore malformed submission $field without throwing', () {
        final item = StudentAssignment.tryParse({
          'id': 'a',
          'title': 'A',
          'my_submission': {
            'id': 's',
            'status': 'graded',
            field: 'invalid-number',
          },
        });
        expect(item, isNotNull);
        final submission = item!.submission;
        expect(submission, isNotNull);
        expect(submission!.isGraded, isTrue);
        expect(
          field == 'score' ? submission.score : submission.maxScore,
          isNull,
        );
      });
      test('should parse numeric string submission $field', () {
        final item = StudentAssignment.tryParse({
          'id': 'a',
          'title': 'A',
          'my_submission': {'id': 's', 'status': 'graded', field: ' 8.5 '},
        });
        final submission = item!.submission!;
        expect(field == 'score' ? submission.score : submission.maxScore, 8.5);
      });
    }
  });
}
