import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/assignments/student_assignments_cubit.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/features/student/repository/student_repository.dart';

class _Repo extends Mock implements StudentRepository {}

final _now = DateTime(2026, 11, 30, 9);

const _graded = StudentAssignment(
  id: 'graded',
  title: 'graded',
  submission: StudentAssignmentSubmission(id: 's1', isGraded: true),
);
final _overdue = StudentAssignment(
  id: 'overdue',
  title: 'overdue',
  dueDate: _now.subtract(const Duration(days: 1)),
);
const _todo = StudentAssignment(id: 'todo', title: 'todo');

void main() {
  group('StudentAssignmentsCubit', () {
    late _Repo repo;

    setUp(() => repo = _Repo());

    StudentAssignmentsCubit build() =>
        StudentAssignmentsCubit(repo, clock: () => _now);

    test('initial state should be initial and empty', () {
      expect(build().state, const StudentAssignmentsState());
    });

    blocTest<StudentAssignmentsCubit, StudentAssignmentsState>(
      'should load and sort assignments by status',
      build: () {
        when(
          () => repo.getMyAssignments(),
        ).thenAnswer((_) async => Result.success([_graded, _todo, _overdue]));
        return build();
      },
      act: (c) => c.load(),
      expect: () => [
        const StudentAssignmentsState(status: StudentAssignmentsStatus.loading),
        StudentAssignmentsState(
          status: StudentAssignmentsStatus.success,
          items: [_overdue, _todo, _graded],
        ),
      ],
      verify: (c) {
        expect(c.state.byStatus(StudentAssignmentStatus.graded, _now), [
          _graded,
        ]);
      },
    );

    blocTest<StudentAssignmentsCubit, StudentAssignmentsState>(
      'should show failure when first load fails',
      build: () {
        when(
          () => repo.getMyAssignments(),
        ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
        return build();
      },
      act: (c) => c.load(),
      expect: () => [
        const StudentAssignmentsState(status: StudentAssignmentsStatus.loading),
        const StudentAssignmentsState(
          status: StudentAssignmentsStatus.failure,
          failure: NetworkFailure(),
        ),
      ],
    );

    blocTest<StudentAssignmentsCubit, StudentAssignmentsState>(
      'should keep loaded list when refresh fails',
      build: () {
        var calls = 0;
        when(() => repo.getMyAssignments()).thenAnswer(
          (_) async => calls++ == 0
              ? const Result.success([_todo])
              : const Result.failure(UnauthorizedFailure()),
        );
        return build();
      },
      act: (c) async {
        await c.load();
        await c.load();
      },
      skip: 2,
      expect: () => [
        const StudentAssignmentsState(
          status: StudentAssignmentsStatus.success,
          items: [_todo],
          failure: UnauthorizedFailure(),
        ),
      ],
    );

    test('should drop a stale response that completes last', () async {
      final slow = Completer<ApiResult<List<StudentAssignment>>>();
      var calls = 0;
      when(() => repo.getMyAssignments()).thenAnswer(
        (_) => calls++ == 0
            ? slow.future
            : Future.value(const Result.success([_todo])),
      );
      final cubit = build();

      final first = cubit.load();
      await cubit.load();
      slow.complete(const Result.success([_graded]));
      await first;

      expect(cubit.state.items, [_todo]);
      await cubit.close();
    });
  });
}
