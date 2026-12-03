import 'package:dio/dio.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/features/student/data/evaluations/session_evaluation_models.dart';

/// Đánh giá AI sau buổi học của chính học viên (session_evaluation_router.go).
class SessionEvaluationRepository {
  SessionEvaluationRepository(this._dio);

  final Dio _dio;

  static const pageSize = 20;

  Future<ApiResult<SessionEvaluationPage>> list({int page = 1}) => _get(
    '/api/me/session-evaluations',
    {'page': page, 'page_size': pageSize},
    SessionEvaluationPage.fromJson,
  );

  Future<ApiResult<SessionEvaluationDetail>> detail(String id) => _get(
    '/api/me/session-evaluations/${Uri.encodeComponent(id)}',
    const {},
    (data) {
      if (data is! Map<String, dynamic>) throw const FormatException();
      return SessionEvaluationDetail.fromJson(data);
    },
  );

  Future<ApiResult<T>> _get<T>(
    String path,
    Map<String, dynamic> query,
    T Function(Object?) parse,
  ) async {
    try {
      final response = await _dio.get<dynamic>(path, queryParameters: query);
      final body = response.data;
      if (body is! Map<String, dynamic> || !body.containsKey('data')) {
        return const Result.failure(UnknownFailure());
      }
      return Result.success(parse(body['data']));
    } on DioException catch (error) {
      final mapped = error.error;
      return Result.failure(
        mapped is Failure ? mapped : DioErrorMapper.map(error),
      );
    } on FormatException {
      return const Result.failure(UnknownFailure());
    } on TypeError {
      return const Result.failure(UnknownFailure());
    }
  }
}
