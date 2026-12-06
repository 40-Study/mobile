import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/common/teacher_load_state.dart';
import 'package:study/features/teacher/bloc/home/teacher_home_cubit.dart';
import 'package:study/features/teacher/data/assignment_todo_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_requests_api.dart';
import 'package:study/features/teacher/repository/teacher_assignment_todo_repository.dart';
import 'package:study/features/teacher/repository/teacher_home_repository.dart';
import 'package:study/features/teacher/repository/teacher_requests_repository.dart';

class _Home extends Mock implements TeacherHomeRepository {}

class _Requests extends Mock implements TeacherRequestsRepository {}

class _Todo extends Mock implements TeacherAssignmentTodoRepository {}

final _classA = TeacherClassData({'id': 'class-a', 'name': 'Lớp A'});
final _day = DateTime(2026, 12, 6);

TeacherOccurrence _session(String id, String status) => TeacherOccurrence(
  json: {
    'session_id': id,
    'status': status,
    'start_time': '08:00',
    'end_time': '09:00',
  },
  date: _day,
  classData: _classA,
);

final _scheduled = _session('s1', 'scheduled');
final _cancelled = _session('s2', 'cancelled');
final _inScope = TeacherAbsenceRequest({'id': 'r1', 'class_id': 'class-a'});
final _outOfScope = TeacherAbsenceRequest({'id': 'r2', 'class_id': 'other'});
const _liveInScope = <String, dynamic>{'id': 'l1', 'class_id': 'class-a'};
const _liveOther = <String, dynamic>{'id': 'l2', 'class_id': 'other'};
const _livePersonal = <String, dynamic>{'id': 'l3', 'class_id': null};
const _todoCount = TeacherTodoCount(badgeCount: 3);
const _failure = ServerFailure(code: 'CLASS_ARCHIVED', statusCode: 409);

void main() {
  late _Home home;
  late _Requests requests;
  late _Todo todo;

  setUpAll(() => registerFallbackValue(DateTime(2000)));

  setUp(() {
    home = _Home();
    requests = _Requests();
    todo = _Todo();
  });

  void stubAll({String? org}) {
    when(() => home.daySchedule(any(), any())).thenAnswer(
      (_) async => Result.success(([_classA], [_scheduled, _cancelled])),
    );
    when(
      () => requests.absenceRequests(status: 'pending'),
    ).thenAnswer((_) async => Result.success([_inScope, _outOfScope]));
    when(() => home.liveNow()).thenAnswer(
      (_) async =>
          const Result.success([_liveInScope, _liveOther, _livePersonal]),
    );
    when(
      () => todo.todoCount(),
    ).thenAnswer((_) async => const Result.success(_todoCount));
  }

  TeacherHomeCubit build({String? org}) => TeacherHomeCubit(
    home: home,
    requests: requests,
    todo: todo,
    organizationId: org,
    // 06/12 23:00 UTC = 07/12 theo giờ VN
    now: () => DateTime.utc(2026, 12, 6, 23),
  );

  group('TeacherHomeCubit', () {
    test('should load today in VN time and drop cancelled sessions', () async {
      stubAll();
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.load();
      verify(() => home.daySchedule(null, DateTime(2026, 12, 7))).called(1);
      final data = cubit.state.load.data!;
      expect(data.sessions, [_scheduled]);
      expect(data.todo, _todoCount);
      expect(cubit.state.load.status, TeacherLoadStatus.success);
    });

    test(
      'personal scope keeps every pending request and personal live',
      () async {
        stubAll();
        final cubit = build();
        addTearDown(cubit.close);
        await cubit.load();
        final data = cubit.state.load.data!;
        expect(data.pending, [_inScope, _outOfScope]);
        expect(data.lives, [_liveInScope, _livePersonal]);
      },
    );

    test(
      'organization scope keeps only requests and live of its classes',
      () async {
        stubAll(org: 'org-1');
        final cubit = build(org: 'org-1');
        addTearDown(cubit.close);
        await cubit.load();
        final data = cubit.state.load.data!;
        expect(data.pending, [_inScope]);
        expect(data.lives, [_liveInScope]);
      },
    );

    test('secondary failures hide their rows but keep the schedule', () async {
      stubAll();
      when(
        () => requests.absenceRequests(status: 'pending'),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      when(
        () => home.liveNow(),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      when(
        () => todo.todoCount(),
      ).thenAnswer((_) async => const Result.failure(UnknownFailure()));
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.load();
      final data = cubit.state.load.data!;
      expect(data.sessions, [_scheduled]);
      expect(data.pending, isEmpty);
      expect(data.lives, isEmpty);
      expect(data.todo, isNull);
    });

    blocTest<TeacherHomeCubit, TeacherHomeState>(
      'schedule failure fails the whole screen without secondary calls',
      setUp: () => when(
        () => home.daySchedule(any(), any()),
      ).thenAnswer((_) async => const Result.failure(_failure)),
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => const [
        TeacherHomeState(
          load: TeacherLoadState(status: TeacherLoadStatus.loading),
        ),
        TeacherHomeState(
          load: TeacherLoadState(
            status: TeacherLoadStatus.failure,
            failure: _failure,
          ),
        ),
      ],
      verify: (_) {
        verifyNever(() => requests.absenceRequests(status: 'pending'));
        verifyNever(() => todo.todoCount());
      },
    );

    test(
      'refresh keeps data while loading and clears fresh todo counts',
      () async {
        stubAll();
        final cubit = build();
        addTearDown(cubit.close);
        await cubit.load();
        cubit.todoCountsChanged(const TeacherTodoCount(badgeCount: 9));
        expect(cubit.state.todoCounts?.badgeCount, 9);
        final states = <TeacherHomeState>[];
        final sub = cubit.stream.listen(states.add);
        await cubit.refresh();
        await sub.cancel();
        expect(states.first.load.isRefreshing, isTrue);
        expect(states.first.load.data, isNotNull);
        expect(states.first.todoFresh, isNull);
        expect(cubit.state.todoCounts, _todoCount);
      },
    );

    test('load (retry) keeps fresh todo counts and clears data', () async {
      stubAll();
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.load();
      cubit.todoCountsChanged(const TeacherTodoCount(badgeCount: 9));
      final states = <TeacherHomeState>[];
      final sub = cubit.stream.listen(states.add);
      await cubit.load();
      await sub.cancel();
      expect(states.first.load.hasData, isFalse);
      expect(cubit.state.todoFresh?.badgeCount, 9);
    });

    test(
      'stale response is dropped when a newer load finished first',
      () async {
        stubAll();
        final slow =
            Completer<
              ApiResult<(List<TeacherClassData>, List<TeacherOccurrence>)>
            >();
        var calls = 0;
        when(() => home.daySchedule(any(), any())).thenAnswer((_) {
          calls++;
          if (calls == 1) return slow.future;
          return Future.value(Result.success(([_classA], [_scheduled])));
        });
        final cubit = build();
        addTearDown(cubit.close);
        final first = cubit.load();
        await cubit.refresh();
        expect(cubit.state.load.data!.sessions, [_scheduled]);
        slow.complete(const Result.failure(_failure));
        await first;
        expect(cubit.state.load.status, TeacherLoadStatus.success);
        expect(cubit.state.load.failure, isNull);
      },
    );

    test('should not emit after close', () async {
      stubAll();
      final cubit = build();
      final pending = cubit.load();
      await cubit.close();
      await expectLater(pending, completes);
      cubit.todoCountsChanged(_todoCount);
    });
  });
}
