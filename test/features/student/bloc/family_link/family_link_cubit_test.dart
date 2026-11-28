import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/family_link/family_link_cubit.dart';
import 'package:study/features/student/bloc/family_link/family_link_state.dart';
import 'package:study/features/student/data/family_link_errors.dart';
import 'package:study/features/student/data/models/family_link_model.dart';
import 'package:study/features/student/repository/student_repository.dart';

class _Repo extends Mock implements StudentRepository {}

const _request = ParentLinkRequestModel(
  id: 'r1',
  parent: LinkUserModel(id: 'p1', username: 'bo', fullName: 'Bố'),
);
const _parent = LinkedParentModel(id: 'p1', username: 'bo', fullName: 'Bố');

void main() {
  group('FamilyLinkCubit', () {
    late _Repo repo;

    setUp(() {
      repo = _Repo();
      when(
        () => repo.getIncomingLinkRequests(),
      ).thenAnswer((_) async => const Result.success([_request]));
      when(
        () => repo.getLinkedParents(),
      ).thenAnswer((_) async => const Result.success([]));
    });

    const seeded = FamilyLinkSuccess(
      pendingRequests: [_request],
      linkedParents: [],
    );

    test('initial state should be FamilyLinkInitial', () {
      expect(FamilyLinkCubit(repo).state, const FamilyLinkInitial());
    });

    blocTest<FamilyLinkCubit, FamilyLinkState>(
      'load should expose failure when both lists fail',
      setUp: () {
        when(() => repo.getIncomingLinkRequests()).thenAnswer(
          (_) async => const Result.failure(
            NetworkFailure('Không thể kết nối đến server'),
          ),
        );
        when(() => repo.getLinkedParents()).thenAnswer(
          (_) async => const Result.failure(
            NetworkFailure('Không thể kết nối đến server'),
          ),
        );
      },
      build: () => FamilyLinkCubit(repo),
      act: (c) => c.load(),
      expect: () => [
        const FamilyLinkLoading(),
        const FamilyLinkFailure(NetworkFailure('Không thể kết nối đến server')),
      ],
    );

    blocTest<FamilyLinkCubit, FamilyLinkState>(
      'respond accept should wait server then reload lists',
      setUp: () {
        when(
          () => repo.respondLinkRequest('r1', accept: true),
        ).thenAnswer((_) async => const Result.success(null));
        when(
          () => repo.getIncomingLinkRequests(),
        ).thenAnswer((_) async => const Result.success([]));
        when(
          () => repo.getLinkedParents(),
        ).thenAnswer((_) async => const Result.success([_parent]));
      },
      build: () => FamilyLinkCubit(repo),
      seed: () => seeded,
      act: (c) => c.respondToRequest('r1', accept: true),
      expect: () => [
        // Vẫn giữ request trong list khi đang chờ server
        isA<FamilyLinkSuccess>()
            .having((s) => s.respondingRequestId, 'responding', 'r1')
            .having((s) => s.pendingRequests, 'pending', [_request]),
        isA<FamilyLinkSuccess>()
            .having((s) => s.pendingRequests, 'pending', isEmpty)
            .having((s) => s.linkedParents, 'parents', [_parent])
            .having((s) => s.isResponding, 'busy', false)
            .having(
              (s) => s.notice?.type,
              'notice',
              FamilyLinkNoticeType.accepted,
            ),
      ],
    );

    blocTest<FamilyLinkCubit, FamilyLinkState>(
      'respond reject failure should keep request and show error',
      setUp: () {
        when(() => repo.respondLinkRequest('r1', accept: false)).thenAnswer(
          (_) async => const Result.failure(
            ServerFailure(statusCode: 500, message: 'db down'),
          ),
        );
      },
      build: () => FamilyLinkCubit(repo),
      seed: () => seeded,
      act: (c) => c.respondToRequest('r1', accept: false),
      skip: 1,
      expect: () => [
        isA<FamilyLinkSuccess>()
            .having((s) => s.pendingRequests, 'pending', [_request])
            .having((s) => s.isResponding, 'busy', false)
            .having((s) => s.notice?.isError, 'error', true)
            .having(
              (s) => s.notice?.type,
              'type',
              FamilyLinkNoticeType.respondFailed,
            )
            .having(
              (s) => s.notice?.failure,
              'failure',
              const ServerFailure(statusCode: 500, message: 'db down'),
            ),
      ],
      verify: (_) => verifyNever(() => repo.getIncomingLinkRequests()),
    );

    blocTest<FamilyLinkCubit, FamilyLinkState>(
      'respond on already-handled request should resync list',
      setUp: () {
        when(() => repo.respondLinkRequest('r1', accept: true)).thenAnswer(
          (_) async => const Result.failure(
            ServerFailure(
              statusCode: 409,
              code: FamilyLinkErrorCode.requestNotPending,
              message: 'Yêu cầu này đã được xử lý trước đó.',
            ),
          ),
        );
        when(
          () => repo.getIncomingLinkRequests(),
        ).thenAnswer((_) async => const Result.success([]));
      },
      build: () => FamilyLinkCubit(repo),
      seed: () => seeded,
      act: (c) => c.respondToRequest('r1', accept: true),
      skip: 1,
      expect: () => [
        isA<FamilyLinkSuccess>()
            .having((s) => s.pendingRequests, 'pending', isEmpty)
            .having((s) => s.notice?.isError, 'error', true)
            .having(
              (s) => (s.notice?.failure as ServerFailure?)?.code,
              'code',
              FamilyLinkErrorCode.requestNotPending,
            ),
      ],
    );

    test('respond should ignore double tap while waiting server', () async {
      final completer = Completer<ApiResult<void>>();
      when(
        () => repo.respondLinkRequest(any(), accept: any(named: 'accept')),
      ).thenAnswer((_) => completer.future);
      final cubit = FamilyLinkCubit(repo);
      await cubit.load();

      final first = cubit.respondToRequest('r1', accept: true);
      await cubit.respondToRequest('r1', accept: false);
      await cubit.unlinkParent('p1');
      completer.complete(const Result.success(null));
      await first;

      verify(
        () => repo.respondLinkRequest(any(), accept: any(named: 'accept')),
      ).called(1);
      verifyNever(() => repo.unlinkParent(any()));
      await cubit.close();
    });

    blocTest<FamilyLinkCubit, FamilyLinkState>(
      'unlinkParent success should reload both lists from server',
      setUp: () {
        when(
          () => repo.unlinkParent('p1'),
        ).thenAnswer((_) async => const Result.success(null));
        when(
          () => repo.getIncomingLinkRequests(),
        ).thenAnswer((_) async => const Result.success([]));
      },
      build: () => FamilyLinkCubit(repo),
      seed: () => const FamilyLinkSuccess(
        pendingRequests: [_request],
        linkedParents: [_parent],
      ),
      act: (c) => c.unlinkParent('p1'),
      expect: () => [
        isA<FamilyLinkSuccess>().having(
          (s) => s.unlinkingParentId,
          'unlinking',
          'p1',
        ),
        isA<FamilyLinkSuccess>()
            .having((s) => s.linkedParents, 'parents', isEmpty)
            .having((s) => s.pendingRequests, 'pending', isEmpty)
            .having(
              (s) => s.notice?.type,
              'notice',
              FamilyLinkNoticeType.unlinked,
            ),
      ],
    );

    test(
      'should keep write lock when stale refresh GET resolves before POST',
      () async {
        final cubit = FamilyLinkCubit(repo);
        await cubit.load();

        final staleGet = Completer<ApiResult<List<ParentLinkRequestModel>>>();
        when(
          () => repo.getIncomingLinkRequests(),
        ).thenAnswer((_) => staleGet.future);
        final post = Completer<ApiResult<void>>();
        when(
          () => repo.respondLinkRequest('r1', accept: true),
        ).thenAnswer((_) => post.future);

        final refresh = cubit.refresh();
        final accept = cubit.respondToRequest('r1', accept: true);
        // GET cũ về trước POST
        staleGet.complete(const Result.success([_request]));
        await refresh;

        expect((cubit.state as FamilyLinkSuccess).respondingRequestId, 'r1');
        await cubit.respondToRequest('r1', accept: false);
        verifyNever(() => repo.respondLinkRequest('r1', accept: false));

        when(
          () => repo.getIncomingLinkRequests(),
        ).thenAnswer((_) async => const Result.success([]));
        when(
          () => repo.getLinkedParents(),
        ).thenAnswer((_) async => const Result.success([_parent]));
        post.complete(const Result.success(null));
        await accept;

        final state = cubit.state as FamilyLinkSuccess;
        expect(state.isResponding, isFalse);
        expect(state.pendingRequests, isEmpty);
        expect(state.linkedParents, [_parent]);
        await cubit.close();
      },
    );

    test(
      'should hold write lock while reload GET after POST is pending',
      () async {
        final cubit = FamilyLinkCubit(repo);
        await cubit.load();
        when(
          () => repo.respondLinkRequest('r1', accept: true),
        ).thenAnswer((_) async => const Result.success(null));
        // GET reload sau POST treo lại
        final reloadGet = Completer<ApiResult<List<ParentLinkRequestModel>>>();
        when(
          () => repo.getIncomingLinkRequests(),
        ).thenAnswer((_) => reloadGet.future);
        clearInteractions(repo);

        final accept = cubit.respondToRequest('r1', accept: true);
        await Future<void>.delayed(Duration.zero);
        verify(() => repo.respondLinkRequest('r1', accept: true)).called(1);

        // Suốt lúc GET chờ: vẫn khóa, mọi thao tác ghi/refresh bị bỏ
        expect((cubit.state as FamilyLinkSuccess).respondingRequestId, 'r1');
        await cubit.respondToRequest('r1', accept: false);
        await cubit.unlinkParent('p1');
        await cubit.refresh();
        expect((cubit.state as FamilyLinkSuccess).respondingRequestId, 'r1');
        verifyNever(() => repo.respondLinkRequest('r1', accept: false));
        verifyNever(() => repo.unlinkParent(any()));
        verify(() => repo.getIncomingLinkRequests()).called(1);

        reloadGet.complete(const Result.success([]));
        await accept;

        final state = cubit.state as FamilyLinkSuccess;
        expect(state.isResponding, isFalse);
        expect(state.pendingRequests, isEmpty);
        await cubit.close();
      },
    );

    test('should not emit after close when POST resolves late', () async {
      final cubit = FamilyLinkCubit(repo);
      await cubit.load();
      final post = Completer<ApiResult<void>>();
      when(
        () => repo.respondLinkRequest('r1', accept: true),
      ).thenAnswer((_) => post.future);

      final accept = cubit.respondToRequest('r1', accept: true);
      await cubit.close();
      post.complete(const Result.success(null));

      await expectLater(accept, completes);
    });

    blocTest<FamilyLinkCubit, FamilyLinkState>(
      'load should keep per-list failure when only requests fail',
      setUp: () {
        when(() => repo.getIncomingLinkRequests()).thenAnswer(
          (_) async => const Result.failure(NetworkFailure('mất mạng')),
        );
      },
      build: () => FamilyLinkCubit(repo),
      act: (c) => c.load(),
      skip: 1,
      expect: () => [
        isA<FamilyLinkSuccess>()
            .having(
              (s) => s.pendingRequestsFailure,
              'requestsFailure',
              const NetworkFailure('mất mạng'),
            )
            .having((s) => s.linkedParentsFailure, 'parentsFailure', isNull),
      ],
    );

    blocTest<FamilyLinkCubit, FamilyLinkState>(
      'refresh should keep old lists when both reloads fail',
      setUp: () {
        when(() => repo.getIncomingLinkRequests()).thenAnswer(
          (_) async => const Result.failure(NetworkFailure('mất mạng')),
        );
        when(() => repo.getLinkedParents()).thenAnswer(
          (_) async => const Result.failure(NetworkFailure('mất mạng')),
        );
      },
      build: () => FamilyLinkCubit(repo),
      seed: () => seeded,
      act: (c) => c.refresh(),
      expect: () => [
        isA<FamilyLinkSuccess>()
            .having((s) => s.pendingRequests, 'pending', [_request])
            .having((s) => s.pendingRequestsFailure, 'f1', isNotNull)
            .having((s) => s.linkedParentsFailure, 'f2', isNotNull),
      ],
    );
  });
}
