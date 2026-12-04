import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';
import 'package:study/features/student/bloc/absence/student_absence_list_cubit.dart';
import 'package:study/features/student/bloc/absence/student_session_absence_cubit.dart';
import 'package:study/features/student/repository/absence/student_absence_repository.dart';

class _Repo extends Mock implements StudentAbsenceRepository {}

AbsenceRequest _r(
  String id, {
  String session = 's1',
  AbsenceRequestStatus status = AbsenceRequestStatus.pending,
  AbsenceRequesterRole role = AbsenceRequesterRole.student,
}) => AbsenceRequest(
  id: id,
  sessionId: session,
  status: status,
  requesterRole: role,
);

AbsenceRequestPage _page(
  List<AbsenceRequest> items, {
  int page = 1,
  int total = 0,
}) => AbsenceRequestPage(
  items: items,
  total: total == 0 ? items.length : total,
  page: page,
  pageSize: 20,
);

void main() {
  group('StudentAbsenceListCubit', () {
    late _Repo repo;

    setUp(() => repo = _Repo());

    test('should page using total and filter by status', () async {
      when(
        () => repo.getRequests(page: 1),
      ).thenAnswer((_) async => Result.success(_page([_r('a')], total: 21)));
      when(() => repo.getRequests(page: 2)).thenAnswer(
        (_) async => Result.success(_page([_r('b')], page: 2, total: 21)),
      );
      when(
        () => repo.getRequests(page: 1, status: AbsenceRequestStatus.rejected),
      ).thenAnswer((_) async => Result.success(_page(const [])));
      final cubit = StudentAbsenceListCubit(repo);
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state.hasMore, isTrue);
      await cubit.loadMore();
      expect(cubit.state.items.map((r) => r.id), ['a', 'b']);
      expect(cubit.state.hasMore, isFalse);
      await cubit.changeFilter(AbsenceRequestStatus.rejected);
      expect(cubit.state.items, isEmpty);
      expect(cubit.state.filter, AbsenceRequestStatus.rejected);
    });

    test('should not cancel request filed by parent', () async {
      final parent = _r('p', role: AbsenceRequesterRole.parent);
      when(
        () => repo.getRequests(page: 1),
      ).thenAnswer((_) async => Result.success(_page([parent])));
      final cubit = StudentAbsenceListCubit(repo);
      addTearDown(cubit.close);
      await cubit.load();
      expect(parent.canStudentCancel, isFalse);
      await cubit.cancel('p');
      verifyNever(() => repo.cancelRequest(any()));
    });

    test('should cancel own pending request and show notice', () async {
      when(
        () => repo.getRequests(page: 1),
      ).thenAnswer((_) async => Result.success(_page([_r('a')])));
      when(() => repo.cancelRequest('a')).thenAnswer(
        (_) async =>
            Result.success(_r('a', status: AbsenceRequestStatus.cancelled)),
      );
      final cubit = StudentAbsenceListCubit(repo);
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.cancel('a');
      expect(cubit.state.items.single.status, AbsenceRequestStatus.cancelled);
      expect(cubit.state.notice?.kind, StudentAbsenceNoticeKind.cancelled);
      expect(cubit.state.cancellingIds, isEmpty);
    });

    test('should report 403 cancel failure', () async {
      when(
        () => repo.getRequests(page: 1),
      ).thenAnswer((_) async => Result.success(_page([_r('a')])));
      when(() => repo.cancelRequest('a')).thenAnswer(
        (_) async => const Result.failure(
          ServerFailure(code: 'ERR_ABSENCE_NOT_REQUESTER', statusCode: 403),
        ),
      );
      final cubit = StudentAbsenceListCubit(repo);
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.cancel('a');
      expect(cubit.state.notice?.kind, StudentAbsenceNoticeKind.cancelFailed);
      expect(cubit.state.notice?.failure?.code, 'ERR_ABSENCE_NOT_REQUESTER');
    });
  });

  group('StudentSessionAbsenceCubit', () {
    late _Repo repo;

    setUp(() => repo = _Repo());

    test('should pick active request of this session over rejected', () async {
      when(() => repo.getRequests(pageSize: 50)).thenAnswer(
        (_) async => Result.success(
          _page([
            _r('other', session: 's2'),
            _r('rej', status: AbsenceRequestStatus.rejected),
            _r('ok', status: AbsenceRequestStatus.approved),
            _r('gone', status: AbsenceRequestStatus.cancelled),
          ]),
        ),
      );
      final cubit = StudentSessionAbsenceCubit(repo, sessionId: 's1');
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state.request?.id, 'ok');
      expect(cubit.state.canRequest, isFalse);
    });

    test('should allow new request after rejection or cancel', () async {
      when(() => repo.getRequests(pageSize: 50)).thenAnswer(
        (_) async => Result.success(
          _page([_r('rej', status: AbsenceRequestStatus.rejected)]),
        ),
      );
      final cubit = StudentSessionAbsenceCubit(repo, sessionId: 's1');
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state.request?.id, 'rej');
      expect(cubit.state.canRequest, isTrue);

      cubit.requestCreated(_r('new'));
      expect(cubit.state.canRequest, isFalse);
      when(() => repo.cancelRequest('new')).thenAnswer(
        (_) async =>
            Result.success(_r('new', status: AbsenceRequestStatus.cancelled)),
      );
      expect(await cubit.cancel(), isNull);
      expect(cubit.state.request, isNull);
      expect(cubit.state.canRequest, isTrue);
    });
  });
}
