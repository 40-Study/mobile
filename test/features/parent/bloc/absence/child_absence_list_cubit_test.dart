import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/bloc/absence/child_absence_list_cubit.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';
import 'package:study/features/parent/repository/absence/child_absence_repository.dart';

class _Repo extends Mock implements ChildAbsenceRepository {}

AbsenceRequest _req(String id, AbsenceRequestStatus status) =>
    AbsenceRequest(id: id, sessionId: 's-$id', status: status);

AbsenceRequestPage _page(List<AbsenceRequest> items) => AbsenceRequestPage(
  items: items,
  total: items.length,
  page: 1,
  pageSize: 20,
);

void main() {
  group('ChildAbsenceListCubit', () {
    late _Repo repo;

    setUp(() => repo = _Repo());

    test('should replace cancelled item and emit notice', () async {
      when(() => repo.getRequests('c1')).thenAnswer(
        (_) async =>
            Result.success(_page([_req('a', AbsenceRequestStatus.pending)])),
      );
      when(() => repo.cancelRequest('c1', 'a')).thenAnswer(
        (_) async => Result.success(_req('a', AbsenceRequestStatus.cancelled)),
      );
      final cubit = ChildAbsenceListCubit(repo, childId: 'c1');
      addTearDown(cubit.close);
      await cubit.load();
      final cancelling = cubit.cancel('a');
      expect(cubit.state.cancellingIds, {'a'});
      // Tap lần 2 khi đang huỷ không gọi lại API
      await cubit.cancel('a');
      await cancelling;
      expect(cubit.state.items.single.status, AbsenceRequestStatus.cancelled);
      expect(cubit.state.cancellingIds, isEmpty);
      expect(cubit.state.notice?.kind, ChildAbsenceNoticeKind.cancelled);
      verify(() => repo.cancelRequest('c1', 'a')).called(1);
    });

    test(
      'should keep item and emit failure notice when cancel fails',
      () async {
        when(() => repo.getRequests('c1')).thenAnswer(
          (_) async =>
              Result.success(_page([_req('a', AbsenceRequestStatus.pending)])),
        );
        when(() => repo.cancelRequest('c1', 'a')).thenAnswer(
          (_) async => const Result.failure(
            ServerFailure(
              code: 'ERR_ABSENCE_REQUEST_NOT_PENDING',
              statusCode: 409,
            ),
          ),
        );
        final cubit = ChildAbsenceListCubit(repo, childId: 'c1');
        addTearDown(cubit.close);
        await cubit.load();
        await cubit.cancel('a');
        expect(cubit.state.items.single.status, AbsenceRequestStatus.pending);
        expect(cubit.state.notice?.kind, ChildAbsenceNoticeKind.cancelFailed);
        expect(
          cubit.state.notice?.failure?.code,
          'ERR_ABSENCE_REQUEST_NOT_PENDING',
        );
        // Đơn đã được xử lý ở nơi khác → tải lại list
        verify(() => repo.getRequests('c1')).called(2);
      },
    );

    test('should not reload list on network cancel failure', () async {
      when(() => repo.getRequests('c1')).thenAnswer(
        (_) async =>
            Result.success(_page([_req('a', AbsenceRequestStatus.pending)])),
      );
      when(
        () => repo.cancelRequest('c1', 'a'),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      final cubit = ChildAbsenceListCubit(repo, childId: 'c1');
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.cancel('a');
      verify(() => repo.getRequests('c1')).called(1);
    });

    test('should ignore stale list response after filter change', () async {
      final slow = Completer<ApiResult<AbsenceRequestPage>>();
      when(() => repo.getRequests('c1')).thenAnswer((_) => slow.future);
      when(
        () => repo.getRequests('c1', status: AbsenceRequestStatus.approved),
      ).thenAnswer(
        (_) async =>
            Result.success(_page([_req('b', AbsenceRequestStatus.approved)])),
      );
      final cubit = ChildAbsenceListCubit(repo, childId: 'c1');
      addTearDown(cubit.close);
      final first = cubit.load();
      await cubit.changeFilter(AbsenceRequestStatus.approved);
      slow.complete(
        Result.success(_page([_req('a', AbsenceRequestStatus.pending)])),
      );
      await first;
      expect(cubit.state.items.map((e) => e.id), ['b']);
      expect(cubit.state.filter, AbsenceRequestStatus.approved);
    });

    test(
      'should prepend created request only when it matches filter',
      () async {
        when(
          () => repo.getRequests('c1', status: AbsenceRequestStatus.approved),
        ).thenAnswer((_) async => Result.success(_page(const [])));
        when(() => repo.getRequests('c1')).thenAnswer(
          (_) async =>
              Result.success(_page([_req('a', AbsenceRequestStatus.approved)])),
        );
        final cubit = ChildAbsenceListCubit(repo, childId: 'c1');
        addTearDown(cubit.close);
        await cubit.changeFilter(AbsenceRequestStatus.approved);
        cubit.requestCreated(_req('n', AbsenceRequestStatus.pending));
        expect(cubit.state.items, isEmpty);
        await cubit.changeFilter(null);
        cubit.requestCreated(_req('n', AbsenceRequestStatus.pending));
        expect(cubit.state.items.map((e) => e.id), ['n', 'a']);
      },
    );
  });
}
