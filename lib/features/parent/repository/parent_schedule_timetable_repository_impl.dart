import 'dart:async';

import 'package:dio/dio.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/features/parent/data/models/parent_timetable_entry.dart';
import 'package:study/features/parent/data/parent_timetable_api_client.dart';
import 'package:study/features/parent/repository/parent_schedule_timetable_repository.dart';

class ParentScheduleTimetableRepositoryImpl
    implements ParentScheduleTimetableRepository {
  ParentScheduleTimetableRepositoryImpl(this._api);

  final ParentTimetableApiClient _api;

  static const _timeout = Duration(seconds: 10);

  @override
  Future<ApiResult<ParentChildTimetable>> getTimetable(String childId) async {
    try {
      final res = await _api.getTimetable(childId).timeout(_timeout);
      final body = res.data;
      final data = body is Map<String, dynamic> ? body['data'] : null;
      final raw = data is Map<String, dynamic> ? data['entries'] : null;
      if (raw is! List) {
        return const ApiResult.failure(UnknownFailure());
      }
      final entries =
          raw
              .whereType<Map<String, dynamic>>()
              .map(ParentTimetableEntry.fromJson)
              .whereType<ParentTimetableEntry>()
              .toList()
            ..sort((a, b) {
              final byDay = a.weekday.compareTo(b.weekday);
              return byDay != 0 ? byDay : a.startTime.compareTo(b.startTime);
            });
      final live =
          raw
              .whereType<Map<String, dynamic>>()
              .map(ParentTimetableLiveSession.fromJson)
              .whereType<ParentTimetableLiveSession>()
              .toList()
            ..sort((a, b) {
              final byDate = a.date.compareTo(b.date);
              return byDate != 0 ? byDate : a.startTime.compareTo(b.startTime);
            });
      return ApiResult.success(
        ParentChildTimetable(
          childId: childId,
          entries: entries,
          liveSessions: live,
        ),
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 403) {
        final body = e.response?.data;
        final code = body is Map<String, dynamic> ? body['code'] : null;
        // NOT_LINKED = con chưa/không còn liên kết; còn lại = tắt quyền xem
        return ApiResult.success(
          ParentChildTimetable(
            childId: childId,
            access: code == 'ERR_CHILD_NOT_LINKED'
                ? ParentTimetableAccess.notLinked
                : ParentTimetableAccess.permissionDenied,
          ),
        );
      }
      return ApiResult.failure(DioErrorMapper.map(e));
    } on TimeoutException {
      return const ApiResult.failure(NetworkFailure.timeout());
    } catch (_) {
      return const ApiResult.failure(UnknownFailure());
    }
  }
}
