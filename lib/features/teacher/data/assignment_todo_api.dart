import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';

int _int(dynamic value) => value is num ? value.toInt() : 0;
DateTime? _time(dynamic value) =>
    value == null ? null : DateTime.tryParse('$value')?.toLocal();

/// Phạm vi việc bài tập: của tôi (mặc định) hoặc cả tổ chức (chỉ chủ tổ chức).
enum TeacherTodoScope {
  me,
  org;

  String get query => name;
}

/// Một bài trong các nhóm việc (TeacherAssignmentItem của BE).
class TeacherTodoAssignment {
  TeacherTodoAssignment(this.json);
  final Map<String, dynamic> json;
  String get id => '${json['id'] ?? ''}';
  String get title => '${json['title'] ?? ''}';
  String get className => '${json['class_name'] ?? ''}';
  String get status => '${json['status'] ?? ''}';
  bool get published => json['is_published'] == true;
  bool get canWrite => json['can_write'] == true;
  DateTime? get endTime => _time(json['end_time']);
  DateTime? get closedAt => _time(json['closed_at']);
  DateTime? get startTime => _time(json['start_time']);
  int get studentCount => _int(json['student_count']);
  int get submittedCount => _int(json['submitted_count']);
  int get missingCount => _int(json['unresolved_missing_count']);
  int get awaitingCount => _int(json['awaiting_finalization_count']);
  int get manualCount => _int(json['needs_manual_grading_count']);
  int get stuckCount => _int(json['stuck_pending_count']);
  int get judgeErrorCount => _int(json['judge_error_count']);
}

/// Yêu cầu gia hạn chờ duyệt (TodoExtensionItem).
class TeacherTodoExtension {
  TeacherTodoExtension(this.json);
  final Map<String, dynamic> json;
  String get requestId => '${json['request_id'] ?? ''}';
  String get assignmentId => '${json['assignment_id'] ?? ''}';
  String get assignmentTitle => '${json['assignment_title'] ?? ''}';
  String get className => '${json['class_name'] ?? ''}';
  String get studentName => '${json['student_name'] ?? ''}';
  String get reason => '${json['reason'] ?? ''}';
  int get requestedDays => _int(json['requested_days']);
  DateTime? get requestedUntil => _time(json['requested_until']);
}

/// Một nhóm việc: [count] là tổng thật, [items] đã cắt theo limit.
class TeacherTodoBucket<T> {
  const TeacherTodoBucket(this.count, this.items);
  final int count;
  final List<T> items;
  bool get isEmpty => count == 0 && items.isEmpty;

  static TeacherTodoBucket<T> parse<T>(
    dynamic raw,
    T Function(Map<String, dynamic>) item,
  ) {
    final map = raw is Map ? raw : const <String, dynamic>{};
    final items = teacherList(map['items']).map(item).toList();
    final count = map['count'];
    return TeacherTodoBucket(
      count is num ? count.toInt() : items.length,
      items,
    );
  }
}

/// GET /teacher/assignments/todo.
class TeacherAssignmentTodo {
  TeacherAssignmentTodo(Map<String, dynamic> json)
    : scope = json['scope'] == 'org'
          ? TeacherTodoScope.org
          : TeacherTodoScope.me,
      badgeCount = _int(json['badge_count']),
      orgBadgeCount = json['org_badge_count'] is num
          ? (json['org_badge_count'] as num).toInt()
          : null,
      extensions = TeacherTodoBucket.parse(
        json['pending_extensions'],
        TeacherTodoExtension.new,
      ),
      awaiting = TeacherTodoBucket.parse(
        json['awaiting_finalization'],
        TeacherTodoAssignment.new,
      ),
      overdue = TeacherTodoBucket.parse(
        json['overdue_missing'],
        TeacherTodoAssignment.new,
      ),
      dueSoon = TeacherTodoBucket.parse(
        json['due_soon'],
        TeacherTodoAssignment.new,
      ),
      stuck = TeacherTodoBucket.parse(
        json['stuck_submissions'],
        TeacherTodoAssignment.new,
      ),
      unpublished = TeacherTodoBucket.parse(
        json['unpublished'],
        TeacherTodoAssignment.new,
      );
  final TeacherTodoScope scope;
  final int badgeCount;

  /// Chỉ có khi scope=org (BE để badge_count = 0 ở phạm vi tổ chức).
  final int? orgBadgeCount;
  final TeacherTodoBucket<TeacherTodoExtension> extensions;
  final TeacherTodoBucket<TeacherTodoAssignment> awaiting;
  final TeacherTodoBucket<TeacherTodoAssignment> overdue;
  final TeacherTodoBucket<TeacherTodoAssignment> dueSoon;
  final TeacherTodoBucket<TeacherTodoAssignment> stuck;
  final TeacherTodoBucket<TeacherTodoAssignment> unpublished;

  bool get isEmpty => [
    extensions,
    awaiting,
    overdue,
    dueSoon,
    stuck,
    unpublished,
  ].every((b) => b.isEmpty);

  TeacherTodoCount get counts => TeacherTodoCount(
    scope: scope,
    badgeCount: badgeCount,
    orgBadgeCount: orgBadgeCount,
    extensions: extensions.count,
    awaiting: awaiting.count,
    overdue: overdue.count,
    stuck: stuck.count,
    dueSoon: dueSoon.count,
    unpublished: unpublished.count,
  );
}

