import 'package:dio/dio.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/schedule/teacher_schedule_data.dart';
import 'package:study/features/teacher/data/models/teacher_schedule_inputs.dart';
import 'package:study/features/teacher/data/schedule_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_error_mapper.dart';
import 'package:study/features/teacher/data/teacher_requests_api.dart';
import 'package:study/features/teacher/repository/teacher_schedule_repository.dart';

class TeacherScheduleRepositoryImpl implements TeacherScheduleRepository {
  TeacherScheduleRepositoryImpl(this._api);

  final TeacherApi _api;

  String _classPath(String classId) => '/classes/$classId';

  @override
  Future<ApiResult<TeacherScheduleData>> schedule({
    required String? organizationId,
    required DateTime from,
    required DateTime to,
  }) => teacherGuard(() async {
    final (classes, sessions) = await teacherScheduleLoad(
      _api,
      organizationId,
      from,
      to,
    );
    return TeacherScheduleData(classes: classes, sessions: sessions);
  });

  @override
  Future<ApiResult<List<TeacherOccurrence>>> upcomingSessions() =>
      teacherGuard(() => teacherUpcomingSessions(_api));

  @override
  Future<ApiResult<Map<String, dynamic>>> session(
    String classId,
    String sessionId,
  ) => teacherGuard(
    () async => teacherPayload(
      await _api.get('${_classPath(classId)}/sessions/$sessionId'),
    ),
  );

  @override
  Future<ApiResult<void>> cancelSession(
    String classId,
    String sessionId, {
    required String reason,
  }) => teacherGuard(
    () => _api.put(
      '${_classPath(classId)}/sessions/$sessionId',
      data: {'status': 'cancelled', 'cancel_reason': reason},
    ),
  );

  @override
  Future<ApiResult<String?>> createSessionFromSchedule({
    required String classId,
    required String scheduleId,
    required DateTime date,
  }) => teacherGuard(
    () => teacherCreateSessionFromSchedule(
      _api,
      classId: classId,
      scheduleId: scheduleId,
      date: date,
    ),
  );

  @override
  Future<ApiResult<String?>> saveSchedule(
    String classId,
    TeacherScheduleInput input, {
    String? id,
  }) => teacherGuard(() async {
    final base = _classPath(classId);
    final path = input.recurring ? '$base/schedules' : '$base/sessions';
    final data = input.toMap(creating: id == null);
    if (id != null) {
      await _api.put('$path/$id', data: data);
      return null;
    }
    final response = await _api.post(path, data: data);
    return input.recurring ? null : teacherPayload(response)['id']?.toString();
  });

  @override
  Future<ApiResult<TeacherGenerateResult>> generateSessions(
    String classId, {
    required DateTime from,
    required DateTime until,
  }) async {
    try {
      final response = await _api.post(
        '${_classPath(classId)}/sessions/generate',
        data: {'start_date': teacherDate(from), 'end_date': teacherDate(until)},
      );
      return Result.success(
        TeacherGenerateResult(TeacherGenerateReport.fromBody(response)),
      );
    } on DioException catch (error) {
      // 409 kèm danh sách ngày bỏ qua: vẫn trả báo cáo để UI hiện
      final report = TeacherGenerateReport.fromBody(error.response?.data);
      if (error.response?.statusCode == 409 && report.skipped.isNotEmpty) {
        return Result.success(
          TeacherGenerateResult(report, failure: teacherFailureOf(error)),
        );
      }
      return Result.failure(teacherFailureOf(error));
    } catch (error) {
      return teacherGuard(() => Future<TeacherGenerateResult>.error(error));
    }
  }

  @override
  Future<ApiResult<void>> deleteSchedule(String classId, String scheduleId) =>
      teacherGuard(
        () => _api.delete('${_classPath(classId)}/schedules/$scheduleId'),
      );

  @override
  Future<ApiResult<List<TeacherAbsenceRequest>>> sessionAbsences({
    required String classId,
    required String sessionId,
  }) => teacherGuard(
    () => teacherSessionAbsences(_api, classId: classId, sessionId: sessionId),
  );

