import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/schedule/teacher_schedule_editor_cubit.dart';
import 'package:study/features/teacher/data/models/teacher_schedule_inputs.dart';
import 'package:study/features/teacher/data/schedule_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/repository/teacher_class_repository.dart';
import 'package:study/features/teacher/repository/teacher_schedule_repository.dart';

class _Classes extends Mock implements TeacherClassRepository {}

class _Schedule extends Mock implements TeacherScheduleRepository {}

const _failure = ServerFailure(statusCode: 409, code: 'CLASS_ARCHIVED');
final _input = TeacherScheduleInput.session(
  date: DateTime(2026, 12, 8),
  start: '08:00',
  end: '09:00',
);

void main() {
  late _Classes classes;
  late _Schedule schedule;

  setUpAll(() {
    registerFallbackValue(TeacherClassData(const {}));
    registerFallbackValue(_input);
    registerFallbackValue(DateTime(2000));
  });

  setUp(() {
    classes = _Classes();
    schedule = _Schedule();
    when(() => classes.classDetail('c1')).thenAnswer(
      (_) async => Result.success(
        TeacherClassData({'id': 'c1', 'organization_id': 'o'}),
      ),
    );
    when(
      () => classes.scheduleWriteAccess(any()),
    ).thenAnswer((_) async => const Result.success(true));
  });

  TeacherScheduleEditorCubit build() => TeacherScheduleEditorCubit(
    classes: classes,
    schedule: schedule,
    classId: 'c1',
  );

  test('loadOrganization exposes the room scope', () async {
    final cubit = build();
    await cubit.loadOrganization();
    expect(cubit.state.organizationId, 'o');
    await cubit.close();
  });

  test('creating a session returns the new id; update returns true', () async {
    when(
      () => schedule.saveSchedule('c1', any(), id: any(named: 'id')),
    ).thenAnswer((_) async => const Result.success('new'));
    final cubit = build();
    await cubit.save(_input);
    expect(cubit.state.submit.result, 'new');
    when(
      () => schedule.saveSchedule('c1', any(), id: 's1'),
    ).thenAnswer((_) async => const Result.success(null));
    await cubit.save(_input, id: 's1');
    expect(cubit.state.submit.isSuccess, isTrue);
    expect(cubit.state.submit.result, true);
    await cubit.close();
  });

  test('lost write access fails as readOnly without writing', () async {
    when(
      () => classes.scheduleWriteAccess(any()),
    ).thenAnswer((_) async => const Result.success(false));
    final cubit = build();
    await cubit.save(_input);
    expect(cubit.state.readOnly, isTrue);
    expect(cubit.state.submit.status, TeacherSubmitStatus.failure);
    verifyNever(
      () => schedule.saveSchedule(any(), any(), id: any(named: 'id')),
    );
    await cubit.close();
  });

  test('generate 409 keeps the skipped report and the failure', () async {
    const report = TeacherGenerateReport(
      created: 0,
      skipped: [
        {'date': '2026-12-08', 'reason': 'room_busy'},
      ],
    );
    when(
      () => schedule.generateSessions(
        'c1',
        from: any(named: 'from'),
        until: any(named: 'until'),
      ),
    ).thenAnswer(
      (_) async => const Result.success(
        TeacherGenerateResult(report, failure: _failure),
      ),
    );
    final cubit = build();
    await cubit.generate(
      from: DateTime(2026, 12),
      until: DateTime(2026, 12, 31),
    );
    expect(cubit.state.report, report);
    expect(cubit.state.submit.failure, _failure);
    await cubit.close();
  });

  test('delete closes with the deleted marker', () async {
    when(
      () => schedule.deleteSchedule('c1', 'sch'),
    ).thenAnswer((_) async => const Result.success(null));
    final cubit = build();
    await cubit.delete('sch');
    expect(cubit.state.submit.result, teacherScheduleDeleted);
    await cubit.close();
  });
}
