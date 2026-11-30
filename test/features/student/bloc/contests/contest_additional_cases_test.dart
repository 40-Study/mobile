@Timeout(Duration(seconds: 60))
library;

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/contests/contest_certificate_cubit.dart';
import 'package:study/features/student/bloc/contests/contest_leaderboard_cubit.dart';
import 'package:study/features/student/bloc/contests/contest_list_cubit.dart';
import 'package:study/features/student/bloc/contests/contest_result_cubit.dart';
import 'package:study/features/student/data/contests/contest_models.dart';

import '../../fixtures/contest_fixture.dart';
import 'fake_contest_repository.dart';

class _Repository extends FakeContestRepository {
  final certificates = <Completer<ApiResult<ContestCertificate>>>[];
  final results = <Completer<ApiResult<ContestMyResult>>>[];
  final boards = <Completer<ApiResult<ContestLeaderboardPage>>>[];
  final boardCalls = <(String, int)>[];

  @override
  Future<ApiResult<ContestCertificate>> certificate(String id) {
    final pending = Completer<ApiResult<ContestCertificate>>();
    certificates.add(pending);
    return pending.future;
  }

  @override
  Future<ApiResult<ContestMyResult>> myResult(String id) {
    final pending = Completer<ApiResult<ContestMyResult>>();
    results.add(pending);
    return pending.future;
  }

  @override
  Future<ApiResult<ContestLeaderboardPage>> leaderboard(
    String id, {
    int page = 1,
  }) {
    boardCalls.add((id, page));
    final pending = Completer<ApiResult<ContestLeaderboardPage>>();
    boards.add(pending);
    return pending.future;
  }
}

ContestLeaderboardPage _board(int page, {int pages = 2}) =>
    ContestLeaderboardPage(
      page: ContestPage(
        items: [ContestLeaderboardEntry(rank: page, userName: 'User $page')],
        page: page,
        totalPages: pages,
        totalCount: pages,
      ),
      finalized: true,
    );

