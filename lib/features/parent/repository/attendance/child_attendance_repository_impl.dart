import 'package:dio/dio.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/features/parent/data/attendance/child_attendance_models.dart';
import 'package:study/features/parent/data/attendance/parent_attendance_api_client.dart';
import 'package:study/features/parent/repository/attendance/child_attendance_repository.dart';

class ChildAttendanceRepositoryImpl implements ChildAttendanceRepository {
  ChildAttendanceRepositoryImpl(this._api);

  final ParentAttendanceApiClient _api;

  static const pageSize = 20;

  @override
  Future<ApiResult<ChildAttendancePage>> getAttendance(
    String childId, {
    int page = 1,
  }) async {
    try {
      final response = await _api.getAttendance(
        childId,
        page: page,
        pageSize: pageSize,
      );
      final body = response.data;
      final data = body is Map ? body['data'] : null;
      if (data is! Map || data['records'] is! List) {
        return const Result.failure(UnknownFailure());
      }
      final records = <ChildAttendanceRecord>[];
      for (final raw in data['records'] as List) {
        // Bỏ dòng sai format thay vì hỏng cả trang
        final item = ChildAttendanceRecord.tryParse(raw);
        if (item != null) records.add(item);
      }
      final total = data['total'];
      return Result.success(
        ChildAttendancePage(
          records: records,
          stats: ChildAttendanceStats.fromJson(data['stats']),
          total: total is num ? total.toInt() : records.length,
          page: page,
          pageSize: pageSize,
        ),
      );
    } catch (error) {
      return Result.failure(mapParentFailure(error));
    }
  }
}

/// Map lỗi Dio sang [Failure]; giữ Failure interceptor đã gắn sẵn.
Failure mapParentFailure(Object error) {
  if (error is DioException) {
    final mapped = error.error;
    return mapped is Failure ? mapped : DioErrorMapper.map(error);
  }
  return const UnknownFailure();
}
