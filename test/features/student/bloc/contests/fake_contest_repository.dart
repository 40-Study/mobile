import 'dart:async';

import 'package:study/core/error/result.dart';
import 'package:study/features/student/data/contests/contest_models.dart';
import 'package:study/features/student/data/contests/contest_repository.dart';

/// Fake repo điều khiển được bằng Completer để test race/stale.
class FakeContestRepository implements ContestRepository {
  final listCalls = <(ContestListTab, int)>[];
  final listResponses = <Completer<ApiResult<ContestPage<ContestSummary>>>>[];
  ApiResult<ContestDetail>? detailResult;
  int detailCalls = 0;
  final detailKeys = <String>[];
  Completer<ApiResult<void>>? joinCompleter;
  int joinCalls = 0;
  ApiResult<ContestSession>? startResult;
  int startCalls = 0;
  final submitCompleters = <Completer<ApiResult<ContestSubmitResult>>>[];
  final submittedAnswers = <Map<String, ContestAnswerDraft>>[];
  final drafts = <String, Map<String, ContestAnswerDraft>>{};

  @override
  Future<ApiResult<ContestPage<ContestSummary>>> list(
    ContestListTab tab, {
    int page = 1,
  }) {
    listCalls.add((tab, page));
    final c = Completer<ApiResult<ContestPage<ContestSummary>>>();
    listResponses.add(c);
    return c.future;
  }

  @override
  Future<ApiResult<ContestDetail>> detail(String slugOrId) async {
    detailCalls++;
    detailKeys.add(slugOrId);
    return detailResult!;
  }

  @override
  Future<ApiResult<void>> join(String contestId) {
    joinCalls++;
    return joinCompleter!.future;
  }

  @override
  Future<ApiResult<ContestSession>> start(String contestId) async {
    startCalls++;
    return startResult!;
  }

  @override
  Future<ApiResult<ContestSubmitResult>> submit(
    String contestId, {
    required String attemptId,
    required List<ContestQuestion> questions,
    required Map<String, ContestAnswerDraft> answers,
  }) {
    submittedAnswers.add(Map.of(answers));
    final c = Completer<ApiResult<ContestSubmitResult>>();
    submitCompleters.add(c);
    return c.future;
  }

  /// Đáp án mỗi lần PUT /draft; [serverDraftResult] null → thành công.
  final serverDrafts = <Map<String, ContestAnswerDraft>>[];
  ApiResult<void>? serverDraftResult;

  @override
  Future<ApiResult<void>> saveServerDraft(
    String contestId, {
    required String attemptId,
    required List<ContestQuestion> questions,
    required Map<String, ContestAnswerDraft> answers,
  }) async {
    serverDrafts.add(Map.of(answers));
    return serverDraftResult ?? const Result.success(null);
  }

  ApiResult<ContestMyResult>? myResultValue;
  ApiResult<ContestLeaderboardPage>? leaderboardValue;
  ApiResult<ContestCertificate>? certificateValue;

  @override
  Future<ApiResult<ContestMyResult>> myResult(String contestId) async =>
      myResultValue!;

  @override
  Future<ApiResult<ContestLeaderboardPage>> leaderboard(
    String contestId, {
    int page = 1,
  }) async => leaderboardValue!;

  @override
  Future<ApiResult<ContestCertificate>> certificate(String contestId) async =>
      certificateValue!;

  @override
  Future<Map<String, ContestAnswerDraft>> loadDraft(String attemptId) async =>
      Map.of(drafts[attemptId] ?? const {});

  @override
  Future<void> saveDraft(
    String attemptId,
    Map<String, ContestAnswerDraft> answers, {
    DateTime? deadline,
  }) async => drafts[attemptId] = Map.of(answers);

  @override
  Future<void> clearDraft(String attemptId) async => drafts.remove(attemptId);
}
