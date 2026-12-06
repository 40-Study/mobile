import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/classes/teacher_class_attendance_cubit.dart';
import 'package:study/features/teacher/bloc/classes/teacher_class_detail_cubit.dart';
import 'package:study/features/teacher/bloc/classes/teacher_class_sessions_cubit.dart';
import 'package:study/features/teacher/bloc/classes/teacher_classes_cubit.dart';
import 'package:study/features/teacher/data/class_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_requests_api.dart';
import 'package:study/features/teacher/repository/teacher_class_repository.dart';
import 'package:study/features/teacher/repository/teacher_requests_repository.dart';
import 'package:study/features/teacher/repository/teacher_schedule_repository.dart';

class _Classes extends Mock implements TeacherClassRepository {}

class _Requests extends Mock implements TeacherRequestsRepository {}

class _Schedule extends Mock implements TeacherScheduleRepository {}

const _failure = ServerFailure(statusCode: 500);

TeacherClassData _row(String id, {String? org, String? role}) =>
    TeacherClassData({
      'id': id,
      'name': id,
      'organization_id': ?org,
      'teacher_role': ?role,
    });

TeacherAbsenceRequest _pending(String classId) =>
    TeacherAbsenceRequest({'id': 'r', 'class_id': classId});

void main() {
  late _Classes classes;
  late _Requests requests;
  late _Schedule schedule;

  setUpAll(() => registerFallbackValue(TeacherClassData(const {})));

  setUp(() {
    classes = _Classes();
    requests = _Requests();
    schedule = _Schedule();
  });

  group('TeacherClassesCubit', () {
    TeacherClassesCubit build(String? org) => TeacherClassesCubit(
      classes: classes,
      requests: requests,
      organizationId: org,
    );

    setUp(() {
      when(() => classes.assignedClasses()).thenAnswer(
        (_) async => Result.success([
          _row('personal'),
          _row('org-class', org: 'org'),
          // Dạy thay chưa mở, BE chưa trả organization_id
          _row('locked', role: 'substitute'),
        ]),
      );
      when(
        () => classes.accessibleClasses(),
      ).thenAnswer((_) async => Result.success([_row('all', org: 'org')]));
      when(() => requests.absenceRequests(status: 'pending')).thenAnswer(
        (_) async => Result.success([
          _pending('personal'),
          _pending('personal'),
          _pending('org-class'),
        ]),
      );
    });

    test('assigned tab keeps only rows of the personal scope', () async {
      final cubit = build(null);
      await cubit.load();
      final data = cubit.state.data!;
      expect(data.classes.map((c) => c.id), ['personal', 'locked']);
      expect(data.pending, {'personal': 2, 'org-class': 1});
      await cubit.close();
    });

    test('org scope hides substitute rows without organization_id', () async {
      final cubit = build('org');
      await cubit.load();
      expect(cubit.state.data!.classes.map((c) => c.id), ['org-class']);
      await cubit.close();
    });

    test(
      'managed tab loads GET /classes and keeps old data while loading',
      () async {
        final cubit = build('org');
        await cubit.load();
        final future = cubit.showManaged(true);
        expect(cubit.managed, isTrue);
        expect(cubit.state.isRefreshing, isTrue);
        await future;
        expect(cubit.state.data!.classes.map((c) => c.id), ['all']);
        verify(() => classes.accessibleClasses()).called(1);
        await cubit.close();
      },
    );

    test('pending failure is ignored', () async {
      when(
        () => requests.absenceRequests(status: 'pending'),
      ).thenAnswer((_) async => const Result.failure(_failure));
      final cubit = build(null);
      await cubit.load();
      expect(cubit.state.data!.pending, isEmpty);
      expect(cubit.state.status, TeacherLoadStatus.success);
      await cubit.close();
    });

    blocTest<TeacherClassesCubit, TeacherLoadState<TeacherClassesData>>(
      'class list failure surfaces as failure',
      setUp: () => when(
        () => classes.assignedClasses(),
      ).thenAnswer((_) async => const Result.failure(_failure)),
      build: () => build(null),
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<TeacherLoadState<TeacherClassesData>>().having(
          (s) => s.status,
          'status',
          TeacherLoadStatus.loading,
        ),
        isA<TeacherLoadState<TeacherClassesData>>().having(
          (s) => s.failure,
          'failure',
          _failure,
        ),
      ],
    );
  });

  group('TeacherClassDetailCubit', () {
    TeacherClassDetailCubit build() =>
        TeacherClassDetailCubit(classes: classes, classId: 'c1');

    setUp(() {
      when(() => classes.classDetail('c1')).thenAnswer(
        (_) async =>
            Result.success(TeacherClassData({'id': 'c1', 'can_manage': true})),
      );
    });

    for (final write in [true, false]) {
      test('stores assignment write access: $write', () async {
        when(
          () => classes.assignmentWriteAccess(any()),
        ).thenAnswer((_) async => Result.success(write));
        final cubit = build();
        await cubit.load();
        expect(cubit.state.detail!.json['_assignment_write'], write);
        await cubit.close();
      });
    }

    test('access lookup failure fails the screen like before', () async {
      when(
        () => classes.assignmentWriteAccess(any()),
      ).thenAnswer((_) async => const Result.failure(_failure));
      final cubit = build();
      await cubit.load();
      expect(cubit.state.load.status, TeacherLoadStatus.failure);
      expect(cubit.state.detail, isNull);
      await cubit.close();
    });

    test('refresh failure keeps the old detail', () async {
      when(
        () => classes.assignmentWriteAccess(any()),
      ).thenAnswer((_) async => const Result.success(true));
      final cubit = build();
      await cubit.load();
      when(
        () => classes.classDetail('c1'),
      ).thenAnswer((_) async => const Result.failure(_failure));
      await cubit.refresh();
      expect(cubit.state.load.status, TeacherLoadStatus.failure);
      expect(cubit.state.detail?.id, 'c1');
      await cubit.close();
    });

    test('tracks the open start-now room and joining flag', () {
      final cubit = build()
        ..liveOpened('live-1')
        ..setJoining(true);
      expect(cubit.state.openLiveId, 'live-1');
      expect(cubit.state.joining, isTrue);
      cubit
        ..liveClosed()
        ..setJoining(false);
      expect(cubit.state.openLiveId, isNull);
      expect(cubit.state.joining, isFalse);
      cubit.close();
    });
  });

  group('TeacherClassSessionsCubit', () {
    late TeacherClassData detail;

    TeacherClassSessionsCubit build() => TeacherClassSessionsCubit(
      classes: classes,
      schedule: schedule,
      detail: () => detail,
    );

    setUp(() {
      // Thành viên tổ chức không sửa được lớp
      detail = TeacherClassData({
        'id': 'c1',
        'can_manage': false,
        'organization_id': 'org',
      });
      when(() => classes.classSessions('c1')).thenAnswer(
        (_) async => const Result.success(TeacherClassSessionsData([], [])),
      );
    });

    for (final write in [true, false]) {
      test('schedule access decides canSchedule: $write', () async {
        when(
          () => classes.scheduleWriteAccess(any()),
        ).thenAnswer((_) async => Result.success(write));
        final cubit = build();
        await cubit.load();
        expect(detail.json['_schedule_write'], write);
        expect(detail.canSchedule, write);
        expect(detail.canManage, isFalse);
        await cubit.close();
      });
    }

    test('archived class never schedules even with access flag', () async {
      detail = TeacherClassData({
        'id': 'c1',
        'status': 'archived',
        'can_manage': true,
      });
      when(
        () => classes.scheduleWriteAccess(any()),
      ).thenAnswer((_) async => const Result.success(true));
      final cubit = build();
      await cubit.load();
      expect(detail.canSchedule, isFalse);
      await cubit.close();
    });

    test('reads the latest detail object on refresh', () async {
      when(
        () => classes.scheduleWriteAccess(any()),
      ).thenAnswer((_) async => const Result.success(true));
      final cubit = build();
      await cubit.load();
      final fresh = TeacherClassData({'id': 'c1'});
      detail = fresh;
      await cubit.refresh();
      expect(fresh.canSchedule, isTrue);
      await cubit.close();
    });

    test('access failure fails the tab', () async {
      when(
        () => classes.scheduleWriteAccess(any()),
      ).thenAnswer((_) async => const Result.failure(_failure));
      final cubit = build();
      await cubit.load();
      expect(cubit.state.failure, _failure);
      await cubit.close();
    });

    test(
      'delete schedule refreshes on success, returns failure otherwise',
      () async {
        when(
          () => classes.scheduleWriteAccess(any()),
        ).thenAnswer((_) async => const Result.success(true));
        when(
          () => schedule.deleteSchedule('c1', 'sch1'),
        ).thenAnswer((_) async => const Result.success(null));
        final cubit = build();
        await cubit.load();
        expect(await cubit.deleteSchedule('sch1'), isNull);
        verify(() => classes.classSessions('c1')).called(2);
        when(
          () => schedule.deleteSchedule('c1', 'sch2'),
        ).thenAnswer((_) async => const Result.failure(_failure));
        expect(await cubit.deleteSchedule('sch2'), _failure);
        verifyNever(() => classes.classSessions('c1'));
        await cubit.close();
      },
    );
  });

  group('TeacherClassAttendanceCubit', () {
    test('loads class attendance', () async {
      final data = TeacherClassAttendance(const [], const []);
      when(
        () => classes.classAttendance('c1'),
      ).thenAnswer((_) async => Result.success(data));
      final cubit = TeacherClassAttendanceCubit(
        classes: classes,
        classId: 'c1',
      );
      await cubit.load();
      expect(cubit.state.data, same(data));
      await cubit.close();
    });
  });
}