  @override
  Future<ApiResult<Map<String, TeacherSavedAttendance>>> sessionAttendances(
    String sessionId,
  ) => _attendanceGuard(() => teacherSessionAttendances(_api, sessionId));

  @override
  Future<ApiResult<TeacherAttendanceSheet>> attendanceSheet({
    required String classId,
    required String sessionId,
  }) => teacherGuard(() async {
    final detail = TeacherClassData(
      teacherPayload(await _api.get(_classPath(classId))),
    );
    // Chi tiết buổi lỗi → null, không chặn (quyền rơi về can_manage)
    final session = (await this.session(classId, sessionId)).valueOrNull;
    // Quyền theo buổi (GV chính, dạy thay, quản lý), không theo can_manage
    if (!teacherCanMarkAttendance(session ?? const {}, detail)) {
      return TeacherAttendanceSheet(session: session, canMark: false);
    }
    final students = await teacherAllPages(
      _api,
      '${_classPath(classId)}/students',
      'students',
    );
    final saved = await teacherSessionAttendances(_api, sessionId);
    Set<String> excused;
    try {
      excused = await teacherExcusedStudentIds(
        _api,
        classId: classId,
        sessionId: sessionId,
      );
    } catch (_) {
      excused = {};
    }
    return TeacherAttendanceSheet(
      session: session,
      canMark: true,
      students: students,
      saved: saved,
      excused: excused,
    );
  });

  @override
  Future<ApiResult<void>> saveAttendances(
    String sessionId, {
    required Map<String, TeacherAttendanceEntry> creates,
    required Map<String, ({String id, TeacherAttendanceEntry entry})> updates,
  }) => _attendanceGuard(
    () => teacherSaveAttendances(
      _api,
      sessionId,
      creates: creates,
      updates: updates,
    ),
  );

  @override
  Future<ApiResult<List<(String, String)>>> classTeachers(
    String classId, {
    String? excludeId,
  }) => teacherGuard(
    () => teacherClassTeachers(_api, classId, excludeId: excludeId),
  );

  @override
  Future<ApiResult<String?>> createLive(TeacherLiveSessionInput input) =>
      teacherGuard(() async {
        final response = await _api.post(
          '/livestream',
          data: input.toCreateMap(),
        );
        return teacherPayload(response)['id']?.toString();
      });

  @override
  Future<ApiResult<void>> updateLive(
    String id,
    TeacherLiveSessionInput input,
  ) => teacherGuard(
    () => _api.put('/livestream/$id', data: input.toUpdateMap()),
  );
}

/// Như `teacherGuard` nhưng chuẩn hoá lỗi để màn điểm danh phân loại đúng như
/// trên exception gốc: mất mạng → [NetworkFailure]; conflict / chưa tới giờ
/// luôn nhận ra được qua bản [Failure] của các hàm phân loại.
Future<ApiResult<T>> _attendanceGuard<T>(Future<T> Function() run) async {
  try {
    return Result.success(await run());
  } catch (error) {
    final result = await teacherGuard<T>(() => Future<T>.error(error));
    final failure = result.errorOrNull!;
    if (teacherIsNetworkError(error)) {
      return Result.failure(
        teacherIsNetworkFailure(failure) ? failure : const NetworkFailure(),
      );
    }
    final server = failure is ServerFailure ? failure : null;
    if (teacherIsAttendanceConflict(error) &&
        !teacherIsAttendanceConflictFailure(failure)) {
      return Result.failure(
        ServerFailure(
          code: 'ATTENDANCE_ALREADY_RECORDED',
          statusCode: server?.statusCode,
          message: server?.message,
          detail: server?.detail,
        ),
      );
    }
    if (teacherIsSessionNotStarted(error) &&
        !teacherIsSessionNotStartedFailure(failure)) {
      return Result.failure(
        ServerFailure(
          code: server?.code,
          statusCode: 422,
          message: server?.message,
          detail: server?.detail,
        ),
      );
    }
    return Result.failure(failure);
  }
}
