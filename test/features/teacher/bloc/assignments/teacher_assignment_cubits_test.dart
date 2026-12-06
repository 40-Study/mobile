import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/assignments/teacher_assignment_detail_cubit.dart';
import 'package:study/features/teacher/bloc/assignments/teacher_assignment_editor_cubit.dart';
import 'package:study/features/teacher/bloc/assignments/teacher_assignment_todo_cubit.dart';
import 'package:study/features/teacher/bloc/assignments/teacher_assignments_cubit.dart';
import 'package:study/features/teacher/data/assignment_todo_api.dart';
import 'package:study/features/teacher/data/teacher_assignment_manage_api.dart';
import 'package:study/features/teacher/repository/teacher_assignment_repository.dart';
import 'package:study/features/teacher/repository/teacher_assignment_todo_repository.dart';

class _Assignments extends Mock implements TeacherAssignmentRepository {}

class _Todo extends Mock implements TeacherAssignmentTodoRepository {}

const _failure = ServerFailure(statusCode: 409, code: 'GRADES_FINALIZED');

TeacherAssignmentDetailData _detail({int awaiting = 0}) =>
    TeacherAssignmentDetailData(
      const {'id': 'a1', 'class_id': 'c1', 'is_published': true},
      roster: AssignmentRoster(
        assignment: const {},
        counts: {'awaiting_finalization': awaiting},
        items: [
          RosterRow({'student_id': 's1', 'state': 'not_submitted'}),
        ],
      ),
    );

RemindResult _reminded(List<String> ids) => RemindResult({'reminded': ids});

TeacherAssignmentTodo _todo({String scope = 'me', int badge = 2}) =>
    TeacherAssignmentTodo({'scope': scope, 'badge_count': badge});

