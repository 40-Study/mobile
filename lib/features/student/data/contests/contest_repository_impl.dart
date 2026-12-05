import 'package:dio/dio.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/features/student/data/contests/contest_api_client.dart';
import 'package:study/features/student/data/contests/contest_draft_storage.dart';
import 'package:study/features/student/data/contests/contest_models.dart';
import 'package:study/features/student/data/contests/contest_repository.dart';

class ContestRepositoryImpl implements ContestRepository {
  ContestRepositoryImpl(this._api, this._drafts);

  final ContestApiClient _api;
  final ContestDraftStorage _drafts;

  static const pageSize = 12;

  @override
  Future<ApiResult<ContestPage<ContestSummary>>> list(
    ContestListTab tab, {
    int page = 1,
  }) => _guard(() async {
    final response = tab == ContestListTab.mine
        ? await _api.myContests(page: page, limit: pageSize)
        : await _api.listContests(
            phase: _phase(tab),
            page: page,
            limit: pageSize,
          );
    return ContestPage.tryParse(_data(response.data), ContestSummary.tryParse);
  });

  static String? _phase(ContestListTab tab) => switch (tab) {
    ContestListTab.active => ContestPhase.active.apiValue,
    ContestListTab.upcoming => ContestPhase.upcoming.apiValue,
    ContestListTab.ended => ContestPhase.ended.apiValue,
    ContestListTab.finalized => ContestPhase.finalized.apiValue,
    ContestListTab.all || ContestListTab.mine => null,
  };

  @override
  Future<ApiResult<ContestDetail>> detail(String slugOrId) {
    final value = slugOrId.trim();
    // Không gọi `/contests/` rỗng (sẽ khớp route list)
    if (value.isEmpty) {
      return Future.value(
        const Result.failure(
          ServerFailure(statusCode: 404, code: 'CONTEST_NOT_FOUND'),
        ),
      );
    }
    return _guard(() async {
      final response = await _api.getContest(value);
      return ContestDetail.tryParse(_data(response.data));
    });
  }

  @override
  Future<ApiResult<void>> join(String contestId) async {
    try {
      await _api.join(contestId);
      return const Result.success(null);
    } catch (e) {
      return Result.failure(_failure(e));
    }
  }

  @override
  Future<ApiResult<ContestSession>> start(String contestId) => _guard(() async {
    final response = await _api.start(contestId);
    return ContestSession.tryParse(_data(response.data));
  });

  @override
  Future<ApiResult<ContestSubmitResult>> submit(
    String contestId, {
    required String attemptId,
    required List<ContestQuestion> questions,
    required Map<String, ContestAnswerDraft> answers,
  }) => _guard(() async {
    final response = await _api.submit(contestId, {
      'attempt_id': attemptId,
      'answers': buildSubmitAnswers(questions, answers),
    });
    return ContestSubmitResult.tryParse(_data(response.data));
  });

  @override
  Future<ApiResult<void>> saveServerDraft(
    String contestId, {
    required String attemptId,
    required List<ContestQuestion> questions,
    required Map<String, ContestAnswerDraft> answers,
  }) async {
    try {
      await _api.saveDraft(contestId, {
        'attempt_id': attemptId,
        'answers': buildSubmitAnswers(questions, answers),
      });
      return const Result.success(null);
    } catch (e) {
      return Result.failure(_failure(e));
    }
  }

  /// Chỉ gửi câu đã trả lời; câu trống server tự tính 0 điểm (giống web).
  static List<Map<String, dynamic>> buildSubmitAnswers(
    List<ContestQuestion> questions,
    Map<String, ContestAnswerDraft> answers,
  ) {
    final out = <Map<String, dynamic>>[];
    for (final q in questions) {
      final draft = answers[q.id];
      if (draft == null || !draft.isAnswered) continue;
      if (q.type == ContestQuestionType.fillBlank) {
        out.add({'question_id': q.id, 'text_answer': draft.text.trim()});
      } else if (draft.selected.isNotEmpty) {
        out.add({
          'question_id': q.id,
          'selected_answer_ids': List<String>.of(draft.selected),
        });
      }
    }
    return out;
  }

  @override
  Future<ApiResult<ContestMyResult>> myResult(String contestId) =>
      _guard(() async {
        final response = await _api.myResult(contestId);
        return ContestMyResult.tryParse(_data(response.data));
      });

  @override
  Future<ApiResult<ContestLeaderboardPage>> leaderboard(
    String contestId, {
    int page = 1,
  }) => _guard(() async {
    final response = await _api.leaderboard(
      contestId,
      page: page,
      limit: pageSize,
    );
    final data = _data(response.data);
    final parsed = ContestPage.tryParse(data, ContestLeaderboardEntry.tryParse);
    if (parsed == null || data is! Map) return null;
    return ContestLeaderboardPage(
      page: parsed,
      finalized: data['finalized'] == true,
    );
  });

  @override
  Future<ApiResult<ContestCertificate>> certificate(String contestId) =>
      _guard(() async {
        final response = await _api.certificate(contestId);
        return ContestCertificate.tryParse(_data(response.data));
      });

  @override
  Future<Map<String, ContestAnswerDraft>> loadDraft(String attemptId) async {
    await _drafts.pruneExpired();
    return _drafts.load(attemptId);
  }

  @override
  Future<void> saveDraft(
    String attemptId,
    Map<String, ContestAnswerDraft> answers, {
    DateTime? deadline,
  }) => _drafts.save(attemptId, answers, deadline: deadline);

  @override
  Future<void> clearDraft(String attemptId) => _drafts.clear(attemptId);

  static Object? _data(Object? body) => body is Map ? body['data'] : null;

  // Map lỗi chung; body sai format → UnknownFailure
  Future<ApiResult<T>> _guard<T>(Future<T?> Function() call) async {
    try {
      final value = await call();
      if (value == null) {
        return const Result.failure(UnknownFailure('Invalid contest payload'));
      }
      return Result.success(value);
    } catch (e) {
      return Result.failure(_failure(e));
    }
  }

  static Failure _failure(Object e) {
    if (e is DioException) {
      // AuthInterceptor có thể đã gắn Failure vào error
      final mapped = e.error;
      return mapped is Failure ? mapped : DioErrorMapper.map(e);
    }
    return UnknownFailure(e.toString());
  }
}
