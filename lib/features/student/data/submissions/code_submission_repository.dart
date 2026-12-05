import 'package:equatable/equatable.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/data/submissions/code_draft_storage.dart';
import 'package:study/features/student/data/submissions/code_submission_models.dart';

/// Chạy thử / nộp / lịch sử code dùng chung cho bài tập lớp, bài học, cuộc thi.
abstract class CodeSubmissionRepository {
  /// Chạy test mẫu. Bài tập lớp: server chạy mẫu đầu tiên. Bài học / cuộc thi:
  /// chạy từng mẫu trong [samples] (tối đa [maxSampleRuns]).
  /// Mẫu sau lỗi (vd 429) → vẫn trả mẫu đã chạy + [CodeSampleRun.stoppedBy].
  Future<ApiResult<CodeSampleRun>> runSamples(
    CodeTarget target, {
    required String language,
    required String code,
    List<CodeSample> samples = const [],
  });

  Future<ApiResult<CodeRunOutput>> runCustom(
    CodeTarget target, {
    required String language,
    required String code,
    required String stdin,
  });

  /// [requestId]: UUID sinh 1 lần/lượt nộp (bài học, cuộc thi idempotent).
  /// Bài tập lớp trả bài nộp `pending` → gọi [submission] để lấy kết quả.
  Future<ApiResult<CodeJudgeResult>> submit(
    CodeTarget target, {
    required String language,
    required String code,
    required String requestId,
  });

  Future<ApiResult<CodeJudgeResult>> submission(String id);

  Future<ApiResult<List<CodeJudgeResult>>> history(String assignmentId);

  /// Một trang lịch sử nộp bài tập trong bài học ([exerciseId] =
  /// [LessonCodeTarget.exerciseId]). [passPercentage] để tính đạt/chưa.
  Future<ApiResult<CodeHistoryPage>> lessonHistory(
    String exerciseId, {
    int page = 1,
    int pageSize = lessonHistoryPageSize,
    int? passPercentage,
  });

  Future<ApiResult<List<CodeSample>>> assignmentSamples(String assignmentId);

  Future<ApiResult<LessonCodeExercise>> lessonExercise(
    String lessonId,
    String exerciseId,
  );

  Future<ApiResult<ContestCodeSession>> contestSession(String contestId);

  Future<ApiResult<ContestCodeSession>> contestStart(String contestId);

  Future<ApiResult<ContestCodeSession>> contestFinish(String contestId);

  Future<CodeDraft?> loadDraft(CodeTarget target);

  Future<DateTime?> saveDraft(CodeTarget target, String language, String code);

  Future<void> clearDraft(CodeTarget target);
}

/// Kết quả chạy mẫu; [stoppedBy] = lỗi làm dừng giữa chừng.
class CodeSampleRun extends Equatable {
  const CodeSampleRun(this.outputs, {this.stoppedBy});

  final List<CodeRunOutput> outputs;
  final Failure? stoppedBy;

  @override
  List<Object?> get props => [outputs, stoppedBy];
}

/// Backend chấm đồng bộ tới ~90 s → timeout nhận riêng, không đổi Dio chung.
const codeSubmitReceiveTimeout = Duration(seconds: 100);

/// Cỡ trang lịch sử nộp bài học (server tối đa 50).
const lessonHistoryPageSize = 20;

/// Số mẫu chạy tối đa mỗi lần bấm "Chạy thử" (rate limit 20/phút ở backend).
const maxSampleRuns = 3;