void main() {
  group('ContestCertificateCubit', () {
    test(
      'should ignore stale certificate and ignore completion after close',
      () async {
        final repo = _Repository();
        final cubit = ContestCertificateCubit(repo);
        final old = cubit.load('old');
        final current = cubit.load('current');
        final cert = ContestCertificate.tryParse(certificateJson())!;
        repo.certificates.last.complete(Result.success(cert));
        await current;
        repo.certificates.first.complete(
          const Result.failure(ServerFailure(statusCode: 404)),
        );
        await old;
        expect(cubit.state.certificate, cert);
        final pending = cubit.load('closed');
        await cubit.close();
        repo.certificates.last.complete(Result.success(cert));
        await pending;
        expect(cubit.state.status, ContestCertificateStatus.loading);
      },
    );
    test(
      'should retry certificate once while loading and recover from 500',
      () async {
        final repo = _Repository();
        final cubit = ContestCertificateCubit(repo);
        addTearDown(cubit.close);
        await cubit.retry();
        expect(repo.certificates, isEmpty);
        final load = cubit.load(contestId);
        await cubit.retry();
        expect(repo.certificates, hasLength(1));
        repo.certificates.single.complete(
          const Result.failure(ServerFailure(statusCode: 500)),
        );
        await load;
        expect(cubit.state.failure, isA<ServerFailure>());
        final retry = cubit.retry();
        repo.certificates.last.complete(
          Result.success(ContestCertificate.tryParse(certificateJson())!),
        );
        await retry;
        expect(cubit.state.status, ContestCertificateStatus.success);
        expect(cubit.state.failure, isNull);
      },
    );
  });
  group('ContestResultCubit', () {
    test('should drop stale result and recover on retry', () async {
      final repo = _Repository();
      final cubit = ContestResultCubit(repo);
      addTearDown(cubit.close);
      final old = cubit.load('old');
      final latest = cubit.load('current');
      repo.results.last.complete(const Result.failure(UnauthorizedFailure()));
      await latest;
      repo.results.first.complete(
        Result.success(ContestMyResult.tryParse(myResultJson())!),
      );
      await old;
      expect(cubit.state.failure, isA<UnauthorizedFailure>());
      expect(cubit.state.result, isNull);
      final retry = cubit.retry();
      await cubit.retry();
      expect(repo.results, hasLength(3));
      repo.results.last.complete(
        Result.success(
          ContestMyResult.tryParse(myResultJson(answersOpen: true))!,
        ),
      );
      await retry;
      expect(cubit.state.result!.questions, hasLength(1));
      expect(cubit.state.failure, isNull);
    });
    test(
      'should retain server result when refresh fails',
      () async {
        final repo = FakeContestRepository()
          ..myResultValue = Result.success(
            ContestMyResult.tryParse(myResultJson())!,
          );
        final cubit = ContestResultCubit(repo);
        addTearDown(cubit.close);
        await cubit.load(contestId);
        final original = cubit.state.result;
        repo.myResultValue = const Result.failure(NetworkFailure());
        await cubit.retry();
        expect(cubit.state.result, original);
        expect(cubit.state.failure, isA<NetworkFailure>());
      },
    );
  });
  group('ContestLeaderboardCubit', () {
    test('should guard duplicate pagination and retry failed page without '
        'losing entries', () async {
      final repo = _Repository();
      final cubit = ContestLeaderboardCubit(repo);
      addTearDown(cubit.close);
      final first = cubit.load(contestId);
      repo.boards.single.complete(Result.success(_board(1)));
      await first;
      final more = cubit.loadMore();
      await cubit.loadMore();
      expect(repo.boardCalls, [(contestId, 1), (contestId, 2)]);
      repo.boards.last.complete(const Result.failure(NetworkFailure.timeout()));
      await more;
      expect(cubit.state.entries.single.rank, 1);
      expect(cubit.state.loadMoreFailure, isA<NetworkFailure>());
      final retry = cubit.loadMore();
      repo.boards.last.complete(Result.success(_board(2)));
      await retry;
      expect(cubit.state.entries.map((e) => e.rank), [1, 2]);
      expect(cubit.state.loadMoreFailure, isNull);
      await cubit.loadMore();
      expect(repo.boardCalls, hasLength(3));
    });
    test('should drop stale leaderboard page after changing contest', () async {
      final repo = _Repository();
      final cubit = ContestLeaderboardCubit(repo);
      addTearDown(cubit.close);
      final first = cubit.load('old');
      repo.boards.single.complete(Result.success(_board(1)));
      await first;
      final more = cubit.loadMore();
      final change = cubit.load('new');
      repo.boards.last.complete(Result.success(_board(7, pages: 7)));
      await change;
      repo.boards[1].complete(Result.success(_board(2)));
      await more;
      expect(cubit.state.entries.single.rank, 7);
      expect(cubit.state.page, 7);
    });
    test('should stop requesting leaderboard beyond twenty pages', () async {
      final repo = FakeContestRepository()
        ..leaderboardValue = Result.success(_board(20, pages: 1000000));
      final cubit = ContestLeaderboardCubit(repo);
      addTearDown(cubit.close);
      await cubit.load(contestId);
      expect(cubit.state.hasMore, isFalse);
      await cubit.loadMore();
      expect(cubit.state.page, 20);
      expect(cubit.state.loadingMore, isFalse);
    });
  });
  group('ContestListCubit', () {
    test(
      'should keep loaded contests when refresh fails',
      () async {
        final repo = FakeContestRepository();
        final cubit = ContestListCubit(repo);
        addTearDown(cubit.close);
        final first = cubit.load();
        repo.listResponses.single.complete(
          Result.success(
            ContestPage.tryParse(
              pageJson([contestSummaryJson()]),
              ContestSummary.tryParse,
            )!,
          ),
        );
        await first;
        final refresh = cubit.load();
        repo.listResponses.last.complete(
          const Result.failure(NetworkFailure()),
        );
        await refresh;
        expect(cubit.state.items.single.id, contestId);
        expect(cubit.state.failure, isA<NetworkFailure>());
      },
    );
  });
}
