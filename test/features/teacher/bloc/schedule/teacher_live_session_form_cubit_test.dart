import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/schedule/teacher_live_session_form_cubit.dart';
import 'package:study/features/teacher/data/models/teacher_schedule_inputs.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/repository/teacher_class_repository.dart';
import 'package:study/features/teacher/repository/teacher_schedule_repository.dart';

class _Classes extends Mock implements TeacherClassRepository {}

class _Schedule extends Mock implements TeacherScheduleRepository {}

const _failure = ServerFailure(statusCode: 409, message: 'Đã bắt đầu');

void main() {
  late _Classes classes;
  late _Schedule schedule;

  setUpAll(() => registerFallbackValue(const TeacherLiveSessionInput()));

  setUp(() {
    classes = _Classes();
    schedule = _Schedule();
  });

  TeacherLiveSessionFormCubit build({bool editing = false}) =>
      TeacherLiveSessionFormCubit(
        classes: classes,
        schedule: schedule,
        organizationId: 'o1',
        editing: editing,
      );

  test('keeps only manageable classes in scope', () async {
    when(() => classes.assignedClasses()).thenAnswer(
      (_) async => Result.success([
        TeacherClassData({
          'id': 'a',
          'can_manage': true,
          'organization_id': 'o1',
        }),
        TeacherClassData({
          'id': 'b',
          'can_manage': false,
          'organization_id': 'o1',
        }),
        TeacherClassData({
          'id': 'c',
          'can_manage': true,
          'organization_id': 'o2',
        }),
      ]),
    );
    final cubit = build();
    await cubit.loadClasses();
    expect(cubit.state.classes.data!.map((c) => c.id), ['a']);
    await cubit.close();
  });

  test('editing skips the class request', () async {
    final cubit = build(editing: true);
    await cubit.loadClasses();
    expect(cubit.state.classes.data, isEmpty);
    verifyNever(() => classes.assignedClasses());
    await cubit.close();
  });

  test('create returns the id; update failure is kept', () async {
    when(
      () => schedule.createLive(any()),
    ).thenAnswer((_) async => const Result.success('live-1'));
    when(
      () => schedule.updateLive('live-1', any()),
    ).thenAnswer((_) async => const Result.failure(_failure));
    final cubit = build();
    await cubit.create(
      const TeacherLiveSessionInput(title: 'Ôn', classId: 'a'),
    );
    expect(cubit.state.submit.result, 'live-1');
    await cubit.update('live-1', const TeacherLiveSessionInput(title: 'Mới'));
    expect(cubit.state.submit.failure, _failure);
    cubit.clearFailure();
    expect(cubit.state.submit.failure, isNull);
    await cubit.close();
  });
}
