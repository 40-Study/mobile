import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart'
    show TeacherAttendanceMark, TeacherAttendanceMarkX;

// ---------- Sổ điểm ----------

/// Điểm của học sinh ở một cột: BE khớp theo title + grade_type.
Map<String, dynamic>? teacherGradeFor(
  Map<String, dynamic> student,
  Map<String, dynamic> column,
) {
  for (final g in teacherList(student['grades'])) {
    if (g['title'] == column['name'] &&
        g['grade_type'] == column['grade_type']) {
      return g;
    }
  }
  return null;
}

/// Số học sinh đã có điểm ở cột.
int teacherColumnFilled(
  List<Map<String, dynamic>> students,
  Map<String, dynamic> column,
) => students.where((s) => teacherGradeFor(s, column) != null).length;

/// TB có trọng số thang 10 (như BE calculate); null = chưa có điểm.
double? teacherStudentAverage(
  Map<String, dynamic> student,
  List<Map<String, dynamic>> columns,
) {
  var total = 0.0, weights = 0.0;
  for (final column in columns) {
    final g = teacherGradeFor(student, column);
    if (g == null) continue;
    final score = num.tryParse('${g['score']}');
    final max = num.tryParse('${g['max_score'] ?? column['max_score']}');
    // Như BE: dùng weight của chính điểm, thiếu thì lấy của cột
    final weight = num.tryParse('${g['weight'] ?? column['weight']}') ?? 1;
    if (score == null || max == null || max <= 0 || weight <= 0) continue;
    total += score / max * 10 * weight;
    weights += weight;
  }
  return weights == 0 ? null : total / weights;
}

/// TB lớp = trung bình TB của học sinh đã có điểm.
double? teacherClassAverage(
  List<Map<String, dynamic>> students,
  List<Map<String, dynamic>> columns,
) {
  final values = [for (final s in students) ?teacherStudentAverage(s, columns)];
  if (values.isEmpty) return null;
  return values.reduce((a, b) => a + b) / values.length;
}

/// Số cột chưa nhập đủ cho cả lớp.
int teacherIncompleteColumns(
  List<Map<String, dynamic>> students,
  List<Map<String, dynamic>> columns,
) => students.isEmpty
    ? 0
    : columns
          .where((c) => teacherColumnFilled(students, c) < students.length)
          .length;

// ---------- Chuyên cần cả kỳ ----------

/// Một buổi đã học + điểm danh từng học sinh.
class TeacherAttendanceSession {
  TeacherAttendanceSession(this.json, this.marks, this.rosterSize);
  final Map<String, dynamic> json;

  /// studentId → trạng thái; học sinh chưa điểm danh không có key.
  final Map<String, TeacherAttendanceMark> marks;
  final int rosterSize;
  String get id => '${json['id'] ?? ''}';
  int get number => (json['session_number'] as num?)?.toInt() ?? 0;
  DateTime? get date => DateTime.tryParse('${json['date']}');
  String get topic => '${json['topic'] ?? ''}';
  int count(TeacherAttendanceMark mark) =>
      marks.values.where((m) => m == mark).length;
  int get missing => (rosterSize - marks.length).clamp(0, rosterSize);
}

/// Tổng hợp chuyên cần của một học sinh.
class TeacherStudentAttendance {
  TeacherStudentAttendance({
    required this.id,
    required this.name,
    required this.marks,
  });
  final String id;
  final String name;

  /// sessionId → trạng thái (chỉ buổi đã điểm danh).
  final Map<String, TeacherAttendanceMark> marks;
  int count(TeacherAttendanceMark mark) =>
      marks.values.where((m) => m == mark).length;
  int get marked => marks.length;

  /// % có mặt: muộn/có phép vẫn tính có mặt, chỉ "Vắng" bị trừ.
  int? get rate => marked == 0
      ? null
      : ((marked - count(TeacherAttendanceMark.absent)) * 100 / marked).round();
}

class TeacherClassAttendance {
  TeacherClassAttendance(this.sessions, this.students);

  /// Mới nhất trước.
  final List<TeacherAttendanceSession> sessions;
  final List<TeacherStudentAttendance> students;
  int? get rate {
    var marked = 0, absent = 0;
    for (final s in students) {
      marked += s.marked;
      absent += s.count(TeacherAttendanceMark.absent);
    }
    return marked == 0 ? null : ((marked - absent) * 100 / marked).round();
  }

  /// Học sinh dưới 90% cần chú ý.
  List<TeacherStudentAttendance> get attention =>
      students.where((s) => (s.rate ?? 100) < 90).toList();
}

