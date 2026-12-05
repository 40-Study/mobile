import 'package:study/core/error/result.dart';
import 'package:study/features/student/data/contests/contest_models.dart';

/// Tab danh sách: phase công khai hoặc "của tôi".
enum ContestListTab { all, active, upcoming, ended, finalized, mine }

abstract class ContestRepository {
  Future<ApiResult<ContestPage<ContestSummary>>> list(
    ContestListTab tab, {
    int page = 1,
  });

  /// [slugOrId]: slug hoặc id (UUID) của cuộc thi.
  Future<ApiResult<ContestDetail>> detail(String slugOrId);

  Future<ApiResult<void>> join(String contestId);

  Future<ApiResult<ContestSession>> start(String contestId);

  Future<ApiResult<ContestSubmitResult>> submit(
    String contestId, {
    required String attemptId,
    required List<ContestQuestion> questions,
    required Map<String, ContestAnswerDraft> answers,
  });

  /// PUT /draft: lưu đáp án đang làm lên server để mở lại trên máy khác.
  Future<ApiResult<void>> saveServerDraft(
    String contestId, {
    required String attemptId,
    required List<ContestQuestion> questions,
    required Map<String, ContestAnswerDraft> answers,
  });

  Future<ApiResult<ContestMyResult>> myResult(String contestId);

  Future<ApiResult<ContestLeaderboardPage>> leaderboard(
    String contestId, {
    int page = 1,
  });

  Future<ApiResult<ContestCertificate>> certificate(String contestId);

  /// Nháp đáp án theo user + attempt, lưu bền để khôi phục khi app bị kill.
  Future<Map<String, ContestAnswerDraft>> loadDraft(String attemptId);

  Future<void> saveDraft(
    String attemptId,
    Map<String, ContestAnswerDraft> answers, {
    DateTime? deadline,
  });

  Future<void> clearDraft(String attemptId);
}
