import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/bloc/absence/child_absence_form_cubit.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';
import 'package:study/features/parent/repository/absence/child_absence_repository.dart';

class _Repo extends Mock implements ChildAbsenceRepository {}

// 2026-12-05 08:00 giờ VN = 01:00 UTC
final _now = DateTime.utc(2026, 12, 5, 1, 30);

final _sessions = [
  AbsenceSessionOption(
    id: 'past',
    date: DateTime(2026, 12, 5),
    startTime: '08:00',
  ),
  AbsenceSessionOption(
    id: 'later',
    date: DateTime(2026, 12, 5),
    startTime: '09:00',
  ),
  AbsenceSessionOption(
    id: 'tomorrow',
    date: DateTime(2026, 12, 6),
    startTime: '07:00',
  ),
];

const _created = AbsenceRequest(
  id: 'r1',
  sessionId: 'later',
  status: AbsenceRequestStatus.pending,
);

void main() {
  group('ChildAbsenceFormCubit', () {
    late _Repo repo;

    setUp(() {
      repo = _Repo();
      // Mặc định buổi không có cảnh báo nghỉ nhiều
      when(() => repo.preview('c1', any())).thenAnswer(
        (_) async => const Result.success(
          AbsencePreview(sessionId: 's', stats: AbsenceStats()),
        ),
      );
      when(
        () => repo.getSessionOptions('c1'),
      ).thenAnswer((_) async => Result.success(_sessions));
      when(
        () => repo.getRequests(
          'c1',
          pageSize: 50,
          status: AbsenceRequestStatus.pending,
        ),
      ).thenAnswer(
        (_) async => Result.success(
          AbsenceRequestPage(
            items: const [
              AbsenceRequest(
                id: 'p1',
                sessionId: 'tomorrow',
                status: AbsenceRequestStatus.pending,
              ),
            ],
            total: 1,
            page: 1,
            pageSize: 50,
          ),
        ),
      );
      // Lỗi tải đơn đã duyệt không chặn form
      when(
        () => repo.getRequests(
          'c1',
          pageSize: 50,
          status: AbsenceRequestStatus.approved,
        ),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
    });

    ChildAbsenceFormCubit build() =>
        ChildAbsenceFormCubit(repo, childId: 'c1', clock: () => _now);

    test('should hide started sessions and lock requested ones', () async {
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.loadSessions();
      expect(cubit.state.status, ChildAbsenceFormStatus.ready);
      // Backend 422 ERR_SESSION_ALREADY_STARTED: buổi 08:00 VN đã bắt đầu
      expect(cubit.state.sessions.map((s) => s.id), ['later', 'tomorrow']);
      expect(cubit.state.requestedSessionIds, {'tomorrow'});
      cubit.selectSession('tomorrow');
      expect(cubit.state.selectedSessionId, isNull);
      cubit.selectSession('past');
      expect(cubit.state.selectedSessionId, isNull);
    });

    test('should preselect initial session unless requested', () async {
      Future<String?> selectedFor(String initial) async {
        final cubit = ChildAbsenceFormCubit(
          repo,
          childId: 'c1',
          initialSessionId: initial,
          clock: () => _now,
        );
        addTearDown(cubit.close);
        await cubit.loadSessions();
        return cubit.state.selectedSessionId;
      }

      expect(await selectedFor('later'), 'later');
      // Buổi đã bắt đầu không xin phép được
      expect(await selectedFor('past'), isNull);
      // Buổi đã có đơn, id lạ → không chọn sẵn
      expect(await selectedFor('tomorrow'), isNull);
      expect(await selectedFor('unknown'), isNull);
    });

    test('should lock cancelled sessions', () async {
      when(() => repo.getSessionOptions('c1')).thenAnswer(
        (_) async => Result.success([
          ..._sessions,
          AbsenceSessionOption(
            id: 'cancelled',
            date: DateTime(2026, 12, 7),
            startTime: '07:00',
            isCancelled: true,
          ),
        ]),
      );
      final cubit = ChildAbsenceFormCubit(
        repo,
        childId: 'c1',
        initialSessionId: 'cancelled',
        clock: () => _now,
      );
      addTearDown(cubit.close);
      await cubit.loadSessions();
      expect(cubit.state.selectedSessionId, isNull);
      cubit.selectSession('cancelled');
      expect(cubit.state.selectedSessionId, isNull);
    });

    test('should preselect class session matching attendance hint', () async {
      when(() => repo.getClassSessions('c1', 'k1')).thenAnswer(
        (_) async => Result.success([
          AbsenceSessionOption(
            id: 'old',
            date: DateTime(2026, 11, 20),
            startTime: '18:00',
            classId: 'k1',
          ),
          AbsenceSessionOption(
            id: 'next',
            date: DateTime(2026, 12, 12),
            startTime: '18:00',
            classId: 'k1',
          ),
        ]),
      );
      Future<ChildAbsenceFormState> load(DateTime day) async {
        final cubit = ChildAbsenceFormCubit(
          repo,
          childId: 'c1',
          initialClassId: 'k1',
          initialDate: day,
          clock: () => _now,
        );
        addTearDown(cubit.close);
        await cubit.loadSessions();
        return cubit.state;
      }

      final upcoming = await load(DateTime(2026, 12, 12));
      expect(upcoming.selectedSessionId, 'next');
      // Buổi khớp gợi ý được thêm vào cuối danh sách (sắp theo thời gian)
      expect(upcoming.sessions.last.id, 'next');
      // Gợi ý buổi đã qua: không chọn, không hiện
      final past = await load(DateTime(2026, 11, 20));
      expect(past.selectedSessionId, isNull);
      expect(past.sessions.map((s) => s.id), isNot(contains('old')));
    });

    test('should treat session without start time as started from its day', () {
      final today = AbsenceSessionOption(
        id: 't',
        date: DateTime(2026, 12, 5),
        startTime: '',
      );
      final next = AbsenceSessionOption(
        id: 'n',
        date: DateTime(2026, 12, 6),
        startTime: '',
      );
      expect(today.hasStarted(_now), isTrue);
      expect(next.hasStarted(_now), isFalse);
      // 23:30 UTC ngày 4 = 06:30 VN ngày 5 → buổi 07:00 VN chưa bắt đầu
      final early = AbsenceSessionOption(
        id: 'e',
        date: DateTime(2026, 12, 5),
        startTime: '07:00',
      );
      expect(early.hasStarted(DateTime.utc(2026, 12, 4, 23, 30)), isFalse);
      expect(early.hasStarted(DateTime.utc(2026, 12, 5, 0)), isTrue);
    });

    test('should reload sessions after ERR_SESSION_ALREADY_STARTED', () async {
      var now = _now;
      when(
        () => repo.createRequest(
          'c1',
          sessionId: 'later',
          reason: 'x',
          confirmWarnings: false,
        ),
      ).thenAnswer(
        (_) async => const Result.failure(
          AbsenceSubmitError(
            ServerFailure(code: kErrSessionAlreadyStarted, statusCode: 422),
          ),
        ),
      );
      final cubit = ChildAbsenceFormCubit(
        repo,
        childId: 'c1',
        clock: () => now,
      );
      addTearDown(cubit.close);
      await cubit.loadSessions();
      cubit.selectSession('later');
      // Buổi 09:00 VN vừa tới giờ khi đang điền đơn
      now = DateTime.utc(2026, 12, 5, 2, 5);
      await cubit.submit('x');
      await pumpEventQueue();
      expect(cubit.state.submitFailure?.code, kErrSessionAlreadyStarted);
      expect(cubit.state.sessions.map((s) => s.id), ['tomorrow']);
      expect(cubit.state.selectedSessionId, isNull);
    });

    test('should leave session empty when hint matches nothing', () async {
      when(
        () => repo.getClassSessions('c1', 'k1'),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      final cubit = ChildAbsenceFormCubit(
        repo,
        childId: 'c1',
        initialClassId: 'k1',
        initialDate: DateTime(2026, 11, 20),
        clock: () => _now,
      );
      addTearDown(cubit.close);
      await cubit.loadSessions();
      expect(cubit.state.status, ChildAbsenceFormStatus.ready);
      expect(cubit.state.selectedSessionId, isNull);
      // Buổi 08:00 đã bắt đầu bị ẩn
      expect(cubit.state.sessions.length, _sessions.length - 1);
    });

    test('should not reselect initial session after user clears it', () async {
      final cubit = ChildAbsenceFormCubit(
        repo,
        childId: 'c1',
        initialSessionId: 'later',
        clock: () => _now,
      );
      addTearDown(cubit.close);
      await cubit.loadSessions();
      cubit.selectSession(null);
      await cubit.loadSessions();
      expect(cubit.state.selectedSessionId, isNull);
    });

    test('should send one request when submit is tapped twice', () async {
      final completer = Completer<AbsenceSubmitResult>();
      when(
        () => repo.createRequest(
          'c1',
          sessionId: 'later',
          reason: 'Bị sốt',
          confirmWarnings: false,
        ),
      ).thenAnswer((_) => completer.future);
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.loadSessions();
      cubit.selectSession('later');
      final first = cubit.submit('  Bị sốt  ');
      final second = cubit.submit('Bị sốt');
      completer.complete(const Result.success(_created));
      await Future.wait([first, second]);
      expect(cubit.state.submitStatus, ChildAbsenceSubmitStatus.success);
      expect(cubit.state.created, _created);
      verify(
        () => repo.createRequest(
          'c1',
          sessionId: 'later',
          reason: 'Bị sốt',
          confirmWarnings: false,
        ),
      ).called(1);
    });

    test('should not submit without session or with blank reason', () async {
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.loadSessions();
      await cubit.submit('Bị sốt');
      cubit.selectSession('later');
      await cubit.submit('   ');
      verifyNever(
        () => repo.createRequest(
          any(),
          sessionId: any(named: 'sessionId'),
          reason: any(named: 'reason'),
          confirmWarnings: any(named: 'confirmWarnings'),
        ),
      );
    });

    test('should keep failure and allow retry after server error', () async {
      when(
        () => repo.createRequest(
          'c1',
          sessionId: 'later',
          reason: 'x',
          confirmWarnings: false,
        ),
      ).thenAnswer(
        (_) async => const Result.failure(
          AbsenceSubmitError(
            ServerFailure(
              code: 'ERR_ABSENCE_REQUEST_DUPLICATE',
              statusCode: 409,
            ),
          ),
        ),
      );
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.loadSessions();
      cubit.selectSession('later');
      await cubit.submit('x');
      expect(cubit.state.submitStatus, ChildAbsenceSubmitStatus.failure);
      expect(cubit.state.submitFailure?.code, 'ERR_ABSENCE_REQUEST_DUPLICATE');
      await cubit.submit('x');
      verify(
        () => repo.createRequest(
          'c1',
          sessionId: 'later',
          reason: 'x',
          confirmWarnings: false,
        ),
      ).called(2);
    });
  });
}
