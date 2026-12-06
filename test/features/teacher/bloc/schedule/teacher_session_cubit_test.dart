import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/schedule/teacher_session_cubit.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_requests_api.dart';
import 'package:study/features/teacher/repository/teacher_class_repository.dart';
import 'package:study/features/teacher/repository/teacher_schedule_repository.dart';

class _Classes extends Mock implements TeacherClassRepository {}

class _Schedule extends Mock implements TeacherScheduleRepository {}

const _failure = ServerFailure(statusCode: 500);
// 2026-12-06 10:00 giờ VN
final _clock = DateTime.utc(2026, 12, 6, 3);

void main() {
  late _Classes classes;
  late _Schedule schedule;

  setUpAll(() {
    registerFallbackValue(TeacherClassData(const {}));
    registerFallbackValue(DateTime(2000));
  });

  setUp(() {
    classes = _Classes();
    schedule = _Schedule();
    when(() => classes.classDetail('c1')).thenAnswer(
      (_) async => Result.success(TeacherClassData({'id': 'c1', 'name': 'A'})),
    );
    when(
      () => classes.scheduleWriteAccess(any()),
    ).thenAnswer((_) async => const Result.success(true));
    when(
      () => schedule.sessionAbsences(classId: 'c1', sessionId: 's1'),
    ).thenAnswer(
      (_) async => Result.success([
        TeacherAbsenceRequest({'id': 'r1', 'session_id': 's1'}),
      ]),
    );
  });

  TeacherSessionCubit build({String? sessionId = 's1', TeacherOccurrence? o}) =>
      TeacherSessionCubit(
        classes: classes,
        schedule: schedule,
        classId: 'c1',
        sessionId: sessionId,
        occurrence: o,
        now: () => _clock,
      );

  void stubSession(Map<String, dynamic> json) => when(
    () => schedule.session('c1', 's1'),
  ).thenAnswer((_) async => Result.success(json));

  test('upcoming session loads detail, write access and absences', () async {
    stubSession({'id': 's1', 'date': '2026-12-06', 'end_time': '20:00'});
    final cubit = build();
    await cubit.load();
    final data = cubit.state.load.data!;
    expect(data.detail.json['_schedule_write'], isTrue);
    expect(data.absences.single.id, 'r1');
    expect(data.attendance, isNull);
    verifyNever(() => schedule.sessionAttendances(any()));
    await cubit.close();
  });

  test('finished session also loads attendance (errors ignored)', () async {
    stubSession({'id': 's1', 'date': '2026-12-06', 'end_time': '09:00'});
    when(() => schedule.sessionAttendances('s1')).thenAnswer(
      (_) async =>
          const Result.success({'st': (id: 'a', status: 'present', note: '')}),
    );
    final cubit = build();
    await cubit.load();
    expect(cubit.state.load.data!.attendance!.length, 1);
    await cubit.close();
  });

  test(
    'projected occurrence uses its own json without a session GET',
    () async {
      final o = TeacherOccurrence(
        json: const {'schedule_id': 'sch', 'start_time': '08:00'},
        date: DateTime(2026, 12, 7),
        classData: TeacherClassData({'id': 'c1'}),
      );
      final cubit = build(sessionId: null, o: o);
      await cubit.load();
      expect(cubit.state.load.data!.session['schedule_id'], 'sch');
      verifyNever(() => schedule.session(any(), any()));
      await cubit.close();
    },
  );

  test('detail failure fails the screen', () async {
    when(
      () => classes.classDetail('c1'),
    ).thenAnswer((_) async => const Result.failure(_failure));
    final cubit = build();
    await cubit.load();
    expect(cubit.state.load.failure, _failure);
    await cubit.close();
  });

  test('cancel failure is kept; success reloads', () async {
    stubSession({
      'id': 's1',
      'status': 'scheduled',
      'date': '2026-12-06',
      'end_time': '20:00',
    });
    final cubit = build();
    await cubit.load();
    when(
      () => schedule.cancelSession('c1', 's1', reason: 'ốm'),
    ).thenAnswer((_) async => const Result.failure(_failure));
    await cubit.cancel('ốm');
    expect(cubit.state.actionFailure, _failure);
    expect(cubit.state.saving, isFalse);

    when(
      () => schedule.cancelSession('c1', 's1', reason: 'ốm'),
    ).thenAnswer((_) async => const Result.success(null));
    stubSession({'id': 's1', 'status': 'cancelled'});
    await cubit.cancel('ốm');
    expect(cubit.state.actionFailure, isNull);
    expect(cubit.state.load.data!.session['status'], 'cancelled');
    await cubit.close();
  });

  test('createFromSchedule switches to the new session id', () async {
    final o = TeacherOccurrence(
      json: const {'schedule_id': 'sch'},
      date: DateTime(2026, 12, 7),
      classData: TeacherClassData({'id': 'c1'}),
    );
    when(
      () => schedule.createSessionFromSchedule(
        classId: 'c1',
        scheduleId: 'sch',
        date: DateTime(2026, 12, 7),
      ),
    ).thenAnswer((_) async => const Result.success('s1'));
    stubSession({'id': 's1'});
    final cubit = build(sessionId: null, o: o);
    await cubit.load();
    await cubit.createFromSchedule(
      scheduleId: 'sch',
      date: DateTime(2026, 12, 7),
    );
    expect(cubit.state.sessionId, 's1');
    expect(cubit.state.load.data!.session['id'], 's1');
    await cubit.close();
  });
}
