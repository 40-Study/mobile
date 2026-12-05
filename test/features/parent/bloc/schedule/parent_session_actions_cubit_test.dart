import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/bloc/schedule/parent_session_actions_cubit.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';
import 'package:study/features/parent/data/models/parent_class_detail_model.dart';
import 'package:study/features/parent/repository/absence/child_absence_repository.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';

class _Learning extends Mock implements ParentLearningRepository {}

class _Absence extends Mock implements ChildAbsenceRepository {}

const _child = '11111111-1111-4111-8111-111111111111';
const _session = '22222222-2222-4222-8222-222222222222';
const _class = '33333333-3333-4333-8333-333333333333';
const _teacher = '44444444-4444-4444-8444-444444444444';
final _now = DateTime(2026, 12, 1, 8);

ParentClassDetailModel _detail({String? instructorId, bool preview = false}) =>
    ParentClassDetailModel(
      classId: _class,
      className: 'Toán',
      childName: '',
      childId: _child,
      semester: '',
      teacherName: 'Cô Lan',
      teacherTitle: '',
      teacherInitials: 'CL',
      scheduleFixed: '',
      roomOrPlatform: '',
      completedSessions: 0,
      totalSessions: 0,
      attendanceRatePercent: null,
      averageGrade: null,
      lessons: const [],
      isPreview: preview,
      instructorId: instructorId,
    );

ApiResult<AbsenceRequestPage> _page(List<AbsenceRequest> items) =>
    Result.success(
      AbsenceRequestPage(
        items: items,
        total: items.length,
        page: 1,
        pageSize: 50,
      ),
    );

