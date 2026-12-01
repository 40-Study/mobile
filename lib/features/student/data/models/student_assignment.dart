import 'package:equatable/equatable.dart';

/// Trạng thái bài tập lớp theo góc nhìn học sinh (từ `my_submission` + hạn nộp).
enum StudentAssignmentStatus { todo, overdue, submitted, graded }

/// Bài nộp gần nhất của học sinh (`MySubmissionDTO`). Học sinh nộp code trên web.
class StudentAssignmentSubmission extends Equatable {
  const StudentAssignmentSubmission({
    required this.id,
    required this.isGraded,
    this.score,
    this.maxScore,
    this.submittedAt,
  });

  final String id;
  final bool isGraded;
  final double? score;
  final double? maxScore;
  final DateTime? submittedAt;

  static StudentAssignmentSubmission? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id']?.toString() ?? '';
    if (id.isEmpty) return null;
    return StudentAssignmentSubmission(
      id: id,
      isGraded: raw['status'] == 'graded',
      score: _parseNum(raw['score']),
      maxScore: _parseNum(raw['max_score']),
      submittedAt: DateTime.tryParse(raw['submitted_at']?.toString() ?? ''),
    );
  }

  /// Backend có thể trả điểm dạng số hoặc chuỗi số; giá trị khác bị bỏ qua.
  static double? _parseNum(Object? value) => switch (value) {
    num() => value.toDouble(),
    String() => double.tryParse(value.trim()),
    _ => null,
  };

  @override
  List<Object?> get props => [id, isGraded, score, maxScore, submittedAt];
}

/// Bài tập lớp (homework/project/live_coding) từ `GET /api/me/assignments`.
class StudentAssignment extends Equatable {
  const StudentAssignment({
    required this.id,
    required this.title,
    this.type = 'homework',
    this.description,
    this.classId,
    this.dueDate,
    this.allowLateSubmission = false,
    this.submission,
    this.courseName,
    this.enrollmentId,
    this.className,
    this.courseId,
  });

  final String id;
  final String title;
  final String type;
  final String? description;
  final String? classId;
  final DateTime? dueDate;
  final bool allowLateSubmission;
  final StudentAssignmentSubmission? submission;

  /// Chỉ có khi bài nằm trong `pending_assignments` của ghi danh.
  final String? courseName;
  final String? enrollmentId;

  /// Lớp của bài (`class_name`); vắng khi backend không xác định được.
  final String? className;

  /// Khoá của phiên/lớp (`course_id`); vắng khi lớp không gắn khoá.
  final String? courseId;

  static StudentAssignment? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id']?.toString() ?? '';
    final title = raw['title']?.toString() ?? '';
    if (id.isEmpty || title.isEmpty) return null;
    final description = raw['description']?.toString().trim();
    return StudentAssignment(
      id: id,
      title: title,
      type: raw['type']?.toString() ?? 'homework',
      description: description == null || description.isEmpty
          ? null
          : description,
      classId: raw['class_id']?.toString(),
      dueDate: DateTime.tryParse(raw['end_time']?.toString() ?? ''),
      allowLateSubmission: raw['allow_late_submission'] == true,
      submission: StudentAssignmentSubmission.tryParse(raw['my_submission']),
      className: _nonEmpty(raw['class_name']),
      courseId: _nonEmpty(raw['course_id']),
    );
  }

  static String? _nonEmpty(Object? value) {
    final text = value is String ? value.trim() : null;
    return text == null || text.isEmpty ? null : text;
  }

  StudentAssignmentStatus statusAt(DateTime now) {
    final sub = submission;
    if (sub != null) {
      return sub.isGraded
          ? StudentAssignmentStatus.graded
          : StudentAssignmentStatus.submitted;
    }
    final due = dueDate;
    return due != null && due.isBefore(now)
        ? StudentAssignmentStatus.overdue
        : StudentAssignmentStatus.todo;
  }

  StudentAssignment withCourse({String? courseName, String? enrollmentId}) =>
      StudentAssignment(
        id: id,
        title: title,
        type: type,
        description: description,
        classId: classId,
        dueDate: dueDate,
        allowLateSubmission: allowLateSubmission,
        submission: submission,
        courseName: courseName ?? this.courseName,
        enrollmentId: enrollmentId ?? this.enrollmentId,
        className: className,
        courseId: courseId,
      );

  @override
  List<Object?> get props => [
    id,
    title,
    type,
    description,
    classId,
    dueDate,
    allowLateSubmission,
    submission,
    courseName,
    enrollmentId,
    className,
    courseId,
  ];
}

/// Sắp xếp: quá hạn → cần làm (hạn gần trước, không hạn cuối) → đã nộp → đã chấm.
int compareStudentAssignments(
  StudentAssignment a,
  StudentAssignment b,
  DateTime now,
) {
  // Index enum [todo, overdue, submitted, graded] → thứ tự hiển thị
  const rank = [1, 0, 2, 3];
  final byStatus = rank[a.statusAt(now).index].compareTo(
    rank[b.statusAt(now).index],
  );
  if (byStatus != 0) return byStatus;
  final ad = a.dueDate;
  final bd = b.dueDate;
  if (ad == null && bd == null) return a.title.compareTo(b.title);
  if (ad == null) return 1;
  if (bd == null) return -1;
  return ad.compareTo(bd);
}