/// Ghép buổi + danh sách lớp + điểm danh từng buổi (thuần, để test).
TeacherClassAttendance teacherBuildClassAttendance({
  required List<Map<String, dynamic>> sessions,
  required List<Map<String, dynamic>> students,
  required Map<String, List<Map<String, dynamic>>> attendances,
}) {
  final ordered = [...sessions]
    ..sort((a, b) => '${b['date']}'.compareTo('${a['date']}'));
  final result = <TeacherAttendanceSession>[];
  final byStudent = <String, Map<String, TeacherAttendanceMark>>{
    for (final s in students) '${s['student_id'] ?? s['id']}': {},
  };
  for (final session in ordered) {
    final id = '${session['id']}';
    final marks = <String, TeacherAttendanceMark>{};
    for (final row in attendances[id] ?? const <Map<String, dynamic>>[]) {
      final mark = TeacherAttendanceMarkX.fromApi('${row['status']}');
      final sid = '${row['student_id']}';
      if (mark == TeacherAttendanceMark.unmarked) continue;
      marks[sid] = mark;
      byStudent[sid]?[id] = mark;
    }
    result.add(TeacherAttendanceSession(session, marks, students.length));
  }
  final list = [
    for (final s in students)
      TeacherStudentAttendance(
        id: '${s['student_id'] ?? s['id']}',
        name: '${s['full_name'] ?? s['user_name'] ?? s['name'] ?? ''}',
        marks: byStudent['${s['student_id'] ?? s['id']}'] ?? const {},
      ),
  ]..sort((a, b) => (a.rate ?? 101).compareTo(b.rate ?? 101));
  return TeacherClassAttendance(result, list);
}

/// Buổi đã diễn ra (không huỷ, ngày ≤ hôm nay) — chỉ những buổi này có điểm danh.
bool teacherSessionHeld(Map<String, dynamic> session, DateTime today) {
  if (session['status'] == 'cancelled') return false;
  final date = DateTime.tryParse('${session['date']}');
  if (date == null) return false;
  return !DateTime(
    date.year,
    date.month,
    date.day,
  ).isAfter(DateTime(today.year, today.month, today.day));
}

/// BE chưa có API gộp: tải điểm danh từng buổi (N buổi = N lượt, chạy theo lô 4).
Future<TeacherClassAttendance> teacherLoadClassAttendance(
  TeacherApi api,
  String classId,
) async {
  final (sessions, students) = await (
    teacherAllPages(api, '/classes/$classId/sessions', 'data'),
    teacherAllPages(api, '/classes/$classId/students', 'students'),
  ).wait;
  final now = DateTime.now();
  final held = sessions.where((s) => teacherSessionHeld(s, now)).toList();
  final attendances = <String, List<Map<String, dynamic>>>{};
  for (var i = 0; i < held.length; i += 4) {
    final batch = held.skip(i).take(4).toList();
    final rows = await Future.wait([
      for (final s in batch)
        api
            .get('/sessions/${s['id']}/attendances')
            .then((r) => teacherList(r, keys: const ['attendances'])),
    ]);
    for (var k = 0; k < batch.length; k++) {
      attendances['${batch[k]['id']}'] = rows[k];
    }
  }
  return teacherBuildClassAttendance(
    sessions: held,
    students: students,
    attendances: attendances,
  );
}

// ---------- Bài nộp ----------

/// Bài nộp bài tập lập trình (GET /submissions/:id). Score 0..100 đã trừ phạt muộn.
class TeacherSubmission {
  TeacherSubmission(this.json);
  final Map<String, dynamic> json;
  String get id => '${json['id'] ?? ''}';
  Map<String, dynamic> get user => teacherMap(json['user']);
  String get studentName =>
      '${user['full_name'] ?? user['username'] ?? json['user_id'] ?? ''}';
  String get studentId => '${user['id'] ?? json['user_id'] ?? ''}';
  String get verdict => '${json['verdict'] ?? 'pending'}';
  bool get pending => verdict == 'pending';
  bool get late => json['is_late'] == true;
  num get score => num.tryParse('${json['score']}') ?? 0;
  int get passed => (json['test_cases_passed'] as num?)?.toInt() ?? 0;
  int get total => (json['total_test_cases'] as num?)?.toInt() ?? 0;
  String get language => '${json['language'] ?? ''}';
  String get code => '${json['code'] ?? ''}';
  String? get compileOutput {
    final v = json['compile_output']?.toString();
    return v == null || v.isEmpty ? null : v;
  }

  DateTime? get createdAt =>
      DateTime.tryParse('${json['created_at']}')?.toLocal();
  List<Map<String, dynamic>> get tests => teacherList(json['tests']);
}

/// Đánh số lần nộp của mỗi học sinh (cũ → mới = 1, 2, …).
Map<String, int> teacherSubmissionAttempts(List<TeacherSubmission> rows) {
  final sorted = [...rows]
    ..sort(
      (a, b) =>
          (a.createdAt ?? DateTime(0)).compareTo(b.createdAt ?? DateTime(0)),
    );
  final perUser = <String, int>{};
  return {
    for (final s in sorted)
      s.id: perUser.update(s.studentId, (n) => n + 1, ifAbsent: () => 1),
  };
}

/// Quyền ghi bài tập: phải đúng người dạy lớp (hoặc chủ khoá), không chỉ can_manage.
Future<bool> teacherAssignmentWriteAccess(
  TeacherApi api,
  Map<String, dynamic> detail,
) async {
  if (detail['status'] == 'archived' || detail['can_manage'] != true)
    return false;
  final assigned = teacherList(
    await api.get('/classes/me'),
    keys: const ['classes'],
  );
  if (assigned.any((row) => row['id'] == detail['id'])) return true;
  if (detail['course_id'] == null) return false;
  final user = teacherMap(await api.get('/auth/me'));
  final course = teacherMap(await api.get('/courses/${detail['course_id']}'));
  return user['id'] != null && course['instructor_id'] == user['id'];
}