void main() {
  group('ParentSessionActionsCubit', () {
    setUpAll(() => registerFallbackValue(AbsenceRequestStatus.pending));

    late _Learning learning;
    late _Absence absence;

    setUp(() {
      learning = _Learning();
      absence = _Absence();
      when(
        () => learning.getClassDetail(_class, childId: _child),
      ).thenAnswer((_) async => _detail(instructorId: _teacher));
      for (final status in const [
        AbsenceRequestStatus.pending,
        AbsenceRequestStatus.approved,
      ]) {
        when(
          () => absence.getRequests(_child, pageSize: 50, status: status),
        ).thenAnswer((_) async => _page(const []));
      }
    });

    ParentSessionActionsCubit build({
      String? classId = _class,
      String sessionId = _session,
      DateTime? start,
      bool isUpcoming = true,
      String? sessionInstructorId,
      String? sessionInstructorName,
    }) => ParentSessionActionsCubit(
      childId: _child,
      sessionId: sessionId,
      classId: classId,
      sessionStart: start ?? _now.add(const Duration(days: 1)),
      isUpcoming: isUpcoming,
      sessionInstructorId: sessionInstructorId,
      sessionInstructorName: sessionInstructorName,
      learningRepository: learning,
      absenceRepository: absence,
      clock: () => _now,
    );

    test('should enable both actions for upcoming real session', () async {
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state.status, ParentSessionActionsStatus.ready);
      expect(cubit.state.instructorId, _teacher);
      expect(cubit.state.instructorName, 'Cô Lan');
      expect(cubit.state.canMessageTeacher, isTrue);
      expect(cubit.state.canRequestAbsence, isTrue);
    });

    test(
      'should keep substitute identity without looking up primary teacher',
      () async {
        const substitute = '55555555-5555-4555-8555-555555555555';
        final cubit = build(
          sessionInstructorId: substitute,
          sessionInstructorName: 'Thầy Bình',
        );
        addTearDown(cubit.close);
        await cubit.load();
        expect(cubit.state.instructorId, substitute);
        expect(cubit.state.instructorName, 'Thầy Bình');
        verifyNever(
          () => learning.getClassDetail(any(), childId: any(named: 'childId')),
        );
      },
    );

    test('should pair class fallback ID with its own name', () async {
      final cubit = build(sessionInstructorName: 'Thầy Bình');
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state.instructorId, _teacher);
      expect(cubit.state.instructorName, 'Cô Lan');
    });

    test('should not retarget malformed explicit instructor ID', () async {
      final cubit = build(
        sessionInstructorId: 'invalid',
        sessionInstructorName: 'Thầy Bình',
      );
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state.canMessageTeacher, isFalse);
      verifyNever(
        () => learning.getClassDetail(any(), childId: any(named: 'childId')),
      );
    });

    test('should disable absence when session already started', () async {
      final cubit = build(start: _now.subtract(const Duration(minutes: 5)));
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state.canRequestAbsence, isFalse);
      expect(cubit.state.absenceRequest, isNull);
    });

    test('should disable absence when status is not upcoming', () async {
      final cubit = build(isUpcoming: false);
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state.canRequestAbsence, isFalse);
    });

    test('should disable absence when session has approved request', () async {
      when(
        () => absence.getRequests(
          _child,
          pageSize: 50,
          status: AbsenceRequestStatus.approved,
        ),
      ).thenAnswer(
        (_) async => _page(const [
          AbsenceRequest(
            id: 'r1',
            sessionId: _session,
            status: AbsenceRequestStatus.approved,
          ),
        ]),
      );
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state.canRequestAbsence, isFalse);
      // Giữ đơn để màn hiện "Đã duyệt nghỉ" + "Xem đơn"
      expect(cubit.state.absenceRequest?.id, 'r1');
    });

    test('should still allow absence when loading requests fails', () async {
      when(
        () => absence.getRequests(
          _child,
          pageSize: 50,
          status: AbsenceRequestStatus.pending,
        ),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state.canRequestAbsence, isTrue);
    });

    test('should not stay loading when absence repository throws', () async {
      when(
        () => absence.getRequests(
          _child,
          pageSize: 50,
          status: AbsenceRequestStatus.approved,
        ),
      ).thenThrow(Exception('boom'));
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state.status, ParentSessionActionsStatus.ready);
      // Lỗi tải đơn → vẫn cho mở form; chat không bị khoá theo
      expect(cubit.state.canRequestAbsence, isTrue);
      expect(cubit.state.instructorId, _teacher);
    });

    test('should disable absence for preview session id', () async {
      final cubit = build(sessionId: 'mock_1_minh_1');
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state.canRequestAbsence, isFalse);
    });

    test('should lock absence after request created', () async {
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.load();
      cubit.absenceCreated(
        const AbsenceRequest(
          id: 'r2',
          sessionId: _session,
          status: AbsenceRequestStatus.pending,
        ),
      );
      expect(cubit.state.canRequestAbsence, isFalse);
      expect(cubit.state.absenceRequest?.id, 'r2');
    });

    test('should not keep created request of another session', () async {
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.load();
      cubit.absenceCreated(
        const AbsenceRequest(
          id: 'r3',
          sessionId: 'other',
          status: AbsenceRequestStatus.pending,
        ),
      );
      expect(cubit.state.absenceRequest, isNull);
    });

    test('should disable chat without class id', () async {
      final cubit = build(classId: null);
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state.canMessageTeacher, isFalse);
      verifyNever(
        () => learning.getClassDetail(any(), childId: any(named: 'childId')),
      );
    });

    test('should disable chat when class has no instructor', () async {
      when(
        () => learning.getClassDetail(_class, childId: _child),
      ).thenAnswer((_) async => _detail(instructorId: ''));
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state.instructorId, isNull);
    });

    test('should disable chat for preview class detail', () async {
      when(
        () => learning.getClassDetail(_class, childId: _child),
      ).thenAnswer((_) async => _detail(instructorId: _teacher, preview: true));
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state.canMessageTeacher, isFalse);
    });

    test('should disable chat when class detail throws', () async {
      when(
        () => learning.getClassDetail(_class, childId: _child),
      ).thenThrow(Exception('boom'));
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state.canMessageTeacher, isFalse);
      expect(cubit.state.status, ParentSessionActionsStatus.ready);
    });

    test('should load only once when called twice', () async {
      final cubit = build();
      addTearDown(cubit.close);
      await Future.wait([cubit.load(), cubit.load()]);
      verify(() => learning.getClassDetail(_class, childId: _child)).called(1);
    });
  });
}
