import 'package:dio/dio.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/network/dio_error_mapper.dart';

/// Chạy request, map Dio/parse error sang [Failure] (không lộ e.toString()).
Future<ApiResult<T>> runParentReportRequest<T>(
  Future<T> Function() work,
) async {
  try {
    return Result.success(await work());
  } on DioException catch (e) {
    return Result.failure(
      e.error is Failure ? e.error! as Failure : DioErrorMapper.map(e),
    );
  } on FormatException {
    return const Result.failure(UnknownFailure());
  } catch (_) {
    return const Result.failure(UnknownFailure());
  }
}

/// Lấy `data` từ envelope `{message, data}`; sai shape → FormatException.
Map<Object?, Object?> parentReportData(Object? body) {
  if (body is Map && body['data'] is Map) {
    return body['data'] as Map<Object?, Object?>;
  }
  throw const FormatException('unexpected envelope');
}
