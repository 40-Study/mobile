import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/personal_event/data/personal_event.dart';
import 'package:study/features/personal_event/data/personal_event_repository.dart';
import 'package:study/features/teacher/bloc/schedule/teacher_schedule_cubit.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/repository/teacher_schedule_repository.dart';

class _Schedule extends Mock implements TeacherScheduleRepository {}

class _Personal extends PersonalEventRepository {
  _Personal() : super(Dio());
  final ranges = <(DateTime, DateTime)>[];
  bool fail = false;

  @override
  Future<ApiResult<List<PersonalEvent>>> list(
    DateTime from,
    DateTime to,
  ) async {
    ranges.add((from, to));
    return fail
        ? const Result.failure(UnknownFailure())
        : const Result.success([]);
  }
}

final _classA = TeacherClassData({'id': 'a', 'name': 'A'});

void main() {
  late _Schedule schedule;
  late _Personal personal;

  setUpAll(() => registerFallbackValue(DateTime(2000)));

  setUp(() {
    schedule = _Schedule();
    personal = _Personal();
    when(
      () => schedule.schedule(
        organizationId: any(named: 'organizationId'),
        from: any(named: 'from'),
        to: any(named: 'to'),
      ),
    ).thenAnswer(
      (_) async =>
          Result.success(TeacherScheduleData(classes: [_classA], sessions: [])),
    );
  });

  // Thứ Tư 09/12/2026
  TeacherScheduleCubit build() => TeacherScheduleCubit(
    schedule: schedule,
    personalEvents: personal,
    organizationId: 'org',
    initialDate: DateTime(2026, 12, 9, 15),
  );

  test('loads the Monday–Sunday week of the selected day', () async {
    final cubit = build();
    await cubit.load();
    verify(
      () => schedule.schedule(
        organizationId: 'org',
        from: DateTime(2026, 12, 7),
        to: DateTime(2026, 12, 13),
      ),
    ).called(1);
    // Lịch riêng [from, to+1)
    expect(personal.ranges.single, (
      DateTime(2026, 12, 7),
      DateTime(2026, 12, 14),
    ));
    expect(cubit.state.selected, DateTime(2026, 12, 9));
    expect(cubit.state.classes, [_classA]);
    await cubit.close();
  });

  test('month mode and move change the range', () async {
    final cubit = build();
    await cubit.load();
    await cubit.setMonth(true);
    verify(
      () => schedule.schedule(
        organizationId: 'org',
        from: DateTime(2026, 12),
        to: DateTime(2026, 12, 31),
      ),
    ).called(1);
    await cubit.move(1);
    expect(cubit.state.selected, DateTime(2027));
    verify(
      () => schedule.schedule(
        organizationId: 'org',
        from: DateTime(2027),
        to: DateTime(2027, 1, 31),
      ),
    ).called(1);
    await cubit.close();
  });

  test('select and filter do not reload', () async {
    final cubit = build();
    await cubit.load();
    cubit
      ..select(DateTime(2026, 12, 11, 8))
      ..filter('a');
    expect(cubit.state.selected, DateTime(2026, 12, 11));
    expect(cubit.state.classId, 'a');
    verify(
      () => schedule.schedule(
        organizationId: any(named: 'organizationId'),
        from: any(named: 'from'),
        to: any(named: 'to'),
      ),
    ).called(1);
    await cubit.close();
  });

  test(
    'failure keeps classes; personal event errors only empty events',
    () async {
      personal.fail = true;
      final cubit = build();
      await cubit.load();
      expect(cubit.state.load.data!.events, isEmpty);
      when(
        () => schedule.schedule(
          organizationId: any(named: 'organizationId'),
          from: any(named: 'from'),
          to: any(named: 'to'),
        ),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      await cubit.move(1);
      expect(cubit.state.load.status, TeacherLoadStatus.failure);
      expect(cubit.state.classes, [_classA]);
      await cubit.close();
    },
  );
}
