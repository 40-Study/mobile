import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/bloc/home/parent_home_bloc.dart';
import 'package:study/features/parent/bloc/home/parent_home_event.dart';
import 'package:study/features/parent/bloc/home/parent_home_state.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';
import 'package:study/features/parent/data/attendance/child_attendance_models.dart';
import 'package:study/features/parent/data/models/models.dart';
import 'package:study/features/parent/repository/absence/child_absence_repository.dart';
import 'package:study/features/parent/repository/attendance/child_attendance_repository.dart';
import 'package:study/features/parent/repository/parent_home_repository.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';

class _Home extends Mock implements ParentHomeRepository {}

class _Attendance extends Mock implements ChildAttendanceRepository {}

class _Absence extends Mock implements ChildAbsenceRepository {}

class _Payment extends Mock implements ParentPaymentRepository {}

final _an = FamilyScopeChild.sample(id: 'c1', name: 'An');

// Thứ Năm 03/12/2026
final _now = DateTime(2026, 12, 3, 10);

ChildAttendanceRecord _rec(String id, ChildAttendanceStatus s, DateTime d) =>
    ChildAttendanceRecord(id: id, status: s, classId: 'k1', date: d);

ApiResult<AbsenceRequestPage> _requests(List<AbsenceRequest> items) =>
    Result.success(
      AbsenceRequestPage(
        items: items,
        total: items.length,
        page: 1,
        pageSize: 50,
      ),
    );

ParentChildOrder _order(String id, ParentPaymentState state) =>
    ParentChildOrder(
      id: id,
      orderNumber: 'ORD-$id',
      childId: 'c1',
      status: ParentOrderStatus.pending,
      paymentState: state,
      totalAmount: 100000,
      createdAt: DateTime(2026, 12),
    );

void main() {
  group('ParentHomeBloc', () {
    late _Home home;
    late _Attendance attendance;
    late _Absence absence;
    late _Payment payment;

    setUp(() {
      home = _Home();
      attendance = _Attendance();
      absence = _Absence();
      payment = _Payment();
      when(() => home.getChildren()).thenAnswer((_) async => [_an]);
      when(
        () => home.getAlerts(childId: any(named: 'childId')),
      ).thenAnswer((_) async => []);
      when(
        () => home.getSchedules(childId: any(named: 'childId')),
      ).thenAnswer((_) async => []);
      when(
        () => home.getAnalyticsList(childId: any(named: 'childId')),
      ).thenAnswer((_) async => []);
      when(() => attendance.getAttendance('c1')).thenAnswer(
        (_) async => Result.success(
          ChildAttendancePage(
            records: [
              // Tuần này: 1 có mặt, 1 vắng đã có đơn, 1 vắng chưa có đơn
              _rec('p', ChildAttendanceStatus.present, DateTime(2026, 12, 1)),
              _rec('a1', ChildAttendanceStatus.absent, DateTime(2026, 12, 2)),
              _rec('a2', ChildAttendanceStatus.absent, DateTime(2026, 12, 3)),
              // Tuần trước, trong 14 ngày
              _rec('a3', ChildAttendanceStatus.absent, DateTime(2026, 11, 25)),
              // Quá 14 ngày → không nhắc
              _rec('a4', ChildAttendanceStatus.absent, DateTime(2026, 11, 1)),
            ],
            stats: const ChildAttendanceStats(),
            total: 5,
            page: 1,
            pageSize: 20,
          ),
        ),
      );
      when(
        () => absence.getRequests(
          'c1',
          pageSize: 50,
          status: AbsenceRequestStatus.pending,
        ),
      ).thenAnswer(
        (_) async => _requests([
          AbsenceRequest(
            id: 'r1',
            sessionId: 's1',
            status: AbsenceRequestStatus.pending,
            classId: 'k1',
            sessionDate: DateTime(2026, 12, 2),
          ),
        ]),
      );
      when(
        () => absence.getRequests(
          'c1',
          pageSize: 50,
          status: AbsenceRequestStatus.approved,
        ),
      ).thenAnswer((_) async => _requests(const []));
      when(() => payment.getChildOrders('c1', limit: 20)).thenAnswer(
        (_) async => Result.success(
          ParentOrderPage(
            orders: [
              _order('o1', ParentPaymentState.pending),
              _order('o2', ParentPaymentState.success),
            ],
          ),
        ),
      );
    });

    ParentHomeBloc build() => ParentHomeBloc(
      home,
      attendanceRepository: attendance,
      absenceRepository: absence,
      paymentRepository: payment,
      clock: () => _now,
    );

    Future<ParentHomeSuccess> loadFor(ParentHomeBloc bloc) async {
      bloc.add(const ParentHomeChildSelected('c1'));
      await bloc.stream.firstWhere((s) => s is ParentHomeSuccess);
      await pumpEventQueue();
      return bloc.state as ParentHomeSuccess;
    }

    test(
      'should list recent unrequested absences, payable orders and week rate',
      () async {
        final bloc = build();
        addTearDown(bloc.close);
        final state = await loadFor(bloc);
        expect(state.absenceTodos.map((t) => t.record.id), ['a2', 'a3']);
        expect(state.pendingOrders.map((o) => o.id), ['o1']);
        expect(state.weekAttendance, (attended: 1, total: 3));
      },
    );

    test('should keep screen when extra sources fail', () async {
      when(
        () => payment.getChildOrders('c1', limit: 20),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      when(
        () => absence.getRequests(
          'c1',
          pageSize: 50,
          status: AbsenceRequestStatus.approved,
        ),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      final bloc = build();
      addTearDown(bloc.close);
      final state = await loadFor(bloc);
      expect(state.alertsStatus, HomeSectionStatus.success);
      // Không đọc được đơn → không nhắc vắng (tránh báo sai), vẫn có % tuần
      expect(state.absenceTodos, isEmpty);
      expect(state.pendingOrders, isEmpty);
      expect(state.weekAttendance, (attended: 1, total: 3));
    });
  });
}
