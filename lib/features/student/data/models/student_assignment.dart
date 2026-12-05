import 'package:equatable/equatable.dart';
import 'package:study/features/student/data/submissions/code_languages.dart';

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
    this.endTime,
    this.closedAt,
    this.extensionUntil,
    this.hasExtension = false,
    this.allowLateSubmission = false,
    this.gracePeriod = Duration.zero,
    this.maxLateDays = 0,
    this.submission,
    this.courseName,
    this.enrollmentId,
    this.className,
    this.courseId,
    this.languages = const [],
    this.starterCode = '',
    this.timeLimit = 0,
    this.memoryLimit = 0,
    this.latePenaltyPercent = 0,
  });

  final String id;
  final String title;
  final String type;
  final String? description;
  final String? classId;

  /// Hạn nộp CỦA HỌC VIÊN (`effective_end_time`): đã được duyệt gia hạn riêng
  /// thì là hạn mới, không thì bằng [endTime].
  final DateTime? dueDate;

  /// Hạn gốc của bài (`end_time`); server so hạn xin gia hạn với mốc này.
  final DateTime? endTime;

  final DateTime? closedAt;
  final DateTime? extensionUntil;

  /// Học viên đang có gia hạn riêng đã duyệt (`has_extension`).
  final bool hasExtension;
  final bool allowLateSubmission;

  /// Nộp trong `grace_period_minutes` sau hạn vẫn tính đúng hạn.
  final Duration gracePeriod;

  /// Số ngày được nộp muộn tính từ hạn gốc; 0 = không giới hạn.
  final int maxLateDays;
  final StudentAssignmentSubmission? submission;

  /// Chỉ có khi bài nằm trong `pending_assignments` của ghi danh.
  final String? courseName;
  final String? enrollmentId;

  /// Lớp của bài (`class_name`); vắng khi backend không xác định được.
  final String? className;

  /// Khoá của phiên/lớp (`course_id`); vắng khi lớp không gắn khoá.
  final String? courseId;

  /// Ngôn ngữ của bài (`language`); `json` = trắc nghiệm, `text` = tự luận.
  final List<String> languages;
  final String starterCode;

  /// Giây mỗi test / MB.
  final int timeLimit;
  final int memoryLimit;

  /// % trừ mỗi ngày nộp muộn.
  final int latePenaltyPercent;

  /// Bài code: có ít nhất một ngôn ngữ máy chấm chạy được → làm trên app.
  bool get isCode => languages.any(isJudgeableLanguage);

  static StudentAssignment? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id']?.toString() ?? '';
    final title = raw['title']?.toString() ?? '';
    if (id.isEmpty || title.isEmpty) return null;
    final description = raw['description']?.toString().trim();
    final endTime = DateTime.tryParse(raw['end_time']?.toString() ?? '');
    return StudentAssignment(
      id: id,
      title: title,
      type: raw['type']?.toString() ?? 'homework',
      description: description == null || description.isEmpty
          ? null
          : description,
      classId: raw['class_id']?.toString(),
      dueDate:
          DateTime.tryParse(raw['effective_end_time']?.toString() ?? '') ??
          endTime,
      endTime: endTime,
      closedAt: DateTime.tryParse(raw['closed_at']?.toString() ?? ''),
      extensionUntil: DateTime.tryParse(
        raw['extension_until']?.toString() ?? '',
      ),
      hasExtension: raw['has_extension'] == true,
      allowLateSubmission: raw['allow_late_submission'] == true,
      gracePeriod: Duration(minutes: _nonNegative(raw['grace_period_minutes'])),
      maxLateDays: _nonNegative(raw['max_late_days']),
      submission: StudentAssignmentSubmission.tryParse(raw['my_submission']),
      className: _nonEmpty(raw['class_name']),
      courseId: _nonEmpty(raw['course_id']),
      languages: raw['language'] is List
          ? [
              for (final l in raw['language'] as List)
                if (l is String) l,
            ]
          : const [],
      starterCode: raw['starter_code'] is String
          ? raw['starter_code'] as String
          : '',
      timeLimit: _nonNegative(raw['time_limit']),
      memoryLimit: _nonNegative(raw['memory_limit']),
      latePenaltyPercent: _nonNegative(raw['late_penalty_percent']),
    );
  }

  static int _nonNegative(Object? value) =>
      value is num && value > 0 ? value.toInt() : 0;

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
    return due != null && now.isAfter(due.add(gracePeriod))
        ? StudentAssignmentStatus.overdue
        : StudentAssignmentStatus.todo;
  }

  /// Khớp backend `assignmentLateness`: quá cửa sổ muộn thì server từ chối nộp.
  bool acceptsLateAt(DateTime now) {
    if (!allowLateSubmission) return false;
    final due = dueDate;
    if (due == null || maxLateDays == 0) return true;
    return !now.isAfter(due.add(Duration(days: maxLateDays)));
  }

  /// Backend cho phép hạn riêng còn hiệu lực vượt qua việc đóng bài sớm.
  bool closedForSubmissionsAt(DateTime now) {
    final closed = closedAt;
    final approved = extensionUntil ?? (hasExtension ? dueDate : null);
    return closed != null &&
        !closed.isAfter(now) &&
        !(approved?.isAfter(now) ?? false);
  }

  bool acceptsSubmissionAt(DateTime now) {
    if (closedForSubmissionsAt(now)) return false;
    final due = dueDate;
    return due == null ||
        !now.isAfter(due.add(gracePeriod)) ||
        acceptsLateAt(now);
  }

  StudentAssignment withEffectiveDeadline(DateTime until) => _copy(
    dueDate: dueDate == null || until.isAfter(dueDate!) ? until : dueDate,
    extensionUntil: until,
    hasExtension: hasExtension || dueDate == null || until.isAfter(dueDate!),
  );

  StudentAssignment withCourse({String? courseName, String? enrollmentId}) =>
      _copy(courseName: courseName, enrollmentId: enrollmentId);

  StudentAssignment _copy({
    DateTime? dueDate,
    bool? hasExtension,
    DateTime? extensionUntil,
    String? courseName,
    String? enrollmentId,
  }) => StudentAssignment(
    id: id,
    title: title,
    type: type,
    description: description,
    classId: classId,
    dueDate: dueDate ?? this.dueDate,
    endTime: endTime,
    closedAt: closedAt,
    extensionUntil: extensionUntil ?? this.extensionUntil,
    hasExtension: hasExtension ?? this.hasExtension,
    allowLateSubmission: allowLateSubmission,
    gracePeriod: gracePeriod,
    maxLateDays: maxLateDays,
    submission: submission,
    courseName: courseName ?? this.courseName,
    enrollmentId: enrollmentId ?? this.enrollmentId,
    className: className,
    courseId: courseId,
    languages: languages,
    starterCode: starterCode,
    timeLimit: timeLimit,
    memoryLimit: memoryLimit,
    latePenaltyPercent: latePenaltyPercent,
  );

  @override
  List<Object?> get props => [
    id,
    title,
    type,
    description,
    classId,
    dueDate,
    endTime,
    closedAt,
    extensionUntil,
    hasExtension,
    allowLateSubmission,
    gracePeriod,
    maxLateDays,
    submission,
    courseName,
    enrollmentId,
    className,
    courseId,
    languages,
    starterCode,
    timeLimit,
    memoryLimit,
    latePenaltyPercent,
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
