import 'package:dio/dio.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_error_mapper.dart';
import 'package:study/features/teacher/repository/teacher_ai_action_repository.dart';

class TeacherAiActionRepositoryImpl implements TeacherAiActionRepository {
  TeacherAiActionRepositoryImpl(this._api);

  final TeacherApi _api;

  /// Thẻ nhắn tin / sự kiện riêng dùng chung sheet với phụ huynh → lỗi theo
  /// [DioErrorMapper] như phía phụ huynh (vd 401 → [UnauthorizedFailure]).
  Future<ApiResult<void>> _sharedGuard(Future<void> Function() call) async {
    try {
      await call();
      return const Result.success(null);
    } on DioException catch (e) {
      return Result.failure(DioErrorMapper.map(e));
    } catch (_) {
      return const Result.failure(UnknownFailure('AI action failed'));
    }
  }

  @override
  Future<ApiResult<void>> sendMessage(String recipientUserId, String text) =>
      _sharedGuard(() async {
        final conversation = teacherMap(
          await _api.post(
            '/conversations/direct',
            data: {'user_id': recipientUserId},
          ),
        );
        await _api.post(
          '/conversations/${conversation['id']}/messages',
          data: {'type': 'TEXT', 'content': text},
        );
      });

  @override
  Future<ApiResult<void>> extendDeadline(
    String assignmentId,
    DateTime endTime,
  ) => teacherGuard(
    () => _api.post(
      '/assignments/$assignmentId/extend',
      data: {'end_time': endTime.toUtc().toIso8601String()},
    ),
  );

  @override
  Future<ApiResult<void>> createSession(
    String classId,
    Map<String, dynamic> body,
  ) => teacherGuard(() => _api.post('/classes/$classId/sessions', data: body));

  @override
  Future<ApiResult<void>> rescheduleSession(
    String classId,
    String sessionId,
    Map<String, dynamic> body,
  ) => teacherGuard(
    () => _api.put('/classes/$classId/sessions/$sessionId', data: body),
  );

  @override
  Future<ApiResult<void>> cancelSession(
    String classId,
    String sessionId,
    String reason,
  ) => teacherGuard(
    () => _api.delete(
      '/classes/$classId/sessions/$sessionId',
      data: reason.trim().isEmpty ? null : {'cancel_reason': reason.trim()},
    ),
  );

  @override
  Future<ApiResult<void>> createPersonalEvent(Map<String, dynamic> body) =>
      _sharedGuard(() => _api.post('/me/events', data: body));
}
