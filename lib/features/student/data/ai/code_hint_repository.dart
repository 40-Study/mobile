import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/data/ai/ai_errors.dart';

/// Loại lỗi của lần nộp gần nhất (`error_category`, rule-based ở backend).
enum CodeHintCategory {
  syntax,
  runtime,
  memoryLimit,
  timeLimit,
  wrongAnswer;

  static CodeHintCategory? parse(Object? raw) => switch (raw) {
    'syntax' => syntax,
    'runtime' => runtime,
    'mle' => memoryLimit,
    'tle' => timeLimit,
    'wrong_answer' => wrongAnswer,
    _ => null,
  };
}

/// Body `POST /api/ai/code-hint` (`dto.AICodeHintRequest`): đúng một trong
/// [assignmentId] / [lessonContentId].
class CodeHintRequest extends Equatable {
  const CodeHintRequest({
    this.assignmentId,
    this.lessonContentId,
    required this.language,
    required this.sourceCode,
    this.lastSubmissionId,
    required this.hintLevel,
  });

  static const maxLevel = 3;

  /// Backend đếm theo rune (`aiHintSourceMaxRunes`).
  static const maxSourceRunes = 20000;

  final String? assignmentId;

  /// Id của `lesson_contents`, không phải id bài tập.
  final String? lessonContentId;
  final String language;
  final String sourceCode;
  final String? lastSubmissionId;

  /// 1 nhẹ, 2 cụ thể hơn, 3 gần đáp án.
  final int hintLevel;

  CodeHintRequest atLevel(int level) => CodeHintRequest(
    assignmentId: assignmentId,
    lessonContentId: lessonContentId,
    language: language,
    sourceCode: sourceCode,
    lastSubmissionId: lastSubmissionId,
    hintLevel: level,
  );

  Map<String, dynamic> toJson() => {
    'assignment_id': ?assignmentId,
    'lesson_content_id': ?lessonContentId,
    'language': language,
    'source_code': sourceCode,
    'last_submission_id': ?lastSubmissionId,
    'hint_level': hintLevel,
  };

  @override
  List<Object?> get props => [
    assignmentId,
    lessonContentId,
    language,
    sourceCode,
    lastSubmissionId,
    hintLevel,
  ];
}

/// `dto.AICodeHintResponse`. [hint] null khi AI bận (503 `ai_unavailable`):
/// backend vẫn gửi [category] để hiện loại lỗi.
class CodeHint extends Equatable {
  const CodeHint({required this.level, this.hint, this.category});

  final int level;
  final String? hint;
  final CodeHintCategory? category;

  bool get available => hint != null && hint!.trim().isNotEmpty;

  static CodeHint? tryParse(Object? raw, {required int level}) {
    if (raw is! Map) return null;
    final lv = raw['hint_level'];
    final hint = raw['hint'];
    return CodeHint(
      level: lv is num ? lv.toInt() : level,
      hint: hint is String ? hint : null,
      category: CodeHintCategory.parse(raw['error_category']),
    );
  }

  @override
  List<Object?> get props => [level, hint, category];
}

/// Gợi ý code bằng AI (`ai_router.go` POST /ai/code-hint, 10 lần/phút,
/// không tốn xu, không áp dụng cho cuộc thi).
abstract interface class CodeHintRepository {
  Future<ApiResult<CodeHint>> codeHint(CodeHintRequest request);
}

class CodeHintRepositoryImpl implements CodeHintRepository {
  CodeHintRepositoryImpl(this._dio);

  final Dio _dio;

  // Backend chờ AI tối đa 60s (aiChatTimeout)
  static const _timeout = Duration(seconds: 75);

  @override
  Future<ApiResult<CodeHint>> codeHint(CodeHintRequest request) async {
    try {
      final res = await _dio.post<dynamic>(
        '/api/ai/code-hint',
        data: request.toJson(),
        options: Options(receiveTimeout: _timeout),
      );
      final body = res.data;
      final hint = CodeHint.tryParse(
        body is Map ? body['data'] : null,
        level: request.hintLevel,
      );
      if (hint == null) return const Result.failure(aiInvalidResponseFailure);
      return Result.success(hint);
    } on DioException catch (e) {
      final response = e.response;
      final data = response?.data;
      final status = response?.statusCode ?? 0;
      if (status == 429) {
        final header = int.tryParse(
          response!.headers.value('retry-after')?.trim() ?? '',
        );
        return Result.failure(aiRateLimitedFailure(header));
      }
      if (status == 503 && data is Map) {
        final code = data['code'] ?? data['error'];
        if (code == AiErrorCodes.unavailable) {
          return Result.success(
            CodeHint(
              level: request.hintLevel,
              category: CodeHintCategory.parse(data['error_category']),
            ),
          );
        }
      }
      return Result.failure(DioErrorMapper.map(e));
    } catch (_) {
      return const Result.failure(aiInvalidResponseFailure);
    }
  }
}

CodeHintRepository? _instance;

/// Dựng từ Dio trong container (chưa đăng ký injectable để không đụng file
/// DI sinh tự động), giống `codeSubmissionRepository()`.
CodeHintRepository codeHintRepository() {
  if (diContainer.isRegistered<CodeHintRepository>()) {
    return diContainer<CodeHintRepository>();
  }
  return _instance ??= CodeHintRepositoryImpl(diContainer<Dio>());
}
