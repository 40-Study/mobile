import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/features/student/data/sessions/session_attendance_record.dart';
import 'package:study/features/student/data/sessions/session_checkin_api_client.dart';

abstract class SessionCheckInRepository {
  /// Điểm danh của mình cho buổi [sessionId]; null = chưa có
  Future<ApiResult<SessionAttendanceRecord?>> getMyAttendance(String sessionId);
  Future<ApiResult<SessionAttendanceRecord>> checkIn(String sessionId);
  Future<ApiResult<SessionAttendanceRecord>> checkOut(String sessionId);
}

@LazySingleton(as: SessionCheckInRepository)
class SessionCheckInRepositoryImpl implements SessionCheckInRepository {
  SessionCheckInRepositoryImpl(Dio dio) : _api = SessionCheckInApiClient(dio);

  final SessionCheckInApiClient _api;

  @override
  Future<ApiResult<SessionAttendanceRecord?>> getMyAttendance(
    String sessionId,
  ) => _guard(() async {
    final body = (await _api.getMyAttendances()).data;
    final data = body is Map ? body['data'] : null;
    final list = data is Map ? data['attendances'] : null;
    if (list is! List) throw const FormatException('attendances missing');
    for (final raw in list) {
      final record = SessionAttendanceRecord.tryParse(raw);
      if (record?.sessionId == sessionId) return record;
    }
    return null;
  });

  @override
  Future<ApiResult<SessionAttendanceRecord>> checkIn(String sessionId) =>
      _guard(() async => _record((await _api.checkIn(sessionId)).data));

  @override
  Future<ApiResult<SessionAttendanceRecord>> checkOut(String sessionId) =>
      _guard(() async => _record((await _api.checkOut(sessionId)).data));

  SessionAttendanceRecord _record(dynamic body) {
    final record = SessionAttendanceRecord.tryParse(
      body is Map ? body['data'] : null,
    );
    if (record == null) throw const FormatException('attendance missing');
    return record;
  }

  Future<ApiResult<T>> _guard<T>(Future<T> Function() run) async {
    try {
      return Result.success(await run());
    } on DioException catch (e) {
      final mapped = e.error;
      return Result.failure(mapped is Failure ? mapped : DioErrorMapper.map(e));
    } on FormatException {
      return const Result.failure(UnknownFailure());
    }
  }
}
