import 'package:dio/dio.dart';
import 'package:study/core/error/failures.dart';

/// 403 của route `/parent/children/:id/*` (chưa liên kết / con tắt quyền):
/// mục "Tất cả các con" bỏ qua con này thay vì báo lỗi cả mục.
bool isParentChildForbidden(Object error) {
  final failure = error is DioException ? error.error : error;
  if (failure is ServerFailure && failure.statusCode == 403) return true;
  return error is DioException && error.response?.statusCode == 403;
}
