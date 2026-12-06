import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/data/auth_storage.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_requests_api.dart';

/// Một dòng điểm danh nháp/đã lưu (status theo enum BE).
typedef TeacherAttendanceEntry = ({String status, String note});

/// Bản ghi điểm danh đã có trên server (id để PUT sửa).
typedef TeacherSavedAttendance = ({String? id, String status, String note});

/// Lịch tuần/tháng: lớp trong phạm vi + các buổi (kể cả buổi đã huỷ có ngày).
Future<(List<TeacherClassData>, List<TeacherOccurrence>)> teacherScheduleLoad(
  TeacherApi api,
  String? organizationId,
  DateTime from,
  DateTime to, {
  bool anyScope = false,
}) async {
  final raw = teacherPayload(
    await api.get(
      '/me/timetable',
      query: {
        'sessions_from': teacherDate(from),
        'sessions_to': teacherDate(to),
      },
    ),
  );
  // /classes/me đã gồm lớp dạy thay (kể cả dòng chưa mở access_opens_at);
  // lớp nào vẫn thiếu thì dựng tạm từ dòng lịch
  final classes = teacherTimetableClasses(
    await teacherAssignedClasses(api),
    raw,
  );
  final entries = teacherList(raw, keys: const ['entries']).map(teacherMap);
  final scoped = anyScope
      ? classes
      : classes.where((c) => c.inScope(organizationId)).toList();
  final result = teacherOccurrences(
    timetable: raw,
    classes: scoped,
    from: from,
    to: to,
  );
  // teacherOccurrences bỏ buổi huỷ; lịch vẫn hiện chúng ở dạng xám
  final byId = {for (final c in scoped) c.id: c};
  for (final row in entries) {
    final classData = byId[row['class_id']];
    final date = DateTime.tryParse('${row['date']}');
    if (row['status'] != 'cancelled' || classData == null || date == null) {
      continue;
    }
    if (date.isBefore(from) || date.isAfter(to)) continue;
    result.add(TeacherOccurrence(json: row, date: date, classData: classData));
  }
  result.sort((a, b) {
    final date = a.date.compareTo(b.date);
    return date != 0 ? date : a.start.compareTo(b.start);
  });
  return (scoped, result);
}

/// Buổi thật sắp tới của giáo viên (để xin nghỉ).
Future<List<TeacherOccurrence>> teacherUpcomingSessions(
  TeacherApi api, {
  DateTime? now,
}) async {
  final clock = now ?? DateTime.now();
  final from = teacherVnToday(clock);
  final (_, rows) = await teacherScheduleLoad(
    api,
    null,
    from,
    from.add(const Duration(days: 60)),
    anyScope: true,
  );
  return rows
      .where(
        (s) =>
            !s.projected &&
            s.status == 'scheduled' &&
            teacherOccurrenceStart(s).isAfter(clock),
      )
      .toList();
}

DateTime teacherOccurrenceStart(TeacherOccurrence s) =>
    teacherAt(s.date, s.start);

DateTime teacherOccurrenceEnd(TeacherOccurrence s) => teacherAt(s.date, s.end);

/// Ghép ngày + "HH:mm" (giờ VN) thành mốc tuyệt đối, so với DateTime.now().
DateTime teacherAt(DateTime date, String time) {
  final parts = time.split(':');
  return DateTime.utc(
    date.year,
    date.month,
    date.day,
    int.tryParse(parts.first) ?? 0,
    parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0,
  ).subtract(teacherVnOffset);
}

/// Bản ghi điểm danh hiện có của buổi: student_id → (id bản ghi, status, note).
Future<Map<String, TeacherSavedAttendance>> teacherSessionAttendances(
  TeacherApi api,
  String sessionId,
) async {
  final rows = teacherList(
    await api.get('/sessions/$sessionId/attendances'),
  ).map(teacherMap);
  return {
    for (final row in rows)
      if (row['student_id'] != null && row['status'] != null)
        '${row['student_id']}': (
          id: row['id']?.toString(),
          status: '${row['status']}',
          note: '${row['note'] ?? ''}',
        ),
  };
}

/// Lưu điểm danh: tạo mới qua bulk (chỉ em chưa có bản ghi), sửa qua PUT từng dòng.
Future<void> teacherSaveAttendances(
  TeacherApi api,
  String sessionId, {
  required Map<String, TeacherAttendanceEntry> creates,
  required Map<String, ({String id, TeacherAttendanceEntry entry})> updates,
}) async {
  if (creates.isNotEmpty) {
    await api.post(
      '/sessions/$sessionId/attendances/bulk',
      data: {
        'attendances': [
          for (final e in creates.entries)
            {
              'student_id': e.key,
              'status': e.value.status,
              'note': e.value.note,
            },
        ],
      },
    );
  }
  for (final u in updates.values) {
    await api.put(
      '/sessions/$sessionId/attendances/${u.id}',
      data: {'status': u.entry.status, 'note': u.entry.note},
    );
  }
}

