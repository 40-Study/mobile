import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/bloc/home/parent_home_bloc.dart';
import 'package:study/features/parent/bloc/home/parent_home_event.dart';
import 'package:study/features/parent/bloc/home/parent_home_state.dart';
import 'package:study/features/parent/data/attendance/child_attendance_models.dart';
import 'package:study/features/parent/data/models/models.dart';
import 'package:study/features/parent/repository/attendance/child_attendance_repository.dart';
import 'package:study/features/parent/repository/parent_home_repository.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';

class _Home extends Mock implements ParentHomeRepository {}

class _Attendance extends Mock implements ChildAttendanceRepository {}

class _Learning extends Mock implements ParentLearningRepository {}

final _an = FamilyScopeChild.sample(id: 'c1', name: 'An');
final _binh = FamilyScopeChild.sample(id: 'c2', name: 'Bình');

// Thứ Năm 03/12/2026
final _now = DateTime(2026, 12, 3, 10);

ParentLearningHubData _hub(String childId, String name, List<String> ids) =>
    ParentLearningHubData(
      childId: childId,
      childName: name,
      classes: [
        for (final id in ids)
          ParentChildClassSummary(id: id, name: 'Lớp $id', teacherName: 'Cô A'),
      ],
    );

void main() {
  group('ParentHomeBloc', () {
    late _Home home;
    late _Attendance attendance;
    late _Learning learning;

    setUp(() {
      home = _Home();
      attendance = _Attendance();
      learning = _Learning();
      when(() => home.getChildren()).thenAnswer((_) async => [_an, _binh]);
      when(
        () => home.getAlerts(childId: any(named: 'childId')),
      ).thenAnswer((_) async => []);
      when(
        () => home.getSchedules(childId: any(named: 'childId')),
      ).thenAnswer((_) async => []);
      when(
        () => home.getAnalyticsList(childId: any(named: 'childId')),
      ).thenAnswer((_) async => []);
      when(() => learning.getAllLearningHubData()).thenAnswer(
        (_) async => {
          'c1': _hub('c1', 'An', ['k1', 'k2']),
          'c2': _hub('c2', 'Bình', ['k3']),
        },
      );
      when(() => attendance.getAttendance(any())).thenAnswer(
        (_) async => Result.success(
          ChildAttendancePage(
            records: [
              // Thứ Hai tuần này
              ChildAttendanceRecord(
                id: 'r1',
                status: ChildAttendanceStatus.present,
                date: DateTime(2026, 11, 30),
              ),
              // Tuần trước → bỏ
              ChildAttendanceRecord(
                id: 'r0',
                status: ChildAttendanceStatus.absent,
                date: DateTime(2026, 11, 27),
              ),
            ],
            stats: const ChildAttendanceStats(),
            total: 2,
            page: 1,
            pageSize: 20,
          ),
        ),
      );
    });

    ParentHomeBloc build() => ParentHomeBloc(
      home,
      attendanceRepository: attendance,
      learningRepository: learning,
      clock: () => _now,
    );

    Future<ParentHomeSuccess> load(ParentHomeBloc bloc, String? childId) async {
      bloc.add(ParentHomeChildSelected(childId));
      await bloc.stream.firstWhere((s) => s is ParentHomeSuccess);
      await pumpEventQueue();
      return bloc.state as ParentHomeSuccess;
    }

    test('should load classes of the selected child only', () async {
      final bloc = build();
      addTearDown(bloc.close);
      final state = await load(bloc, 'c1');
      expect(state.classes?.map((c) => c.summary.id), ['k1', 'k2']);
      expect(state.classes?.first.childName, 'An');
    });

    test('should merge classes of all children in family scope', () async {
      final bloc = build();
      addTearDown(bloc.close);
      final state = await load(bloc, null);
      expect(state.classes?.map((c) => c.childId), ['c1', 'c1', 'c2']);
    });

    test('should hide classes but keep screen when learning fails', () async {
      when(
        learning.getAllLearningHubData,
      ).thenThrow(const NetworkFailure('offline'));
      final bloc = build();
      addTearDown(bloc.close);
      final state = await load(bloc, 'c1');
      expect(state.classes, isNull);
      expect(state.alertsStatus, HomeSectionStatus.success);
      expect(state.weekRecords, isNotNull);
    });

    test('should keep only this week records for the week strip', () async {
      final bloc = build();
      addTearDown(bloc.close);
      final state = await load(bloc, 'c1');
      expect(state.weekRecords?.map((r) => r.id), ['r1']);
    });

    test('should leave week records empty when attendance fails', () async {
      when(
        () => attendance.getAttendance('c1'),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      final bloc = build();
      addTearDown(bloc.close);
      final state = await load(bloc, 'c1');
      expect(state.weekRecords, isNull);
    });
  });
}
