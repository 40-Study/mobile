import 'package:dio/dio.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/features/student/data/submissions/code_draft_storage.dart';
import 'package:study/features/student/data/submissions/code_submission_api_client.dart';
import 'package:study/features/student/data/submissions/code_submission_errors.dart';
import 'package:study/features/student/data/submissions/code_submission_models.dart';
import 'package:study/features/student/data/submissions/code_submission_repository.dart';
import 'package:uuid/uuid.dart';

class CodeSubmissionRepositoryImpl implements CodeSubmissionRepository {
  CodeSubmissionRepositoryImpl(
    this._api,
    this._drafts, {
    String Function()? newId,
  }) : _newId = newId ?? (() => const Uuid().v4());

  final CodeSubmissionApiClient _api;
  final CodeDraftStorage _drafts;
  final String Function() _newId;

  @override
  Future<ApiResult<CodeSampleRun>> runSamples(
    CodeTarget target, {
    required String language,
    required String code,
    List<CodeSample> samples = const [],
  }) async {
    if (target case AssignmentCodeTarget(:final assignmentId)) {
      return _guard(() async {
        final res = await _api.runAssignment({
          'assignment_id': assignmentId,
          'language': language,
          'code': code,
        });
        final out = CodeRunOutput.fromAssignmentRun(
          res.data,
          sample: samples.isEmpty ? null : samples.first,
        );
        return out == null ? null : CodeSampleRun([out]);
      });
    }
    // Server chỉ chạy stdin → chạy lần lượt từng mẫu rồi so output
    final picked = samples.take(maxSampleRuns).toList();
    final outs = <CodeRunOutput>[];
    for (final sample in picked.isEmpty ? <CodeSample?>[null] : picked) {
      final res = await _guard(() async {
        final raw = await _runStdin(target, language, code, sample?.input);
        return CodeRunOutput.fromContestRun(raw, sample: sample);
      });
      final failure = res.errorOrNull;
      if (failure != null) {
        // Giữ mẫu đã chạy xong (vd chạm rate limit 20/phút ở mẫu sau)
        return outs.isEmpty
            ? Result.failure(failure)
            : Result.success(CodeSampleRun(List.of(outs), stoppedBy: failure));
      }
      final out = res.valueOrNull!;
      outs.add(out);
      // Lỗi biên dịch không phụ thuộc input → dừng sớm
      if (out.verdict == CodeVerdict.compilationError) break;
    }
    return Result.success(CodeSampleRun(outs));
  }

  @override
  Future<ApiResult<CodeRunOutput>> runCustom(
    CodeTarget target, {
    required String language,
    required String code,
    required String stdin,
  }) => _guard(() async {
    switch (target) {
      case AssignmentCodeTarget(:final assignmentId):
        final res = await _api.runAssignmentCustom({
          'assignment_id': assignmentId,
          'language': language,
          'code': code,
          'custom_input': stdin,
        });
        return CodeRunOutput.fromAssignmentRun(res.data);
      case LessonCodeTarget() || ContestCodeTarget():
        final raw = await _runStdin(target, language, code, stdin);
        return CodeRunOutput.fromContestRun(raw);
    }
  });

  Future<Object?> _runStdin(
    CodeTarget target,
    String language,
    String code,
    String? stdin,
  ) async {
    final body = <String, dynamic>{
      'request_id': _newId(),
      'language': language,
      'code': code,
      'stdin': stdin ?? '',
    };
    final res = switch (target) {
      LessonCodeTarget(:final lessonId, :final exerciseId) =>
        await _api.runLesson(lessonId, exerciseId, body),
      ContestCodeTarget(:final contestId, :final problemId) =>
        await _api.contestRun(contestId, {...body, 'problem_id': problemId}),
      AssignmentCodeTarget() => throw StateError('assignment uses /run'),
    };
    return _data(res.data);
  }

  @override
  Future<ApiResult<CodeJudgeResult>> submit(
    CodeTarget target, {
    required String language,
    required String code,
    required String requestId,
  }) => _guard(() async {
    switch (target) {
      case AssignmentCodeTarget(:final assignmentId):
        final res = await _api.submitAssignment({
          'assignment_id': assignmentId,
          'language': language,
          'code': code,
        }, options: _submitOptions);
        return CodeJudgeResult.fromAssignment(_data(res.data));
      case LessonCodeTarget(:final lessonId, :final exerciseId):
        final res = await _api.submitLesson(lessonId, exerciseId, {
          'request_id': requestId,
          'language': language,
          'code': code,
          'stdin': '',
        }, options: _submitOptions);
        return CodeJudgeResult.fromContest(_data(res.data), code: code);
      case ContestCodeTarget(:final contestId, :final problemId):
        final res = await _api.contestSubmit(contestId, {
          'request_id': requestId,
          'problem_id': problemId,
          'language': language,
          'code': code,
          'stdin': '',
        }, options: _submitOptions);
        return CodeJudgeResult.fromContest(_data(res.data), code: code);
    }
  });