/// Tạo buổi thật cho một ngày của lịch lặp (giờ theo lịch); trả id buổi.
/// BE idempotent: ngày đó đã có buổi thì trả lại buổi cũ.
Future<String?> teacherCreateSessionFromSchedule(
  TeacherApi api, {
  required String classId,
  required String scheduleId,
  required DateTime date,
}) async {
  final response = await api.post(
    '/classes/$classId/sessions/from-schedule',
    data: {'schedule_id': scheduleId, 'date': teacherDate(date)},
  );
  return teacherPayload(response)['id']?.toString();
}

/// HS có đơn xin vắng đã duyệt cho buổi này → mặc định "Có phép".
Future<Set<String>> teacherExcusedStudentIds(
  TeacherApi api, {
  required String classId,
  required String sessionId,
}) async {
  final rows = await teacherAbsenceRequests(
    api,
    status: 'approved',
    classId: classId,
  );
  return {
    for (final r in rows)
      if (r.sessionId == sessionId && r.json['student_id'] != null)
        '${r.json['student_id']}',
  };
}

/// Đơn xin vắng (mọi trạng thái) của một buổi.
Future<List<TeacherAbsenceRequest>> teacherSessionAbsences(
  TeacherApi api, {
  required String classId,
  required String sessionId,
}) async => (await teacherAbsenceRequests(
  api,
  classId: classId,
)).where((r) => r.sessionId == sessionId).toList();

/// GV của lớp (ứng viên dạy thay): (teacher_id, tên); bỏ [excludeId].
Future<List<(String, String)>> teacherClassTeachers(
  TeacherApi api,
  String classId, {
  String? excludeId,
}) async {
  final rows = await teacherAllPages(
    api,
    '/classes/$classId/teachers',
    'teachers',
  );
  return [
    for (final r in rows)
      if (r['teacher_id'] != null &&
          (excludeId == null || '${r['teacher_id']}' != excludeId))
        (
          '${r['teacher_id']}',
          '${teacherMap(r['teacher'])['full_name'] ?? teacherMap(r['teacher'])['user_name'] ?? r['teacher_id']}',
        ),
  ];
}

/// Id user đang đăng nhập (rỗng nếu chưa rõ / chưa đăng ký DI).
Future<String> teacherCurrentUserId() async {
  try {
    if (!diContainer.isRegistered<AuthStorage>()) return '';
    final user = await diContainer<AuthStorage>().getUser().timeout(
      const Duration(seconds: 2),
    );
    return user?.id ?? '';
  } catch (_) {
    return '';
  }
}

/// Quyền ghi điểm danh: ưu tiên viewer.can_mark_attendance của BE,
/// rồi teacher_role của dòng lịch, cuối cùng fallback can_manage của lớp.
bool teacherCanMarkAttendance(
  Map<String, dynamic> session,
  TeacherClassData detail,
) {
  final viewer = session['viewer'];
  if (viewer is Map && viewer['can_mark_attendance'] is bool) {
    return viewer['can_mark_attendance'] as bool;
  }
  return switch (session['teacher_role']) {
    'primary' || 'substitute' => !detail.archived,
    'assistant' => false,
    _ => detail.canManage,
  };
}

/// Không có quyền ghi điểm danh buổi này (UI map sang text l10n).
class TeacherAttendanceForbidden implements Exception {
  const TeacherAttendanceForbidden();
}

/// Lỗi do mất mạng (không có phản hồi từ server).
bool teacherIsNetworkError(Object error) {
  if (error is SocketException) return true;
  if (error is! DioException) return false;
  if (error.response != null) return false;
  return const {
        DioExceptionType.connectionError,
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
      }.contains(error.type) ||
      error.error is SocketException;
}

String _errorText(Object error) {
  if (error is! DioException) return '';
  final body = error.response?.data;
  return body is Map ? '${body['message'] ?? ''} ${body['error'] ?? ''}' : '';
}

/// BE báo đã có bản ghi điểm danh (người khác vừa lưu).
bool teacherIsAttendanceConflict(Object error) {
  if (error is! DioException) return false;
  final code = teacherErrorCode(error);
  if (code == 'ATTENDANCE_ALREADY_RECORDED') return true;
  // CLASS_ARCHIVED cũng là 409 nhưng không phải conflict ghi đè
  if (code == 'CLASS_ARCHIVED') return false;
  return error.response?.statusCode == 409 ||
      _errorText(error).contains('already recorded');
}

