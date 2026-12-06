import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/schedule/teacher_leave_request_form_cubit.dart';
import 'package:study/features/teacher/bloc/schedule/teacher_leave_requests_cubit.dart';
import 'package:study/features/teacher/bloc/schedule/teacher_leave_review_cubit.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_requests_api.dart';
import 'package:study/features/teacher/repository/teacher_requests_repository.dart';
import 'package:study/features/teacher/repository/teacher_schedule_repository.dart';

class _Requests extends Mock implements TeacherRequestsRepository {}

class _Schedule extends Mock implements TeacherScheduleRepository {}

const _failure = ServerFailure(statusCode: 403, code: 'ERR_FORBIDDEN');

TeacherOccurrence _session(String id, String classId) => TeacherOccurrence(
  json: {'session_id': id},
  date: DateTime(2026, 12, 9),
  classData: TeacherClassData({'id': classId, 'name': classId}),
);

TeacherLeaveRequest _leave(String id, {String status = 'pending'}) =>
    TeacherLeaveRequest({
      'id': id,
      'status': status,
      'class_id': 'c1',
      'teacher_id': 't-req',
    });

void main() {
  late _Requests requests;
  late _Schedule schedule;

  setUp(() {
    requests = _Requests();
    schedule = _Schedule();
  });

  group('TeacherLeaveRequestFormCubit', () {
    TeacherLeaveRequestFormCubit build({String? initial}) =>
        TeacherLeaveRequestFormCubit(
          schedule: schedule,
          requests: requests,
          currentUserId: () async => 'me',
          initialSessionId: initial,
        );

    setUp(() {
      when(() => schedule.upcomingSessions()).thenAnswer(
        (_) async =>
            Result.success([_session('s1', 'c1'), _session('s2', 'c2')]),
      );
      when(
        () => schedule.classTeachers('c1', excludeId: 'me'),
      ).thenAnswer((_) async => const Result.success([('t2', 'Lan')]));
      when(
        () => schedule.classTeachers('c2', excludeId: 'me'),
      ).thenAnswer((_) async => const Result.failure(_failure));
    });

    test('keeps a valid preselected session and loads its teachers', () async {
      final cubit = build(initial: 's1');
      await cubit.loadSessions();
      expect(cubit.state.sessionId, 's1');
      expect(cubit.state.teachers, [('t2', 'Lan')]);
      await cubit.close();
    });

    test('drops a preselected session that is not upcoming', () async {
      final cubit = build(initial: 'gone');
      await cubit.loadSessions();
      expect(cubit.state.sessionId, isNull);
      await cubit.close();
    });

    test(
      'changing session resets substitute; teacher errors → empty',
      () async {
        final cubit = build(initial: 's1');
        await cubit.loadSessions();
        cubit.selectSubstitute('t2');
        cubit.selectSession('s2');
        await pumpEventQueue();
        expect(cubit.state.substituteId, isNull);
        expect(cubit.state.teachers, isEmpty);
        await cubit.close();
      },
    );

    test('submit validates before sending', () async {
      final cubit = build();
      await cubit.loadSessions();
      await cubit.submit('  ');
      expect(cubit.state.sessionMissing, isTrue);
      expect(cubit.state.reasonMissing, isTrue);
      cubit.reasonEdited();
      expect(cubit.state.reasonMissing, isFalse);
      verifyNever(
        () => requests.createLeaveRequest(
          sessionId: any(named: 'sessionId'),
          reason: any(named: 'reason'),
          substituteTeacherId: any(named: 'substituteTeacherId'),
        ),
      );
      await cubit.close();
    });

    test('submit sends trimmed reason and substitute', () async {
      when(
        () => requests.createLeaveRequest(
          sessionId: 's1',
          reason: 'Ốm',
          substituteTeacherId: 't2',
        ),
      ).thenAnswer((_) async => const Result.success(null));
      final cubit = build(initial: 's1');
      await cubit.loadSessions();
      cubit.selectSubstitute('t2');
      await cubit.submit('  Ốm ');
      expect(cubit.state.submit.isSuccess, isTrue);
      await cubit.close();
    });
  });

  group('TeacherLeaveRequestsCubit', () {
    test('review stays hidden when empty, kept once shown', () async {
      when(
        () => requests.leaveRequests(),
      ).thenAnswer((_) async => Result.success([_leave('m1')]));
      when(
        () => requests.leaveReviewRequests(),
      ).thenAnswer((_) async => const Result.success([]));
      final cubit = TeacherLeaveRequestsCubit(requests);
      await cubit.load();
      expect(cubit.state.mine.data!.single.id, 'm1');
      expect(cubit.state.review, isNull);

      when(
        () => requests.leaveReviewRequests(),
      ).thenAnswer((_) async => Result.success([_leave('r1')]));
      await cubit.loadReview();
      expect(cubit.state.review!.single.id, 'r1');
      when(
        () => requests.leaveReviewRequests(),
      ).thenAnswer((_) async => const Result.success([]));
      await cubit.loadReview();
      expect(cubit.state.review, isEmpty);
      await cubit.close();
    });

    test('review 403 keeps the tab hidden', () async {
      when(
        () => requests.leaveRequests(),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => requests.leaveReviewRequests(),
      ).thenAnswer((_) async => const Result.failure(_failure));
      final cubit = TeacherLeaveRequestsCubit(requests);
      await cubit.load();
      expect(cubit.state.review, isNull);
      await cubit.close();
    });

    test('cancel reports failure, success reloads mine', () async {
      when(
        () => requests.leaveRequests(),
      ).thenAnswer((_) async => Result.success([_leave('m1')]));
      when(
        () => requests.leaveReviewRequests(),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => requests.cancelLeaveRequest('m1'),
      ).thenAnswer((_) async => const Result.failure(_failure));
      final cubit = TeacherLeaveRequestsCubit(requests);
      await cubit.load();
      await cubit.cancel('m1');
      expect(cubit.state.cancel.failure, _failure);
      expect(cubit.state.busy, isFalse);

      when(
        () => requests.cancelLeaveRequest('m1'),
      ).thenAnswer((_) async => const Result.success(null));
      await cubit.cancel('m1');
      await pumpEventQueue();
      expect(cubit.state.cancel.isSuccess, isTrue);
      verify(() => requests.leaveRequests()).called(2);
      await cubit.close();
    });
  });

  group('TeacherLeaveReviewCubit', () {
    TeacherLeaveReviewCubit build() => TeacherLeaveReviewCubit(
      requests: requests,
      schedule: schedule,
      request: _leave('r1'),
      currentUserId: () async => 'me',
    );

    test(
      'falls back to class teachers when candidates are forbidden',
      () async {
        when(
          () => requests.leaveSubstituteCandidates('r1'),
        ).thenAnswer((_) async => const Result.failure(_failure));
        when(
          () => schedule.classTeachers('c1', excludeId: 't-req'),
        ).thenAnswer((_) async => const Result.success([('t2', 'Lan')]));
        final cubit = build();
        await cubit.load();
        final data = cubit.state.data.data!;
        expect(data.self, 'me');
        expect(data.candidates, isNull);
        expect(data.teachers, [('t2', 'Lan')]);
        await cubit.close();
      },
    );

    test('search drops stale results and clears on empty keyword', () async {
      when(
        () => requests.leaveSubstituteCandidates('r1'),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => requests.leaveSubstituteCandidates('r1', keyword: 'lan'),
      ).thenAnswer(
        (_) async => Result.success([(id: 't2', name: 'Lan', busy: false)]),
      );
      final cubit = build();
      await cubit.load();
      await cubit.search('lan');
      expect(cubit.state.query, 'lan');
      expect(cubit.state.results!.single.id, 't2');
      await cubit.search('');
      expect(cubit.state.results, isNull);
      expect(cubit.state.query, '');
      await cubit.close();
    });

    test('approve sends the selected substitute; failure unlocks', () async {
      when(
        () => requests.leaveSubstituteCandidates('r1'),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => requests.approveLeaveRequest(
          'r1',
          substituteTeacherId: 't2',
          note: 'ok',
        ),
      ).thenAnswer((_) async => const Result.failure(_failure));
      final cubit = build();
      await cubit.load();
      cubit.select('t2');
      await cubit.approve('ok');
      expect(cubit.state.submit.failure, _failure);
      expect(cubit.state.busy, isFalse);
      await cubit.close();
    });

    test('reject success', () async {
      when(
        () => requests.leaveSubstituteCandidates('r1'),
      ).thenAnswer((_) async => const Result.success([]));
      when(() => requests.rejectLeaveRequest('r1', note: 'không')).thenAnswer(
        (_) async => Result.success(_leave('r1', status: 'rejected')),
      );
      final cubit = build();
      await cubit.load();
      await cubit.reject('không');
      expect(cubit.state.submit.isSuccess, isTrue);
      await cubit.close();
    });
  });
}
