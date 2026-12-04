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

/// BE membership_status: chỉ "active" mới ghi điểm được (requireStudentInClass);
/// vắng/rỗng coi như đang học (như StudentClassActiveCondition).
bool teacherGradebookActive(Map<String, dynamic> student) =>
    _teacherActiveStatus(student['membership_status']);

bool _teacherActiveStatus(Object? status) =>
    status == null || status == '' || status == 'active';

/// Học sinh đang học: chỉ nhóm này được nhập điểm và tính tiến độ nhập.
List<Map<String, dynamic>> teacherActiveGradebookStudents(
  List<Map<String, dynamic>> students,
) => students.where(teacherGradebookActive).toList();

/// Số học sinh đang học đã có điểm ở cột (bỏ học sinh đã rời lớp).
int teacherColumnFilled(
  List<Map<String, dynamic>> students,
  Map<String, dynamic> column,
) => teacherActiveGradebookStudents(
  students,
).where((s) => teacherGradeFor(s, column) != null).length;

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

/// Ghép sổ điểm BE với sĩ số lớp (đề phòng thiếu dòng).
/// Thứ tự: học sinh đang học theo danh sách lớp, rồi học sinh còn điểm nhưng
/// đã rời lớp (BE membership_status khác "active").
List<Map<String, dynamic>> teacherMergeGradebookStudents(
  List<Map<String, dynamic>> roster,
  List<Map<String, dynamic>> graded,
) {
  final byId = {for (final g in graded) '${g['student_id']}': g};
  final seen = <String>{};
  final result = <Map<String, dynamic>>[];
  for (final s in roster) {
    final id = '${s['student_id'] ?? s['id']}';
    if (!seen.add(id)) continue;
    final row = byId[id];
    // /students trả cả học sinh đã nghỉ (status); nghỉ mà không có điểm thì
    // BE cũng không đưa vào sổ → bỏ
    final status = row?['membership_status'] ?? s['status'];
    if (row == null && !_teacherActiveStatus(status)) continue;
    final name = '${s['full_name'] ?? s['user_name'] ?? s['name'] ?? ''}';
    result.add({
      ...?row,
      'student_id': id,
      'student_name': '${row?['student_name'] ?? ''}'.isNotEmpty
          ? row!['student_name']
          : name,
      'grades': row?['grades'] ?? const <dynamic>[],
      'membership_status': _teacherActiveStatus(status) ? 'active' : status,
    });
  }
  for (final g in graded) {
    if (!seen.add('${g['student_id']}')) continue;
    result.add(g);
  }
  // Như BE: học sinh đang học trước, đã rời lớp xuống cuối
  return [
    ...result.where(teacherGradebookActive),
    ...result.where((s) => !teacherGradebookActive(s)),
  ];
}

/// Sổ điểm đủ sĩ số: GET grades + danh sách học sinh lớp.
/// [finalized] = BE đã chốt (mọi sửa điểm/cột trả 409 GRADES_FINALIZED).
Future<
  ({
    List<Map<String, dynamic>> columns,
    List<Map<String, dynamic>> students,
    bool finalized,
  })
>
teacherLoadGradebook(TeacherApi api, String classId) async {
  final (raw, roster) = await (
    api.get('/classes/$classId/grades'),
    teacherAllPages(api, '/classes/$classId/students', 'students'),
  ).wait;
  final book = teacherPayload(raw);
  final students = teacherMergeGradebookStudents(
    roster,
    teacherList(book['students']),
  );
  return (
    columns: teacherWithOrphanColumns(teacherList(book['columns']), students),
    students: students,
    finalized: book['is_finalized'] == true,
  );
}

/// Điểm không khớp cột nào (vd nhập trước khi có grade_columns) → dựng cột ảo
/// theo title + grade_type để GV vẫn thấy/sửa được. Cột ảo không có id BE.
List<Map<String, dynamic>> teacherWithOrphanColumns(
  List<Map<String, dynamic>> columns,
  List<Map<String, dynamic>> students,
) {
  final result = [...columns];
  final seen = {for (final c in columns) '${c['grade_type']}|${c['name']}'};
  for (final s in students) {
    for (final g in teacherList(s['grades'])) {
      final title = '${g['title'] ?? ''}';
      final key = '${g['grade_type']}|$title';
      if (title.isEmpty || !seen.add(key)) continue;
      result.add({
        'id': 'orphan:$key',
        'name': title,
        'grade_type': g['grade_type'],
        'max_score': g['max_score'] ?? 10,
        'weight': g['weight'] ?? 1,
        'orphan': true,
      });
    }
  }
  return result;
}