/// BE từ chối vì buổi chưa tới giờ (ErrSessionNotStarted, 422).
bool teacherIsSessionNotStarted(Object error) =>
    error is DioException &&
    (error.response?.statusCode == 422 ||
        _errorText(error).contains('chưa tới giờ'));

/// Bản [Failure] của [teacherIsNetworkError] (repository đã chuẩn hoá lỗi mạng
/// thành [NetworkFailure]; lỗi chứng chỉ không tính là mất mạng).
bool teacherIsNetworkFailure(Failure failure) =>
    failure is NetworkFailure &&
    failure.kind != NetworkFailureKind.badCertificate;

String _failureText(ServerFailure failure) =>
    '${failure.message ?? ''} ${failure.detail ?? ''}';

/// Bản [Failure] của [teacherIsAttendanceConflict].
bool teacherIsAttendanceConflictFailure(Failure failure) {
  if (failure is! ServerFailure) return false;
  if (failure.code == 'ATTENDANCE_ALREADY_RECORDED') return true;
  if (failure.code == 'CLASS_ARCHIVED') return false;
  return failure.statusCode == 409 ||
      _failureText(failure).contains('already recorded');
}

/// Bản [Failure] của [teacherIsSessionNotStarted].
bool teacherIsSessionNotStartedFailure(Failure failure) =>
    failure is ServerFailure &&
    (failure.statusCode == 422 ||
        _failureText(failure).contains('chưa tới giờ'));

/// Kết quả sinh buổi từ lịch cố định: số buổi tạo + các ngày bị bỏ qua.
class TeacherGenerateReport {
  const TeacherGenerateReport({required this.created, required this.skipped});

  /// Đọc body BE (thành công hoặc 409 kèm `skipped`).
  factory TeacherGenerateReport.fromBody(Object? response) {
    final body = response is Map ? response : const <String, dynamic>{};
    return TeacherGenerateReport(
      created: body['data'] is List ? (body['data'] as List).length : 0,
      skipped: teacherList(body['skipped']),
    );
  }

  final int created;
  final List<Map<String, dynamic>> skipped;
}

/// Nháp điểm danh lưu tạm trên máy khi mất mạng (secure storage vì có ghi chú HS).
class TeacherAttendanceDraftStore {
  const TeacherAttendanceDraftStore();
  static const _secure = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(
      accountName: 'teacher_attendance',
      accessibility: KeychainAccessibility.unlocked_this_device,
    ),
  );
  // Bỏ nháp quá cũ để không gửi nhầm dữ liệu cũ
  static const maxAge = Duration(days: 3);

  // Keychain/plugin treo thì bỏ qua, không chặn màn điểm danh
  static const _timeout = Duration(seconds: 2);

  // Gắn nháp theo user → máy dùng chung không thấy nháp người khác
  Future<String> _owner() => teacherCurrentUserId();

  String _key(String owner, String sessionId) =>
      'teacher_attendance_draft_v2_${owner}_$sessionId';

  Future<Map<String, TeacherAttendanceEntry>?> read(String sessionId) async {
    try {
      final owner = await _owner();
      if (owner.isEmpty) return null;
      final raw = await _secure
          .read(key: _key(owner, sessionId))
          .timeout(_timeout);
      if (raw == null) return null;
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final saved = DateTime.tryParse('${json['saved_at']}');
      if (json['owner'] != owner ||
          saved == null ||
          DateTime.now().difference(saved) > maxAge) {
        await clear(sessionId);
        return null;
      }
      return {
        for (final e in (json['rows'] as Map).entries)
          '${e.key}': (
            status: '${(e.value as Map)['status']}',
            note: '${(e.value as Map)['note'] ?? ''}',
          ),
      };
    } catch (_) {
      return null;
    }
  }

  Future<bool> write(
    String sessionId,
    Map<String, TeacherAttendanceEntry> rows,
  ) async {
    try {
      // Không rõ user → không lưu nháp
      final owner = await _owner();
      if (owner.isEmpty) return false;
      await _secure
          .write(
            key: _key(owner, sessionId),
            value: jsonEncode({
              'owner': owner,
              'saved_at': DateTime.now().toIso8601String(),
              'rows': {
                for (final e in rows.entries)
                  e.key: {'status': e.value.status, 'note': e.value.note},
              },
            }),
          )
          .timeout(_timeout);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> clear(String sessionId) async {
    try {
      final owner = await _owner();
      if (owner.isEmpty) return;
      await _secure.delete(key: _key(owner, sessionId)).timeout(_timeout);
    } catch (_) {}
  }
}
