import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/bloc/home/home_bloc.dart';
import 'package:study/features/student/data/models/models.dart';

final _now = DateTime(2026, 11, 30, 9);

StudentAssignment _a(
  String id, {
  DateTime? due,
  bool submitted = false,
  bool graded = false,
}) => StudentAssignment(
  id: id,
  title: id,
  dueDate: due,
  submission: submitted || graded
      ? StudentAssignmentSubmission(id: 's-$id', isGraded: graded)
      : null,
);

void main() {
  group('HomeBloc.homeAssignments', () {
    test('should hide graded and keep submitted with status', () {
      final home = HomeBloc.homeAssignments(
        pending: const [],
        mine: [
          _a('graded', graded: true),
          _a('submitted', submitted: true),
          _a('todo', due: _now.add(const Duration(days: 2))),
        ],
        now: _now,
      );

      expect(home.items.map((a) => a.id), ['todo', 'submitted']);
      expect(home.openCount, 1);
    });

    test('should order overdue, todo by due date, then submitted', () {
      final home = HomeBloc.homeAssignments(
        pending: const [],
        mine: [
          _a('submitted', submitted: true),
          _a('no-due'),
          _a('later', due: _now.add(const Duration(days: 5))),
          _a('overdue', due: _now.subtract(const Duration(days: 1))),
          _a('soon', due: _now.add(const Duration(hours: 3))),
        ],
        now: _now,
      );

      expect(home.items.map((a) => a.id), [
        'overdue',
        'soon',
        'later',
        'no-due',
        'submitted',
      ]);
      expect(home.openCount, 4);
    });

    test('should take course name and enrollment from pending list', () {
      final home = HomeBloc.homeAssignments(
        pending: const [
          AssignmentModel(
            id: 'todo',
            title: 'todo',
            courseName: 'Flutter Mobile',
            enrollmentId: 'enr-1',
          ),
        ],
        mine: [_a('todo')],
        now: _now,
      );

      expect(home.items.single.courseName, 'Flutter Mobile');
      expect(home.items.single.enrollmentId, 'enr-1');
    });

    test('should cap the list but count every open assignment', () {
      final home = HomeBloc.homeAssignments(
        pending: const [],
        mine: [for (var i = 0; i < 8; i++) _a('a$i')],
        now: _now,
      );

      expect(home.items, hasLength(HomeBloc.homeAssignmentLimit));
      expect(home.openCount, 8);
    });

    test('should fall back to pending list when my assignments fail', () {
      final home = HomeBloc.homeAssignments(
        pending: [
          AssignmentModel(
            id: 'p1',
            title: 'Pending',
            courseName: 'React',
            dueDate: _now.add(const Duration(days: 1)),
          ),
        ],
        mine: null,
        now: _now,
      );

      final item = home.items.single;
      expect(item.id, 'p1');
      expect(item.courseName, 'React');
      expect(item.statusAt(_now), StudentAssignmentStatus.todo);
      expect(item.type, 'homework');
    });
  });
}