  @override
  Future<ApiResult<CodeJudgeResult>> submission(String id) => _guard(() async {
    final res = await _api.submission(id);
    return CodeJudgeResult.fromAssignment(_data(res.data));
  });

  @override
  Future<ApiResult<List<CodeJudgeResult>>> history(String assignmentId) =>
      _guard(() async {
        final res = await _api.mySubmissions(assignmentId);
        final data = _data(res.data);
        if (data == null) return const <CodeJudgeResult>[];
        if (data is! List) return null;
        return data
            .map(CodeJudgeResult.fromAssignment)
            .whereType<CodeJudgeResult>()
            .toList();
      });

  @override
  Future<ApiResult<CodeHistoryPage>> lessonHistory(
    String exerciseId, {
    int page = 1,
    int pageSize = lessonHistoryPageSize,
    int? passPercentage,
  }) => _guard(() async {
    final res = await _api.myExerciseSubmissions(
      exerciseId,
      page: page,
      pageSize: pageSize,
    );
    // Envelope lồng: {message, data: {data: [...], total, page, page_size}}
    final body = _data(res.data);
    if (body is! Map) return null;
    final list = body['data'];
    if (list != null && list is! List) return null;
    int toInt(Object? v, int fallback) => v is num ? v.toInt() : fallback;
    return CodeHistoryPage(
      items: ((list as List?) ?? const [])
          .map(
            (raw) => CodeJudgeResult.fromLessonSubmission(
              raw,
              passPercentage: passPercentage,
            ),
          )
          .whereType<CodeJudgeResult>()
          .toList(),
      total: toInt(body['total'], 0),
      page: toInt(body['page'], page),
      pageSize: toInt(body['page_size'], pageSize),
    );
  });

  @override
  Future<ApiResult<List<CodeSample>>> assignmentSamples(String assignmentId) =>
      _guard(() async {
        final res = await _api.assignmentTestCases(assignmentId);
        final data = _data(res.data);
        if (data == null) return const <CodeSample>[];
        if (data is! List) return null;
        return [
          for (final t in data)
            if (t is Map && t['is_hidden'] != true)
              CodeSample(
                input: t['input']?.toString() ?? '',
                expected: t['expected_output']?.toString() ?? '',
              ),
        ];
      });

  @override
  Future<ApiResult<LessonCodeExercise>> lessonExercise(
    String lessonId,
    String exerciseId,
  ) => _guard(() async {
    final res = await _api.lessonExercise(lessonId, exerciseId);
    return LessonCodeExercise.tryParse(_data(res.data));
  });

  @override
  Future<ApiResult<ContestCodeSession>> contestSession(String contestId) =>
      _guard(() async {
        final res = await _api.contestSession(contestId);
        return ContestCodeSession.tryParse(_data(res.data));
      });

  @override
  Future<ApiResult<ContestCodeSession>> contestStart(String contestId) =>
      _guard(() async {
        final res = await _api.contestStart(contestId);
        return ContestCodeSession.tryParse(_data(res.data));
      });

  @override
  Future<ApiResult<ContestCodeSession>> contestFinish(String contestId) =>
      _guard(() async {
        final res = await _api.contestFinish(contestId);
        return ContestCodeSession.tryParse(_data(res.data));
      });

  @override
  Future<CodeDraft?> loadDraft(CodeTarget target) =>
      _drafts.load(target.draftKey);

  @override
  Future<DateTime?> saveDraft(
    CodeTarget target,
    String language,
    String code,
  ) => _drafts.save(target.draftKey, language, code);

  @override
  Future<void> clearDraft(CodeTarget target) => _drafts.clear(target.draftKey);

  static Options get _submitOptions =>
      Options(receiveTimeout: codeSubmitReceiveTimeout);

  static Object? _data(Object? body) => body is Map ? body['data'] : null;

  // Body sai format → UnknownFailure (không đưa lỗi thô ra UI)
  Future<ApiResult<T>> _guard<T>(Future<T?> Function() call) async {
    try {
      final value = await call();
      if (value == null) {
        return const Result.failure(UnknownFailure('Invalid code payload'));
      }
      return Result.success(value);
    } catch (e) {
      return Result.failure(_failure(e));
    }
  }

  static Failure _failure(Object e) {
    if (e is DioException) {
      final mapped = e.error;
      final failure = mapped is Failure ? mapped : DioErrorMapper.map(e);
      return _withRetryAfter(failure, e.response);
    }
    return const UnknownFailure();
  }

  // 429 của RateLimiter có `retry_after` (giây) ở gốc body → gắn vào errors
  static Failure _withRetryAfter(Failure f, Response<dynamic>? response) {
    final data = response?.data;
    if (f is! ServerFailure || f.statusCode != 429 || data is! Map) return f;
    final after = data['retry_after'];
    if (after is! num) return f;
    return ServerFailure(
      message: f.message,
      code: f.code,
      statusCode: 429,
      errors: [
        ...?f.errors,
        ValidationError(
          field: codeRetryAfterField,
          message: '${after.toInt()}',
        ),
      ],
    );
  }
}
