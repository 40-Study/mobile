import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/contests/contest_detail_cubit.dart';
import 'package:study/features/student/data/contests/contest_models.dart';

import '../../fixtures/contest_fixture.dart';
import 'fake_contest_repository.dart';

void main() {
  group('ContestDetailCubit', () {
    late FakeContestRepository repo;

    setUp(() {
      repo = FakeContestRepository()
        ..detailResult = Result.success(
          ContestDetail.tryParse(contestDetailJson(canJoin: true))!,
        );
    });

    test('should block duplicate join and reload detail on success', () async {
      final cubit = ContestDetailCubit(repo);
      await cubit.load(contestSlug);
      repo.joinCompleter = Completer();

      final join = cubit.join();
      unawaited(cubit.join());
      expect(repo.joinCalls, 1);
      expect(cubit.state.joining, isTrue);

      repo.detailResult = Result.success(
        ContestDetail.tryParse(
          contestDetailJson(participation: participationJson()),
        )!,
      );
      repo.joinCompleter!.complete(const Result.success(null));
      await join;

      expect(repo.detailCalls, 2);
      expect(cubit.state.joining, isFalse);
      expect(cubit.state.detail!.myParticipation, isNotNull);
      await cubit.close();
    });

    test('should keep detail and expose join failure', () async {
      final cubit = ContestDetailCubit(repo);
      await cubit.load(contestSlug);
      repo.joinCompleter = Completer()
        ..complete(
          const Result.failure(
            ServerFailure(statusCode: 409, code: 'CONTEST_FULL'),
          ),
        );

      await cubit.join();

      expect(cubit.state.joinFailure!.code, 'CONTEST_FULL');
      expect(cubit.state.detail, isNotNull);
      expect(repo.detailCalls, 1);
      await cubit.close();
    });

    test('should emit failure without detail on load error', () async {
      repo.detailResult = const Result.failure(
        ServerFailure(statusCode: 404, code: 'CONTEST_NOT_FOUND'),
      );
      final cubit = ContestDetailCubit(repo);
      await cubit.load('missing');
      expect(cubit.state.status, ContestDetailStatus.failure);
      expect(cubit.state.detail, isNull);
      await cubit.close();
    });
  });
}
