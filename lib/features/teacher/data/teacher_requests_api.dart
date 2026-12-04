import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';

/// Đơn xin vắng của học sinh (phụ huynh gửi) — GET /absence-requests.
class TeacherAbsenceRequest {
  TeacherAbsenceRequest(this.json);
  final Map<String, dynamic> json;
  String get id => '${json['id'] ?? ''}';
  String get studentName => '${json['student_name'] ?? ''}';
  String get parentName => '${json['parent_name'] ?? ''}';
  String get classId => '${json['class_id'] ?? ''}';
  String get className => '${json['class_name'] ?? ''}';
  String get sessionId => '${json['session_id'] ?? ''}';
  int get sessionNumber => (json['session_number'] as num?)?.toInt() ?? 0;
  DateTime? get sessionDate => DateTime.tryParse('${json['session_date']}');
  String get startTime => teacherTime(json['start_time']);
  String get endTime => teacherTime(json['end_time']);
  String get reason => '${json['reason'] ?? ''}';
  String get status => '${json['status'] ?? 'pending'}';
  String? get reviewNote => json['review_note']?.toString();
  DateTime? get reviewedAt =>
      DateTime.tryParse('${json['reviewed_at']}')?.toLocal();
  DateTime? get createdAt =>
      DateTime.tryParse('${json['created_at']}')?.toLocal();
  bool get pending => status == 'pending';
}

/// Đơn xin nghỉ của chính giáo viên — /me/leave-requests: tạo, xem, rút đơn
/// pending; approved/rejected do chủ lớp/tổ chức duyệt (kèm review_note, reviewed_at).
class TeacherLeaveRequest {
  TeacherLeaveRequest(this.json);
  final Map<String, dynamic> json;
  String get id => '${json['id'] ?? ''}';
  String get className => '${json['class_name'] ?? ''}';
  int get sessionNumber => (json['session_number'] as num?)?.toInt() ?? 0;
  DateTime? get sessionDate => DateTime.tryParse('${json['session_date']}');
  String get startTime => teacherTime(json['start_time']);
  String get endTime => teacherTime(json['end_time']);
  String get reason => '${json['reason'] ?? ''}';
  String get status => '${json['status'] ?? 'pending'}';
  String? get substituteName => json['substitute_teacher_name']?.toString();
  String? get reviewNote => json['review_note']?.toString();
  DateTime? get reviewedAt =>
      DateTime.tryParse('${json['reviewed_at']}')?.toLocal();
  bool get pending => status == 'pending';
}

/// Học sinh của giáo viên — GET /teachers/me/students; BE trả 1 dòng/(học sinh, lớp|khoá) nên gộp theo id.
class TeacherStudent {
  TeacherStudent(this.rows);
  final List<Map<String, dynamic>> rows;
  Map<String, dynamic> get json => rows.first;
  String get id => '${json['id'] ?? ''}';
  String get name => '${json['name'] ?? ''}';
  String get code => '${json['student_id'] ?? ''}';
  String? get parentName => json['parent_name']?.toString();
  String? get avatar => json['avatar']?.toString();

  /// active/graduated → Đang học nếu còn ít nhất 1 dòng active.
  bool get active => rows.any((r) => r['status'] != 'graduated');
  List<String> get groupNames => {
    for (final r in rows) ?(r['class_name'] ?? r['course_name'])?.toString(),
  }.where((e) => e.isNotEmpty).toList();
}

/// BE giới hạn page_size ≤ 50 (lớn hơn bị ép về 20) → tải đủ mọi trang.
const teacherRequestsPageSize = 50;

Future<List<Map<String, dynamic>>> _allItems(
  TeacherApi api,
  String path, [
  Map<String, dynamic> query = const {},
]) async {
  final result = <Map<String, dynamic>>[];
  for (var page = 1; ; page++) {
    final payload = teacherPayload(
      await api.get(
        path,
        query: {...query, 'page': page, 'page_size': teacherRequestsPageSize},
      ),
    );
    final rows = teacherList(payload, keys: const ['items']);
    result.addAll(rows.map(teacherMap));
    final total = payload['total'];
    if (rows.isEmpty ||
        (total is num && result.length >= total) ||
        (total is! num && rows.length < teacherRequestsPageSize)) {
      return result;
    }
  }
}

Future<List<TeacherAbsenceRequest>> teacherAbsenceRequests(
  TeacherApi api, {
  String? status,
  String? classId,
}) async => (await _allItems(api, '/absence-requests', {
  'status': ?status,
  'class_id': ?classId,
})).map(TeacherAbsenceRequest.new).toList();

Future<void> teacherReviewAbsence(
  TeacherApi api,
  String id, {
  required bool approve,
  String note = '',
}) => api.post(
  '/absence-requests/$id/${approve ? 'approve' : 'reject'}',
  data: {'note': note},
);

Future<List<TeacherLeaveRequest>> teacherLeaveRequests(TeacherApi api) async =>
    (await _allItems(
      api,
      '/me/leave-requests',
    )).map(TeacherLeaveRequest.new).toList();

Future<void> teacherCreateLeaveRequest(
  TeacherApi api, {
  required String sessionId,
  required String reason,
  String? substituteTeacherId,
}) => api.post(
  '/me/leave-requests',
  data: {
    'session_id': sessionId,
    'reason': reason,
    'substitute_teacher_id': ?substituteTeacherId,
  },
);

Future<void> teacherCancelLeaveRequest(TeacherApi api, String id) =>
    api.post('/me/leave-requests/$id/cancel');

Future<List<TeacherStudent>> teacherMyStudents(TeacherApi api) async =>
    _groupStudents(
      await teacherAllPages(api, '/teachers/me/students', 'students'),
    );

List<TeacherStudent> _groupStudents(List<Map<String, dynamic>> rows) {
  final byId = <String, List<Map<String, dynamic>>>{};
  for (final r in rows) {
    byId.putIfAbsent('${r['id']}', () => []).add(r);
  }
  return byId.values.map(TeacherStudent.new).toList();
}
