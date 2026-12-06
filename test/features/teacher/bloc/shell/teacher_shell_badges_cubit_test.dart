import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/shell/teacher_shell_badges_cubit.dart';
import 'package:study/features/teacher/data/assignment_todo_api.dart';
import 'package:study/features/teacher/data/teacher_requests_api.dart';
import 'package:study/features/teacher/repository/teacher_assignment_todo_repository.dart';
import 'package:study/features/teacher/repository/teacher_requests_repository.dart';

class _Requests extends Mock implements TeacherRequestsRepository {}

class _Todo extends Mock implements TeacherAssignmentTodoRepository {}

TeacherAbsenceRequest _request(String id) =>
    TeacherAbsenceRequest({'id': id, 'status': 'pending'});

void main() {
  late _Requests requests;
  late _Todo todo;

  setUp(() {
    requests = _Requests();
    todo = _Todo();
  });

  TeacherShellBadgesCubit build() =>
      TeacherShellBadgesCubit(requests: requests, todo: todo);

  test('should start with hidden badges', () {
    final cubit = build();
    addTearDown(cubit.close);
    expect(cubit.state, const TeacherShellBadgesState());
  });

  blocTest<TeacherShellBadgesCubit, TeacherShellBadgesState>(
    'should count pending absence requests',
    setUp: () => when(
      () => requests.absenceRequests(status: 'pending'),
    ).thenAnswer((_) async => Result.success([_request('a'), _request('b')])),
    build: build,
    act: (cubit) => cubit.loadPendingAbsence(),
    expect: () => const [TeacherShellBadgesState(pendingAbsence: 2)],
  );

  blocTest<TeacherShellBadgesCubit, TeacherShellBadgesState>(
    'should reset pending absence badge to 0 on failure',
    setUp: () => when(
      () => requests.absenceRequests(status: 'pending'),
    ).thenAnswer((_) async => const Result.failure(NetworkFailure())),
    build: build,
    seed: () => const TeacherShellBadgesState(pendingAbsence: 3, todoBadge: 1),
    act: (cubit) => cubit.loadPendingAbsence(),
    expect: () => const [TeacherShellBadgesState(todoBadge: 1)],
  );

  blocTest<TeacherShellBadgesCubit, TeacherShellBadgesState>(
    'should use personal badge_count from todo count',
    setUp: () => when(() => todo.todoCount()).thenAnswer(
      (_) async => const Result.success(TeacherTodoCount(badgeCount: 7)),
    ),
    build: build,
    act: (cubit) => cubit.loadTodoBadge(),
    expect: () => const [TeacherShellBadgesState(todoBadge: 7)],
  );

  blocTest<TeacherShellBadgesCubit, TeacherShellBadgesState>(
    'should hide todo badge on failure',
    setUp: () => when(() => todo.todoCount()).thenAnswer(
      (_) async => const Result.failure(ServerFailure(statusCode: 500)),
    ),
    build: build,
    seed: () => const TeacherShellBadgesState(todoBadge: 4),
    act: (cubit) => cubit.loadTodoBadge(),
    expect: () => const [TeacherShellBadgesState()],
  );

  blocTest<TeacherShellBadgesCubit, TeacherShellBadgesState>(
    'should take fresh counts from the todo screen',
    build: build,
    act: (cubit) =>
        cubit.todoCountsChanged(const TeacherTodoCount(badgeCount: 2)),
    expect: () => const [TeacherShellBadgesState(todoBadge: 2)],
  );

  test('should ignore late responses after close', () async {
    when(
      () => todo.todoCount(),
    ).thenAnswer((_) async => const Result.success(TeacherTodoCount()));
    final cubit = build();
    final pending = cubit.loadTodoBadge();
    await cubit.close();
    await expectLater(pending, completes);
  });
}
