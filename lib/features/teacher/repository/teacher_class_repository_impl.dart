import 'package:dio/dio.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/data/class_api.dart';
import 'package:study/features/teacher/data/models/teacher_class_input.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_error_mapper.dart';
import 'package:study/features/teacher/data/teacher_requests_api.dart';
import 'package:study/features/teacher/data/teacher_start_now_api.dart';
import 'package:study/features/teacher/data/tool_pagination.dart';
import 'package:study/features/teacher/repository/teacher_class_repository.dart';

class TeacherClassRepositoryImpl implements TeacherClassRepository {
  TeacherClassRepositoryImpl(this._api);

  final TeacherApi _api;

  @override
  Future<ApiResult<TeacherClassData>> classDetail(String classId) =>
      teacherGuard(
        () async => TeacherClassData(
          teacherPayload(await _api.get('/classes/$classId')),
        ),
      );

  @override
  Future<ApiResult<List<TeacherClassData>>> assignedClasses() =>
      teacherGuard(() => teacherAssignedClasses(_api));

  @override
  Future<ApiResult<List<TeacherOccurrence>>> timetable({
    required String? organizationId,
    required DateTime from,
    required DateTime to,
  }) =>
      teacherGuard(() => teacherLoadTimetable(_api, organizationId, from, to));

  @override
  Future<ApiResult<bool>> scheduleWriteAccess(
    TeacherClassData detail, {
    String? activeOrganizationId,
  }) => teacherGuard(
    () => teacherScheduleWriteAccess(
      _api,
      detail,
      activeOrganizationId: activeOrganizationId,
    ),
  );

  @override
  Future<ApiResult<List<TeacherClassData>>> accessibleClasses() => teacherGuard(
    () async => (await teacherAllPages(
      _api,
      '/classes',
      'classes',
    )).map(TeacherClassData.new).toList(),
  );

  @override
  Future<ApiResult<bool>> assignmentWriteAccess(TeacherClassData detail) =>
      teacherGuard(
        () async =>
            detail.canManage &&
            await teacherAssignmentWriteAccess(_api, detail.json),
      );

  @override
  Future<ApiResult<void>> createClass(TeacherClassInput input) => teacherGuard(
    () => _api.post('/classes', data: input.toMap(creating: true)),
  );

  @override
  Future<ApiResult<void>> updateClass(
    String classId,
    TeacherClassInput input,
  ) => teacherGuard(
    () => _api.put('/classes/$classId', data: input.toMap(creating: false)),
  );

  @override
  Future<ApiResult<TeacherClassOverviewData>> classOverview(
    String classId,
  ) async {
    // Mỗi nguồn lỗi riêng thì null, không chặn cả tab
    Future<T?> safe<T>(Future<T> Function() load) async {
      try {
        return await load();
      } catch (_) {
        return null;
      }
    }

    final (sessions, teachers, assignments, columns, pending) = await (
      safe(() => teacherAllPages(_api, '/classes/$classId/sessions', 'data')),
      safe(
        () => teacherAllPages(_api, '/classes/$classId/teachers', 'teachers'),
      ),
      safe(() => toolPages(_api, '/classes/$classId/assignments')),
      // Đếm cả cột ảo (điểm chưa gắn cột) cho khớp màn Sổ điểm
      safe(() async => (await teacherLoadGradebook(_api, classId)).columns),
      safe(
        () => teacherAbsenceRequests(_api, status: 'pending', classId: classId),
      ),
    ).wait;
    return Result.success(
      TeacherClassOverviewData(
        sessions: sessions,
        teachers: teachers,
        assignments: assignments?.length,
        columns: columns?.length,
        pending: pending?.length ?? 0,
      ),
    );
  }

  @override
  Future<ApiResult<TeacherClassSessionsData>> classSessions(String classId) =>
      teacherGuard(() async {
        final (sessions, schedules) = await (
          teacherAllPages(_api, '/classes/$classId/sessions', 'data'),
          _api
              .get('/classes/$classId/schedules')
              .then((r) => teacherList(r, keys: const ['schedules'])),
        ).wait;
        return TeacherClassSessionsData(sessions, schedules);
      });

  @override
  Future<ApiResult<List<Map<String, dynamic>>>> classStudents(String classId) =>
      teacherGuard(
        () => teacherAllPages(_api, '/classes/$classId/students', 'students'),
      );

  @override
  Future<ApiResult<TeacherClassAttendance>> classAttendance(String classId) =>
      teacherGuard(() => teacherLoadClassAttendance(_api, classId));

  @override
  Future<ApiResult<List<Map<String, dynamic>>>> searchMembers(
    String classId, {
    required bool teachers,
    required String keyword,
  }) => teacherGuard(
    () => toolPages(
      _api,
      '/classes/$classId/${teachers ? 'assignable-teachers' : 'enrollable-students'}',
      keys: [_memberKind(teachers)],
      query: {'keyword': keyword},
    ),
  );

  @override
  Future<ApiResult<void>> addMember(
    String classId, {
    required bool teachers,
    required Object? personId,
    String? role,
  }) => teacherGuard(
    () => _api.post(
      '/classes/$classId/${_memberKind(teachers)}',
      data: {
        teachers ? 'teacher_id' : 'student_id': personId,
        if (teachers) 'role': role,
      },
    ),
  );

  @override
  Future<ApiResult<void>> removeMember(
    String classId, {
    required bool teachers,
    required String memberId,
  }) => teacherGuard(
    () => _api.delete('/classes/$classId/${_memberKind(teachers)}/$memberId'),
  );

  @override
  Future<ApiResult<void>> makePrimary(String classId, String memberId) =>
      teacherGuard(
        () => _api.put(
          '/classes/$classId/teachers/$memberId',
          data: {'role': 'primary'},
        ),
      );

  @override
  Future<TeacherStartNowAttempt> startNow(
    String classId, {
    required int durationMinutes,
    String topic = '',
    String? sessionId,
  }) async {
    String? retry;
    final result = await teacherGuard(() async {
      try {
        return await teacherStartClassNow(
          _api,
          classId,
          durationMinutes: durationMinutes,
          topic: topic,
          sessionId: sessionId,
        );
      } on DioException catch (error) {
        // Phòng chưa mở: BE giữ buổi, thử lại phải gửi session_id này
        if (teacherErrorCode(error) == 'ERR_ROOM_NOT_OPEN') {
          final body = error.response?.data;
          final id = body is Map ? body['session_id'] : null;
          if (id is String && id.isNotEmpty) retry = id;
        }
        rethrow;
      }
    });
    return TeacherStartNowAttempt(result, retrySessionId: retry);
  }

  static String _memberKind(bool teachers) =>
      teachers ? 'teachers' : 'students';
}
