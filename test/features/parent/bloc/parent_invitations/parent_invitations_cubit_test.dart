import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/bloc/parent_invitations/parent_invitations_cubit.dart';
import 'package:study/features/parent/data/models/parent_invitation_model.dart';
import 'package:study/features/parent/repository/parent_invitation_repository.dart';

class _Repo extends Mock implements ParentInvitationRepository {}

const _i1 = ParentInvitationModel(id: 'i1', studentName: 'An');
const _i2 = ParentInvitationModel(id: 'i2', studentName: 'Bình');

void main() {
  group('ParentInvitationsCubit', () {
    late _Repo repo;

    setUp(() {
      repo = _Repo();
      when(
        () => repo.getPending(),
      ).thenAnswer((_) async => const Result.success([_i1, _i2]));
    });

    test('should load pending invitations', () async {
      final cubit = ParentInvitationsCubit(repo);
      await cubit.load();
      expect(cubit.state.status, ParentInvitationsStatus.success);
      expect(cubit.state.invitations, [_i1, _i2]);
    });

    test(
      'should keep old list and set loadFailure when refresh fails',
      () async {
        final cubit = ParentInvitationsCubit(repo);
        await cubit.load();
        when(
          () => repo.getPending(),
        ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
        await cubit.load();
        expect(cubit.state.status, ParentInvitationsStatus.success);
        expect(cubit.state.invitations, hasLength(2));
        expect(cubit.state.loadFailure, isA<NetworkFailure>());
      },
    );

    test('should drop stale load response', () async {
      final slow = Completer<ApiResult<List<ParentInvitationModel>>>();
      when(() => repo.getPending()).thenAnswer((_) => slow.future);
      final cubit = ParentInvitationsCubit(repo);
      final first = cubit.load();
      when(
        () => repo.getPending(),
      ).thenAnswer((_) async => const Result.success([_i2]));
      await cubit.load();
      slow.complete(const Result.success([_i1, _i2]));
      await first;
      expect(cubit.state.invitations, [_i2]);
    });

    test('should accept, remove item and bump childrenSyncSeq', () async {
      when(
        () => repo.respond('i1', accept: true),
      ).thenAnswer((_) async => const Result.success(null));
      final cubit = ParentInvitationsCubit(repo);
      await cubit.load();
      await cubit.respond('i1', accept: true);
      expect(cubit.state.invitations, [_i2]);
      expect(cubit.state.childrenSyncSeq, 1);
      expect(cubit.state.notice?.accepted, isTrue);
      expect(cubit.state.notice?.isError, isFalse);
      expect(cubit.state.respondingId, isNull);
    });

    test('should track which action is running', () async {
      final pending = Completer<ApiResult<void>>();
      when(
        () => repo.respond('i1', accept: false),
      ).thenAnswer((_) => pending.future);
      final cubit = ParentInvitationsCubit(repo);
      await cubit.load();
      final f = cubit.respond('i1', accept: false);
      expect(cubit.state.respondingId, 'i1');
      expect(cubit.state.respondingAccept, isFalse);
      pending.complete(const Result.success(null));
      await f;
    });

    test('should drop in-flight load that started before respond', () async {
      when(
        () => repo.respond('i1', accept: true),
      ).thenAnswer((_) async => const Result.success(null));
      final cubit = ParentInvitationsCubit(repo);
      await cubit.load();
      // GET bay trước khi POST xong, trả list cũ còn i1
      final slow = Completer<ApiResult<List<ParentInvitationModel>>>();
      when(() => repo.getPending()).thenAnswer((_) => slow.future);
      final refresh = cubit.load();
      await cubit.respond('i1', accept: true);
      slow.complete(const Result.success([_i1, _i2]));
      await refresh;
      expect(cubit.state.invitations, [_i2]);
    });

    test('should reject without bumping childrenSyncSeq', () async {
      when(
        () => repo.respond('i1', accept: false),
      ).thenAnswer((_) async => const Result.success(null));
      final cubit = ParentInvitationsCubit(repo);
      await cubit.load();
      await cubit.respond('i1', accept: false);
      expect(cubit.state.invitations, [_i2]);
      expect(cubit.state.childrenSyncSeq, 0);
    });

    test('should ignore duplicate respond while busy', () async {
      final pending = Completer<ApiResult<void>>();
      when(
        () => repo.respond(any(), accept: any(named: 'accept')),
      ).thenAnswer((_) => pending.future);
      final cubit = ParentInvitationsCubit(repo);
      await cubit.load();
      final first = cubit.respond('i1', accept: true);
      await cubit.respond('i2', accept: true);
      pending.complete(const Result.success(null));
      await first;
      verify(() => repo.respond(any(), accept: any(named: 'accept'))).called(1);
    });

    test('should keep item, show error and reload on 400', () async {
      when(() => repo.respond('i1', accept: true)).thenAnswer(
        (_) async =>
            const Result.failure(ServerFailure(statusCode: 400, message: 'x')),
      );
      final cubit = ParentInvitationsCubit(repo);
      await cubit.load();
      await cubit.respond('i1', accept: true);
      expect(cubit.state.notice?.isError, isTrue);
      expect(cubit.state.childrenSyncSeq, 0);
      verify(() => repo.getPending()).called(2);
    });
  });
}
