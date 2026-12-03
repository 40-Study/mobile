import 'package:dio/dio.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/features/student/data/reports/report_models.dart';

/// Code gắn khi backend báo trùng (400, body chỉ có `error`, không có `code`).
const reportDuplicateCode = 'REPORT_DUPLICATE';

abstract interface class ReportsRepository {
  Future<ApiResult<void>> create({
    required ReportTargetType type,
    required String id,
    required ReportReason reason,
    String? description,
  });

  Future<ApiResult<StudentReportPage>> myReports({int page = 1});

  Future<ApiResult<StudentReport>> getReport(String id);
}

class DioReportsRepository implements ReportsRepository {
  DioReportsRepository(this._dio);

  static const pageSize = 20;

  final Dio _dio;

  @override
  Future<ApiResult<void>> create({
    required ReportTargetType type,
    required String id,
    required ReportReason reason,
    String? description,
  }) async {
    final note = description?.trim() ?? '';
    try {
      await _dio.post<Object?>(
        '/api/reports/',
        data: {
          'reported_type': type.wire,
          'reported_id': id,
          'reason': reason.wire,
          if (note.isNotEmpty) 'description': note,
        },
      );
      return const Result.success(null);
    } on DioException catch (error) {
      return Result.failure(_failure(error));
    }
  }

  @override
  Future<ApiResult<StudentReportPage>> myReports({int page = 1}) => _get(
    '/api/reports/my',
    StudentReportPage.tryParse,
    query: {'page': page, 'page_size': pageSize},
  );

  @override
  Future<ApiResult<StudentReport>> getReport(String id) =>
      _get('/api/reports/${Uri.encodeComponent(id)}', StudentReport.tryParse);

  Future<ApiResult<T>> _get<T>(
    String path,
    T? Function(Object?) parse, {
    Map<String, dynamic>? query,
  }) async {
    try {
      final response = await _dio.get<Object?>(path, queryParameters: query);
      final body = response.data;
      final value = parse(body is Map<String, dynamic> ? body['data'] : null);
      return value == null
          ? const Result.failure(UnknownFailure())
          : Result.success(value);
    } on DioException catch (error) {
      return Result.failure(_failure(error));
    }
  }

  static Failure _failure(DioException error) {
    final mapped = error.error is Failure
        ? error.error! as Failure
        : DioErrorMapper.map(error);
    // Trùng chỉ có câu `error` (mã chung) → gắn code riêng cho UI
    if (mapped is ServerFailure &&
        mapped.statusCode == 400 &&
        '${mapped.detail ?? ''} ${mapped.message ?? ''}'.contains(
          'already reported',
        )) {
      return ServerFailure(
        message: mapped.message,
        code: reportDuplicateCode,
        statusCode: 400,
      );
    }
    return mapped;
  }
}
