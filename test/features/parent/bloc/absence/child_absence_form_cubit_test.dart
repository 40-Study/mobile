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

    test(
      'should mark started sessions as past and lock requested ones',
      () async {
        final cubit = build();
        addTearDown(cubit.close);
        await cubit.loadSessions();
        expect(cubit.state.status, ChildAbsenceFormStatus.ready);
        expect(
          {for (final s in cubit.state.sessions) s.id: s.isPast},
          {'past': true, 'later': false, 'tomorrow': false},
        );
        expect(cubit.state.requestedSessionIds, {'tomorrow'});
        cubit.selectSession('tomorrow');
        expect(cubit.state.selectedSessionId, isNull);
        cubit.selectSession('past');
        expect(cubit.state.selectedSessionId, 'past');
      },
    );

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
      // Backend cho xin phép buổi đã qua
      expect(await selectedFor('past'), 'past');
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
            id: 'other',
            date: DateTime(2026, 11, 27),
            startTime: '18:00',
            classId: 'k1',
          ),
        ]),
      );
      final cubit = ChildAbsenceFormCubit(
        repo,
        childId: 'c1',
        initialClassId: 'k1',
        initialDate: DateTime(2026, 11, 20),
        clock: () => _now,
      );
      addTearDown(cubit.close);
      await cubit.loadSessions();
      expect(cubit.state.selectedSessionId, 'old');
      // Buổi cũ được thêm vào đầu danh sách (sắp theo thời gian)
      expect(cubit.state.sessions.first.id, 'old');
      expect(cubit.state.sessions.first.isPast, isTrue);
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
      expect(cubit.state.sessions.length, _sessions.length);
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
      final completer = Completer<ApiResult<AbsenceRequest>>();
      when(
        () => repo.createRequest('c1', sessionId: 'later', reason: 'Bị sốt'),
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
        () => repo.createRequest('c1', sessionId: 'later', reason: 'Bị sốt'),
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
        ),
      );
    });

    test('should keep failure and allow retry after server error', () async {
      when(
        () => repo.createRequest('c1', sessionId: 'later', reason: 'x'),
      ).thenAnswer(
        (_) async => const Result.failure(
          ServerFailure(code: 'ERR_ABSENCE_REQUEST_DUPLICATE', statusCode: 409),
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
        () => repo.createRequest('c1', sessionId: 'later', reason: 'x'),
      ).called(2);
    });
  });
}