/// GET /teacher/assignments/todo/count (badge menu, BE cache 30 giây).
class TeacherTodoCount {
  const TeacherTodoCount({
    this.scope = TeacherTodoScope.me,
    this.badgeCount = 0,
    this.orgBadgeCount,
    this.extensions = 0,
    this.awaiting = 0,
    this.overdue = 0,
    this.stuck = 0,
    this.dueSoon = 0,
    this.unpublished = 0,
  });
  factory TeacherTodoCount.fromJson(Map<String, dynamic> json) =>
      TeacherTodoCount(
        scope: json['scope'] == 'org'
            ? TeacherTodoScope.org
            : TeacherTodoScope.me,
        badgeCount: _int(json['badge_count']),
        orgBadgeCount: json['org_badge_count'] is num
            ? (json['org_badge_count'] as num).toInt()
            : null,
        extensions: _int(json['pending_extensions']),
        awaiting: _int(json['awaiting_finalization']),
        overdue: _int(json['overdue_missing']),
        stuck: _int(json['stuck_submissions']),
        dueSoon: _int(json['due_soon']),
        unpublished: _int(json['unpublished']),
      );
  final TeacherTodoScope scope;
  final int badgeCount;
  final int? orgBadgeCount;
  final int extensions;
  final int awaiting;
  final int overdue;
  final int stuck;
  final int dueSoon;
  final int unpublished;
}

Future<TeacherAssignmentTodo> teacherAssignmentTodo(
  TeacherApi api, {
  TeacherTodoScope scope = TeacherTodoScope.me,
  int limit = 20,
}) async => TeacherAssignmentTodo(
  teacherPayload(
    await api.get(
      '/teacher/assignments/todo',
      query: {'limit': limit, 'scope': scope.query},
    ),
  ),
);

Future<TeacherTodoCount> teacherAssignmentTodoCount(
  TeacherApi api, {
  TeacherTodoScope scope = TeacherTodoScope.me,
}) async => TeacherTodoCount.fromJson(
  teacherPayload(
    await api.get(
      '/teacher/assignments/todo/count',
      query: {'scope': scope.query},
    ),
  ),
);

/// Duyệt (approved_until mặc định = hạn học viên xin) hoặc từ chối gia hạn.
Future<void> teacherDecideExtension(
  TeacherApi api,
  String requestId, {
  required bool approve,
  String? note,
}) async {
  final text = note?.trim() ?? '';
  await api.post(
    '/extension-requests/$requestId/${approve ? 'approve' : 'reject'}',
    data: {if (text.isNotEmpty) 'note': text},
  );
}

/// Chế độ chốt điểm: accepted (BE mặc định, chỉ bài đạt hết test) hoặc
/// auto_graded (mọi bài đã chấm tự động có kết quả).
enum TeacherFinalizeMode {
  accepted,
  autoGraded;

  String get value => this == accepted ? 'accepted' : 'auto_graded';
}

class TeacherFinalizeResult {
  TeacherFinalizeResult(Map<String, dynamic> json)
    : dryRun = json['dry_run'] == true,
      items = teacherList(json['items']),
      finalized = _int(json['finalized']),
      skipped = teacherList(json['skipped']).length;
  final bool dryRun;
  final List<Map<String, dynamic>> items;
  final int finalized;
  final int skipped;
  List<String> get studentIds => [
    for (final item in items) '${item['student_id']}',
  ];

  /// Học viên giữ điểm giảng viên đã nhập (chỉ đánh dấu đã chốt).
  int get keptManual =>
      items.where((item) => item['action'] == 'keep_manual').length;
}

/// POST /assignments/:id/finalize-grades. Xác nhận gửi đúng danh sách đã xem
/// trước để không chốt thêm người nộp sau lúc xem.
Future<TeacherFinalizeResult> teacherFinalizeGrades(
  TeacherApi api,
  String assignmentId, {
  required TeacherFinalizeMode mode,
  required bool dryRun,
  List<String>? studentIds,
}) async => TeacherFinalizeResult(
  teacherPayload(
    await api.post(
      '/assignments/$assignmentId/finalize-grades',
      data: {
        'mode': mode.value,
        if (studentIds != null && studentIds.isNotEmpty)
          'student_ids': studentIds,
        'dry_run': dryRun,
      },
    ),
  ),
);

/// POST /assignments/:id/reminders với body rỗng = nhắc mọi học viên chưa nộp.
Future<({int reminded, int skipped})> teacherRemindAssignment(
  TeacherApi api,
  String assignmentId,
) async {
  final data = teacherPayload(
    await api.post(
      '/assignments/$assignmentId/reminders',
      data: <String, dynamic>{},
    ),
  );
  return (
    reminded: data['reminded'] is List ? (data['reminded'] as List).length : 0,
    skipped: data['skipped'] is List ? (data['skipped'] as List).length : 0,
  );
}

/// POST /assignments/:id/regrade (202).
Future<({int marked, bool started, int finalizedGrades})>
teacherRegradeAssignment(TeacherApi api, String assignmentId) async {
  final data = teacherPayload(
    await api.post('/assignments/$assignmentId/regrade'),
  );
  return (
    marked: _int(data['marked']),
    started: data['started'] == true,
    finalizedGrades: _int(data['finalized_grades']),
  );
}