void main() {
  late _Assignments assignments;
  late _Todo todo;

  setUpAll(() {
    registerFallbackValue(TeacherTodoScope.me);
    registerFallbackValue(TeacherFinalizeMode.accepted);
    registerFallbackValue(<String, dynamic>{});
    registerFallbackValue(<String>[]);
  });

  setUp(() {
    assignments = _Assignments();
    todo = _Todo();
  });

  group('TeacherAssignmentDetailCubit', () {
    TeacherAssignmentDetailCubit build() => TeacherAssignmentDetailCubit(
      assignments: assignments,
      assignmentId: 'a1',
    );

    setUp(() {
      when(
        () => assignments.assignmentDetail('a1'),
      ).thenAnswer((_) async => Result.success(_detail()));
    });

    test('load exposes detail and write permission fallback', () async {
      final cubit = build();
      await cubit.load();
      expect(cubit.state.load.status, TeacherLoadStatus.success);
      expect(cubit.state.data?.canWrite(true), isTrue);
      expect(cubit.state.data?.canWrite(false), isFalse);
      await cubit.close();
    });

    test(
      'remind blocks a second tap while pending, then reloads roster',
      () async {
        final completer = Completer<ApiResult<RemindResult>>();
        when(
          () => assignments.remind('a1', studentIds: any(named: 'studentIds')),
        ).thenAnswer((_) => completer.future);
        final cubit = build();
        await cubit.load();
        final first = cubit.remind(studentId: 's1');
        expect(cubit.state.busy, isTrue);
        // Bấm trùng khi đang chạy → bỏ qua, không gọi BE lần 2
        expect(await cubit.remind(), isNull);
        completer.complete(Result.success(_reminded(['s1'])));
        final result = await first;
        expect(result?.valueOrNull?.reminded, ['s1']);
        expect(cubit.state.busy, isFalse);
        await pumpEventQueue();
        verify(() => assignments.remind('a1', studentIds: ['s1'])).called(1);
        // Tải lần đầu + tải lại sau lệnh
        verify(() => assignments.assignmentDetail('a1')).called(2);
        await cubit.close();
      },
    );

    test('remind all sends no student ids', () async {
      when(
        () => assignments.remind('a1', studentIds: any(named: 'studentIds')),
      ).thenAnswer((_) async => Result.success(_reminded(['s1', 's2'])));
      final cubit = build();
      await cubit.load();
      await cubit.remind();
      verify(() => assignments.remind('a1')).called(1);
      await cubit.close();
    });

    test('failed command keeps data and does not reload', () async {
      when(
        () => assignments.zeroGrades('a1'),
      ).thenAnswer((_) async => const Result.failure(_failure));
      final cubit = build();
      await cubit.load();
      final result = await cubit.zeroGrades();
      expect(result?.errorOrNull, _failure);
      await pumpEventQueue();
      verify(() => assignments.assignmentDetail('a1')).called(1);
      expect(cubit.state.data, isNotNull);
      expect(cubit.state.busy, isFalse);
      await cubit.close();
    });

    test(
      'zero / undo / close / reopen / regrade reload after success',
      () async {
        when(() => assignments.zeroGrades('a1')).thenAnswer(
          (_) async => Result.success(
            ZeroResult({
              'affected': ['s1'],
            }),
          ),
        );
        when(
          () => assignments.undoZeroGrades('a1', ['s1']),
        ).thenAnswer((_) async => Result.success(ZeroResult({})));
        when(
          () => assignments.close('a1'),
        ).thenAnswer((_) async => const Result.success(null));
        when(
          () => assignments.reopen('a1'),
        ).thenAnswer((_) async => const Result.success(null));
        when(
          () => assignments.regrade('a1'),
        ).thenAnswer((_) async => const Result.success({'marked': 3}));
        final cubit = build();
        await cubit.load();
        expect((await cubit.zeroGrades())?.valueOrNull?.affected, ['s1']);
        await pumpEventQueue();
        await cubit.undoZero('s1');
        await pumpEventQueue();
        await cubit.closeAssignment();
        await pumpEventQueue();
        await cubit.reopen();
        await pumpEventQueue();
        expect((await cubit.regrade())?.valueOrNull?['marked'], 3);
        await pumpEventQueue();
        verify(() => assignments.assignmentDetail('a1')).called(6);
        await cubit.close();
      },
    );

    test('form/sheet commands pass payload through without locking', () async {
      final until = DateTime(2026, 12, 20, 9);
      when(
        () => assignments.extend('a1', until),
      ).thenAnswer((_) async => const Result.success(null));
      when(
        () => assignments.finalize('a1', mode: 'accepted', dryRun: true),
      ).thenAnswer((_) async => Result.success(FinalizeResult({})));
      when(
        () => assignments.approveExtension(
          'r1',
          approvedUntil: until,
          note: 'ok',
        ),
      ).thenAnswer((_) async => const Result.success(null));
      when(
        () => assignments.duplicateTargets('c1'),
      ).thenAnswer((_) async => const Result.success([]));
      final cubit = build();
      await cubit.load();
      expect((await cubit.extend(until)).isSuccess, isTrue);
      expect(
        (await cubit.finalize('accepted', dryRun: true)).isSuccess,
        isTrue,
      );
      await cubit.approveExtension('r1', until: until, note: 'ok');
      await cubit.duplicateTargets();
      expect(cubit.state.busy, isFalse);
      verify(() => assignments.duplicateTargets('c1')).called(1);
      await cubit.close();
    });

    test('publish / unpublish', () async {
      when(
        () =>
            assignments.setPublished('a1', published: any(named: 'published')),
      ).thenAnswer((_) async => const Result.success(null));
      final cubit = build();
      await cubit.load();
      await cubit.setPublished(published: true);
      await pumpEventQueue();
      await cubit.setPublished(published: false);
      verify(() => assignments.setPublished('a1', published: true)).called(1);
      verify(() => assignments.setPublished('a1', published: false)).called(1);
      await cubit.close();
    });
  });

  group('TeacherAssignmentEditorCubit', () {
    test('create adds class, type and default limits', () async {
      when(
        () => assignments.createAssignment(any()),
      ).thenAnswer((_) async => const Result.success(null));
      final cubit = TeacherAssignmentEditorCubit(
        assignments: assignments,
        classId: 'c1',
      );
      await cubit.save({'title': 'Bài'}, type: 'project');
      expect(cubit.state.isSuccess, isTrue);
      verify(
        () => assignments.createAssignment({
          'title': 'Bài',
          'class_id': 'c1',
          'type': 'project',
          'time_limit': 2,
          'memory_limit': 256,
        }),
      ).called(1);
      await cubit.close();
    });

    test('update puts only form data and ignores a double tap', () async {
      final completer = Completer<ApiResult<void>>();
      when(
        () => assignments.updateAssignment('a1', any()),
      ).thenAnswer((_) => completer.future);
      final cubit = TeacherAssignmentEditorCubit(
        assignments: assignments,
        assignmentId: 'a1',
      );
      final pending = cubit.save({'title': 'Bài'}, type: 'homework');
      await cubit.save({'title': 'Bài'}, type: 'homework');
      completer.complete(const Result.failure(_failure));
      await pending;
      expect(cubit.state.failure, _failure);
      verify(
        () => assignments.updateAssignment('a1', {'title': 'Bài'}),
      ).called(1);
      await cubit.close();
    });
  });

  group('TeacherAssignmentsCubit', () {
    test('loads overview and updates todo badge', () async {
      when(() => assignments.allAssignments(organizationId: 'o1')).thenAnswer(
        (_) async => const Result.success(TeacherAssignmentsOverview([], [])),
      );
      final cubit = TeacherAssignmentsCubit(
        assignments: assignments,
        organizationId: 'o1',
        todoBadge: 1,
      );
      await cubit.load();
      expect(cubit.state.load.hasData, isTrue);
      expect(cubit.state.todoBadge, 1);
      cubit.todoCountsChanged(const TeacherTodoCount(badgeCount: 5));
      expect(cubit.state.todoBadge, 5);
      await cubit.close();
    });
  });

  group('TeacherAssignmentTodoCubit', () {
    final counts = <TeacherTodoCount>[];

    TeacherAssignmentTodoCubit build({String? org}) =>
        TeacherAssignmentTodoCubit(
          todo: todo,
          organizationId: org,
          onCounts: counts.add,
        );

    setUp(() {
      counts.clear();
      when(
        () => todo.todo(scope: any(named: 'scope')),
      ).thenAnswer((_) async => Result.success(_todo()));
    });

    test('personal scope never asks org count and reports counts', () async {
      final cubit = build();
      await cubit.load();
      expect(cubit.state.orgAllowed, isFalse);
      expect(counts.single.badgeCount, 2);
      verifyNever(() => todo.todoCount(scope: any(named: 'scope')));
      await cubit.close();
    });

    test(
      'org owner gets the scope switch; org todo does not touch badge',
      () async {
        when(() => todo.todoCount(scope: TeacherTodoScope.org)).thenAnswer(
          (_) async => const Result.success(TeacherTodoCount(orgBadgeCount: 7)),
        );
        when(
          () => todo.todo(scope: TeacherTodoScope.org),
        ).thenAnswer((_) async => Result.success(_todo(scope: 'org')));
        final cubit = build(org: 'o1');
        await cubit.load();
        expect(cubit.state.orgAllowed, isTrue);
        expect(counts, hasLength(1));
        await cubit.setScope(TeacherTodoScope.org);
        expect(cubit.state.scope, TeacherTodoScope.org);
        expect(counts, hasLength(1));
        await cubit.close();
      },
    );

    test('non-owner (count 403) stays on my scope', () async {
      when(() => todo.todoCount(scope: TeacherTodoScope.org)).thenAnswer(
        (_) async => const Result.failure(ServerFailure(statusCode: 403)),
      );
      final cubit = build(org: 'o1');
      await cubit.load();
      expect(cubit.state.orgAllowed, isFalse);
      expect(cubit.state.scope, TeacherTodoScope.me);
      await cubit.close();
    });

    test('lost org owner mid-way falls back to my scope', () async {
      when(() => todo.todoCount(scope: TeacherTodoScope.org)).thenAnswer(
        (_) async => const Result.success(TeacherTodoCount(orgBadgeCount: 1)),
      );
      when(() => todo.todo(scope: TeacherTodoScope.org)).thenAnswer(
        (_) async => const Result.failure(ServerFailure(statusCode: 403)),
      );
      final cubit = build(org: 'o1');
      await cubit.load();
      await cubit.setScope(TeacherTodoScope.org);
      expect(cubit.state.scope, TeacherTodoScope.me);
      expect(cubit.state.orgAllowed, isFalse);
      expect(cubit.state.load.status, TeacherLoadStatus.success);
      expect(counts, hasLength(2));
      await cubit.close();
    });

    test('remind blocks a second tap and reloads after success', () async {
      final completer = Completer<ApiResult<({int reminded, int skipped})>>();
      when(() => todo.remind('a1')).thenAnswer((_) => completer.future);
      final cubit = build();
      await cubit.load();
      final first = cubit.remind('a1');
      expect(cubit.state.busy, isTrue);
      expect(await cubit.regrade('a1'), isNull);
      completer.complete(const Result.success((reminded: 3, skipped: 1)));
      expect((await first)?.valueOrNull, (reminded: 3, skipped: 1));
      await pumpEventQueue();
      verify(() => todo.todo(scope: TeacherTodoScope.me)).called(2);
      verifyNever(() => todo.regrade(any()));
      await cubit.close();
    });

    test('failed quick action still reloads (stale data)', () async {
      when(
        () => todo.decideExtension(
          'r1',
          approve: false,
          note: any(named: 'note'),
        ),
      ).thenAnswer(
        (_) async => const Result.failure(
          ServerFailure(statusCode: 409, code: 'EXTENSION_NOT_PENDING'),
        ),
      );
      final cubit = build();
      await cubit.load();
      final result = await cubit.decideExtension(
        'r1',
        approve: false,
        note: 'x',
      );
      expect(result?.errorOrNull?.code, 'EXTENSION_NOT_PENDING');
      await pumpEventQueue();
      verify(() => todo.todo(scope: TeacherTodoScope.me)).called(2);
      await cubit.close();
    });

    test('finalize sends previewed ids, drops them above 500', () async {
      when(
        () => todo.finalizeGrades(
          any(),
          mode: any(named: 'mode'),
          dryRun: any(named: 'dryRun'),
          studentIds: any(named: 'studentIds'),
        ),
      ).thenAnswer(
        (_) async => Result.success(TeacherFinalizeResult({'finalized': 2})),
      );
      final cubit = build();
      await cubit.load();
      await cubit.finalize(
        'a1',
        mode: TeacherFinalizeMode.accepted,
        studentIds: ['s1', 's2'],
      );
      verify(
        () => todo.finalizeGrades(
          'a1',
          mode: TeacherFinalizeMode.accepted,
          dryRun: false,
          studentIds: ['s1', 's2'],
        ),
      ).called(1);
      await pumpEventQueue();
      await cubit.finalize(
        'a1',
        mode: TeacherFinalizeMode.autoGraded,
        studentIds: List.generate(501, (i) => 's$i'),
      );
      verify(
        () => todo.finalizeGrades(
          'a1',
          mode: TeacherFinalizeMode.autoGraded,
          dryRun: false,
        ),
      ).called(1);
      await cubit.close();
    });
  });
}