/// Số học sinh đang học có ít nhất một điểm.
int teacherGradedStudents(
  List<Map<String, dynamic>> students,
  List<Map<String, dynamic>> columns,
) => teacherActiveGradebookStudents(
  students,
).where((s) => teacherStudentAverage(s, columns) != null).length;

/// Số cột chưa nhập đủ cho học sinh đang học.
int teacherIncompleteColumns(
  List<Map<String, dynamic>> students,
  List<Map<String, dynamic>> columns,
) {
  final active = teacherActiveGradebookStudents(students);
  return active.isEmpty
      ? 0
      : columns
            .where((c) => teacherColumnFilled(active, c) < active.length)
            .length;
}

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

  /// Họ tên → username; không fallback sang UUID (UI tự dùng tên mặc định).
  String get studentName {
    for (final v in [user['full_name'], user['username']]) {
      if ('${v ?? ''}'.trim().isNotEmpty) return '$v';
    }
    return '';
  }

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

/// Tên hiển thị ngôn ngữ lập trình (BE trả lowercase: javascript, cpp…).
String teacherLanguageLabel(String raw) {
  final key = raw.trim().toLowerCase();
  const names = {
    'javascript': 'JavaScript',
    'js': 'JavaScript',
    'nodejs': 'Node.js',
    'typescript': 'TypeScript',
    'ts': 'TypeScript',
    'python': 'Python',
    'python3': 'Python 3',
    'cpp': 'C++',
    'c++': 'C++',
    'c': 'C',
    'csharp': 'C#',
    'c#': 'C#',
    'java': 'Java',
    'go': 'Go',
    'golang': 'Go',
    'rust': 'Rust',
    'kotlin': 'Kotlin',
    'php': 'PHP',
    'ruby': 'Ruby',
    'swift': 'Swift',
    'sql': 'SQL',
    'dart': 'Dart',
  };
  final known = names[key];
  if (known != null) return known;
  if (key.isEmpty) return raw;
  return key[0].toUpperCase() + key.substring(1);
}

/// Bài nộp gộp theo học sinh: lần mới nhất, điểm cao nhất, số lần nộp.
class TeacherStudentSubmissions {
  TeacherStudentSubmissions(this.attempts);

  /// Mới nhất trước.
  final List<TeacherSubmission> attempts;
  TeacherSubmission get latest => attempts.first;
  String get studentId => latest.studentId;
  String get studentName => latest.studentName;
  int get count => attempts.length;

  /// Điểm cao nhất trong các lần đã chấm; null = chưa lần nào chấm xong.
  num? get best {
    final graded = attempts.where((s) => !s.pending).map((s) => s.score);
    return graded.isEmpty ? null : graded.reduce((a, b) => a > b ? a : b);
  }
}

/// Gộp bài nộp theo học sinh; nhóm có lần nộp mới nhất đứng trước.
List<TeacherStudentSubmissions> teacherGroupSubmissions(
  List<TeacherSubmission> rows,
) {
  final sorted = [...rows]
    ..sort(
      (a, b) =>
          (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)),
    );
  final groups = <String, List<TeacherSubmission>>{};
  for (final s in sorted) {
    groups.putIfAbsent(s.studentId, () => []).add(s);
  }
  return [for (final g in groups.values) TeacherStudentSubmissions(g)];
}

/// Học sinh trong lớp chưa nộp lần nào.
List<Map<String, dynamic>> teacherStudentsWithoutSubmission(
  List<Map<String, dynamic>> roster,
  List<TeacherStudentSubmissions> groups,
) {
  final submitted = {for (final g in groups) g.studentId};
  return [
    for (final s in roster)
      if (!submitted.contains('${s['student_id'] ?? s['id']}')) s,
  ];
}

/// Sắp bài tập: đang mở (hạn gần trước) → nháp → đã đóng (mới đóng trước).
List<Map<String, dynamic>> teacherSortAssignments(
  List<Map<String, dynamic>> rows,
  DateTime now,
) {
  DateTime? end(Map<String, dynamic> a) =>
      DateTime.tryParse('${a['end_time']}');
  int group(Map<String, dynamic> a) {
    if (a['is_published'] != true) return 1;
    final e = end(a);
    return e != null && e.isBefore(now) ? 2 : 0;
  }

  return [...rows]..sort((a, b) {
    final g = group(a).compareTo(group(b));
    if (g != 0) return g;
    final ea = end(a), eb = end(b);
    if (ea == null || eb == null) {
      return ea == null ? (eb == null ? 0 : 1) : -1;
    }
    return group(a) == 2 ? eb.compareTo(ea) : ea.compareTo(eb);
  });
}
