import 'package:study/features/teacher/data/teacher_api.dart';

// Quản lý bài tập của giảng viên (BE: assignment_manage_router.go). Mọi route
// trả `{data: ...}`; thời điểm RFC3339 UTC.

DateTime? _time(dynamic value) =>
    value == null ? null : DateTime.tryParse('$value');

int _int(dynamic value) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? 0;

double? _double(dynamic value) =>
    value is num ? value.toDouble() : double.tryParse('${value ?? ''}');

Map<String, dynamic> _map(dynamic value) =>
    value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};

List<Map<String, dynamic>> _maps(dynamic value) => value is List
    ? value.whereType<Map<dynamic, dynamic>>().map(_map).toList()
    : const [];

dynamic _data(dynamic raw) =>
    raw is Map && raw.containsKey('data') ? raw['data'] : raw;

/// Trạng thái một học viên với bài (`state` của roster).
abstract final class RosterState {
  static const notSubmitted = 'not_submitted';
  static const finalized = 'finalized';
  static const needsManualGrading = 'needs_manual_grading';
  static const judgeError = 'judge_error';
  static const stuckPending = 'stuck_pending';
  static const judging = 'judging';
  static const awaiting = 'awaiting_finalization';
}

/// Bài nộp mới nhất của một học viên (`latest_submission`).
class RosterSubmission {
  RosterSubmission(Map<String, dynamic> json)
    : id = '${json['id'] ?? ''}',
      language = '${json['language'] ?? ''}',
      verdict = '${json['verdict'] ?? ''}',
      score = _int(json['score']),
      passed = _int(json['test_cases_passed']),
      total = _int(json['total_test_cases']),
      isLate = json['is_late'] == true,
      submittedAt = _time(json['submitted_at']),
      regrading = json['regrading'] == true;
  final String id, language, verdict;
  final int score, passed, total;
  final bool isLate, regrading;
  final DateTime? submittedAt;
}

/// Điểm của bài trong sổ điểm lớp (`grade`).
class RosterGrade {
  RosterGrade(Map<String, dynamic> json)
    : score = _double(json['score']) ?? 0,
      maxScore = _double(json['max_score']) ?? 0,
      isFinal = json['is_final'] == true,
      autoZero = json['auto_zero'] == true;
  final double score, maxScore;
  final bool isFinal, autoZero;
}

/// Yêu cầu gia hạn gần nhất của học viên (`extension`).
class RosterExtension {
  RosterExtension(Map<String, dynamic> json)
    : id = '${json['id'] ?? ''}',
      status = '${json['status'] ?? ''}',
      requestedUntil = _time(json['requested_until']),
      approvedUntil = _time(json['approved_until']),
      activeUntil = _time(json['active_until']);
  final String id, status;
  final DateTime? requestedUntil, approvedUntil, activeUntil;
  bool get pending => status == 'pending';
}

/// Một dòng roster: học viên đang học lớp của bài.
class RosterRow {
  RosterRow(Map<String, dynamic> json)
    : studentId = '${json['student_id'] ?? ''}',
      name = '${json['student_name'] ?? json['user_name'] ?? ''}',
      state = '${json['state'] ?? ''}',
      attempts = _int(json['attempts']),
      submission = json['latest_submission'] is Map
          ? RosterSubmission(_map(json['latest_submission']))
          : null,
      grade = json['grade'] is Map ? RosterGrade(_map(json['grade'])) : null,
      lastRemindedAt = _time(json['last_reminded_at']),
      canRemindAt = _time(json['can_remind_at']),
      extension = json['extension'] is Map
          ? RosterExtension(_map(json['extension']))
          : null;
  final String studentId, name, state;
  final int attempts;
  final RosterSubmission? submission;
  final RosterGrade? grade;
  final DateTime? lastRemindedAt;

  /// Còn trong cooldown nhắc tới thời điểm này; null = nhắc được ngay.
  final DateTime? canRemindAt;
  final RosterExtension? extension;

  bool get notSubmitted => state == RosterState.notSubmitted;
  bool remindable(DateTime now) =>
      notSubmitted && (canRemindAt == null || !canRemindAt!.isAfter(now));
}

/// GET /assignments/:id/roster (đã gộp mọi trang).
class AssignmentRoster {
  AssignmentRoster({
    required this.assignment,
    required this.counts,
    required this.items,
  });
  factory AssignmentRoster.fromJson(dynamic raw) {
    final data = _map(_data(raw));
    return AssignmentRoster(
      assignment: _map(data['assignment']),
      counts: _map(data['counts']).map((k, v) => MapEntry(k, _int(v))),
      items: _maps(data['items']).map(RosterRow.new).toList(),
    );
  }
  final Map<String, dynamic> assignment;
  final Map<String, int> counts;
  final List<RosterRow> items;
  int count(String key) => counts[key] ?? 0;
}

/// Một khoảng điểm (0..100) của phân bố điểm.
class ScoreBucket {
  ScoreBucket(Map<String, dynamic> json)
    : from = _int(json['from']),
      to = _int(json['to']),
      count = _int(json['count']);
  final int from, to, count;
}

/// Test bị trượt nhiều (số thứ tự 1-based).
class FailedTest {
  FailedTest(Map<String, dynamic> json)
    : number = _int(json['number']),
      hidden = json['hidden'] == true,
      failedCount = _int(json['failed_count']),
      runCount = _int(json['run_count']),
      failRate = _double(json['fail_rate']) ?? 0;
  final int number, failedCount, runCount;
  final bool hidden;
  final double failRate;
}

/// Học viên chưa nộp trong thống kê.
class NotSubmittedStudent {
  NotSubmittedStudent(Map<String, dynamic> json)
    : studentId = '${json['student_id'] ?? ''}',
      name = '${json['student_name'] ?? json['user_name'] ?? ''}',
      lastRemindedAt = _time(json['last_reminded_at']),
      canRemindAt = _time(json['can_remind_at']);
  final String studentId, name;
  final DateTime? lastRemindedAt, canRemindAt;
}

/// GET /assignments/:id/stats.
class AssignmentStats {
  AssignmentStats(Map<String, dynamic> json)
    : assignment = _map(json['assignment']),
      studentCount = _int(json['student_count']),
      submittedCount = _int(json['submitted_count']),
      submitRate = _double(json['submit_rate']) ?? 0,
      gradedCount = _int(json['graded_count']),
      acceptedRate = _double(json['accepted_rate']) ?? 0,
      averageScore = _double(json['average_score']),
      lateCount = _int(json['late_count']),
      awaitingFinalization = _int(json['awaiting_finalization_count']),
      finalizedCount = _int(json['finalized_count']),
      verdictBreakdown = _map(
        json['verdict_breakdown'],
      ).map((k, v) => MapEntry(k, _int(v))),
      scoreDistribution = _maps(
        json['score_distribution'],
      ).map(ScoreBucket.new).toList(),
      mostFailedTests = _maps(
        json['most_failed_tests'],
      ).map(FailedTest.new).toList(),
      notSubmitted = _maps(
        json['not_submitted'],
      ).map(NotSubmittedStudent.new).toList(),
      qualityWarnings = _maps(json['quality_warnings']);
  factory AssignmentStats.fromJson(dynamic raw) =>
      AssignmentStats(_map(_data(raw)));

  final Map<String, dynamic> assignment;
  final int studentCount, submittedCount, gradedCount, lateCount;
  final int awaitingFinalization, finalizedCount;
  final double submitRate, acceptedRate;

  /// Điểm TB thang 0..100; null khi chưa có bài chấm.
  final double? averageScore;
  final Map<String, int> verdictBreakdown;
  final List<ScoreBucket> scoreDistribution;
  final List<FailedTest> mostFailedTests;
  final List<NotSubmittedStudent> notSubmitted;
  final List<Map<String, dynamic>> qualityWarnings;

  /// `assignment.can_write`; vắng field → null (để màn dùng quyền dự phòng).
  bool? get canWrite => switch (assignment['can_write']) {
    final bool value => value,
    _ => null,
  };
}

/// Học viên không được nhắc / chốt / cho 0 điểm và lý do.
class ManageSkip {
  ManageSkip(Map<String, dynamic> json)
    : studentId = '${json['student_id'] ?? ''}',
      reason = '${json['reason'] ?? ''}',
      nextAllowedAt = _time(json['next_allowed_at']);
  final String studentId, reason;
  final DateTime? nextAllowedAt;
}

/// POST /assignments/:id/reminders.
class RemindResult {
  RemindResult(Map<String, dynamic> json)
    : reminded = (json['reminded'] as List? ?? const [])
          .map((e) => '$e')
          .toList(),
      skipped = _maps(json['skipped']).map(ManageSkip.new).toList(),
      cooldownHours = _int(json['cooldown_hours']);
  final List<String> reminded;
  final List<ManageSkip> skipped;
  final int cooldownHours;

  /// Lần nhắc sớm nhất có thể của người đang trong cooldown.
  DateTime? get nextAllowedAt {
    final times = skipped.map((s) => s.nextAllowedAt).whereType<DateTime>();
    return times.isEmpty ? null : times.reduce((a, b) => a.isBefore(b) ? a : b);
  }
}

/// POST /assignments/:id/finalize-grades (cả xem trước lẫn xác nhận).
class FinalizeResult {
  FinalizeResult(Map<String, dynamic> json)
    : dryRun = json['dry_run'] == true,
      items = _maps(json['items']),
      finalized = _int(json['finalized']),
      created = _int(json['created']),
      keptManual = _int(json['kept_manual']),
      replacedAutoZero = _int(json['replaced_auto_zero']),
      skipped = _maps(json['skipped']).map(ManageSkip.new).toList();
  final bool dryRun;
  final List<Map<String, dynamic>> items;
  final int finalized, created, keptManual, replacedAutoZero;
  final List<ManageSkip> skipped;
}

/// Kết quả cho 0 điểm / hoàn tác.
class ZeroResult {
  ZeroResult(Map<String, dynamic> json)
    : affected = (json['affected'] as List? ?? const [])
          .map((e) => '$e')
          .toList(),
      skipped = _maps(json['skipped']).map(ManageSkip.new).toList();
  final List<String> affected;
  final List<ManageSkip> skipped;
}

/// Một yêu cầu gia hạn của học viên.
class ExtensionRequest {
  ExtensionRequest(Map<String, dynamic> json)
    : id = '${json['id'] ?? ''}',
      studentId = '${json['student_id'] ?? ''}',
      studentName = '${json['student_name'] ?? ''}',
      reason = '${json['reason'] ?? ''}',
      status = '${json['status'] ?? ''}',
      requestedUntil = _time(json['requested_until']),
      approvedUntil = _time(json['approved_until']),
      reviewedAt = _time(json['reviewed_at']),
      reviewNote = json['review_note']?.toString(),
      createdAt = _time(json['created_at']);
  final String id, studentId, studentName, reason, status;
  final DateTime? requestedUntil, approvedUntil, reviewedAt, createdAt;
  final String? reviewNote;
  bool get pending => status == 'pending';
}

/// Bài đã hết cửa sổ nộp bài chung (cùng luật `zeroGradeBlocked` của BE):
/// đã công bố, và đóng sớm hoặc qua hạn + ân hạn (không cho muộn) hoặc qua hạn
/// + số ngày muộn tối đa. GET /assignments/:id không trả `zero_grade_allowed`.
bool assignmentZeroGradeAllowed(Map<String, dynamic> a, DateTime now) {
  if (a['is_published'] != true) return false;
  final closed = _time(a['closed_at']);
  if (closed != null && !closed.isAfter(now)) return true;
  final end = _time(a['end_time']);
  if (end == null) return false;
  final grace = Duration(
    minutes: _int(a['grace_period_minutes']).clamp(0, 1 << 30),
  );
  if (!now.isAfter(end.add(grace))) return false;
  if (a['allow_late_submission'] != true) return true;
  final maxLateDays = _int(a['max_late_days']);
  return maxLateDays > 0 && now.difference(end) > Duration(days: maxLateDays);
}

/// Bài đang đóng sớm (`closed_at` ≤ bây giờ).
bool assignmentClosed(Map<String, dynamic> a, DateTime now) {
  final closed = _time(a['closed_at']);
  return closed != null && !closed.isAfter(now);
}

String _iso(DateTime value) => value.toUtc().toIso8601String();

/// Gọi nhóm API quản lý một bài tập.
class TeacherAssignmentManageApi {
  TeacherAssignmentManageApi(this.api, this.id);
  final TeacherApi api;
  final String id;
  String get _base => '/assignments/$id';

  /// Gộp mọi trang roster (page_size tối đa 100).
  Future<AssignmentRoster> roster({String? state}) async {
    final items = <RosterRow>[];
    AssignmentRoster? first;
    for (var page = 1; ; page++) {
      final raw = await api.get(
        '$_base/roster',
        query: {'state': ?state, 'page': page, 'page_size': 100},
      );
      final part = AssignmentRoster.fromJson(raw);
      first ??= part;
      items.addAll(part.items);
      final total = _int(_map(_data(raw))['total']);
      if (part.items.isEmpty || items.length >= total) break;
    }
    return AssignmentRoster(
      assignment: first.assignment,
      counts: first.counts,
      items: items,
    );
  }

  Future<AssignmentStats> stats() async =>
      AssignmentStats.fromJson(await api.get('$_base/stats'));

  Future<RemindResult> remind({
    List<String>? studentIds,
    String? message,
  }) async => RemindResult(
    _map(
      _data(
        await api.post(
          '$_base/reminders',
          data: {
            if (studentIds != null && studentIds.isNotEmpty)
              'student_ids': studentIds,
            if (message != null && message.trim().isNotEmpty)
              'message': message.trim(),
          },
        ),
      ),
    ),
  );

  /// [mode]: `accepted` | `auto_graded`; [dryRun] = chỉ xem trước.
  Future<FinalizeResult> finalize({
    required String mode,
    required bool dryRun,
    List<String>? studentIds,
  }) async => FinalizeResult(
    _map(
      _data(
        await api.post(
          '$_base/finalize-grades',
          data: {
            'mode': mode,
            'dry_run': dryRun,
            if (studentIds != null && studentIds.isNotEmpty)
              'student_ids': studentIds,
          },
        ),
      ),
    ),
  );

  Future<ZeroResult> zeroGrades({List<String>? studentIds}) async => ZeroResult(
    _map(
      _data(
        await api.post(
          '$_base/zero-grades',
          data: {
            if (studentIds != null && studentIds.isNotEmpty)
              'student_ids': studentIds,
          },
        ),
      ),
    ),
  );

  Future<ZeroResult> undoZeroGrades(List<String> studentIds) async =>
      ZeroResult(
        _map(
          _data(
            await api.post(
              '$_base/zero-grades/undo',
              data: {'student_ids': studentIds},
            ),
          ),
        ),
      );

  Future<void> extend(DateTime endTime) =>
      api.post('$_base/extend', data: {'end_time': _iso(endTime)});

  Future<void> close() => api.post('$_base/close');

  Future<void> reopen() => api.post('$_base/reopen');

  /// Trả số test case đã sao (bản sao là bản nháp ở lớp đích).
  Future<Map<String, dynamic>> duplicate({
    required String classId,
    String? title,
    DateTime? startTime,
    DateTime? endTime,
  }) async => _map(
    _data(
      await api.post(
        '$_base/duplicate',
        data: {
          'class_id': classId,
          if (title != null && title.trim().isNotEmpty) 'title': title.trim(),
          if (startTime != null) 'start_time': _iso(startTime),
          if (endTime != null) 'end_time': _iso(endTime),
        },
      ),
    ),
  );

  /// `{marked, started, finalized_grades}`.
  Future<Map<String, dynamic>> regrade() async =>
      _map(_data(await api.post('$_base/regrade')));

  Future<List<ExtensionRequest>> extensionRequests({String? status}) async {
    final raw = _data(
      await api.get('$_base/extension-requests', query: {'status': ?status}),
    );
    return _maps(raw).map(ExtensionRequest.new).toList();
  }

  Future<void> approveExtension(
    String requestId, {
    DateTime? approvedUntil,
    String? note,
  }) => api.post(
    '/extension-requests/$requestId/approve',
    data: {
      if (approvedUntil != null) 'approved_until': _iso(approvedUntil),
      if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
    },
  );

  Future<void> rejectExtension(String requestId, {String? note}) => api.post(
    '/extension-requests/$requestId/reject',
    data: {if (note != null && note.trim().isNotEmpty) 'note': note.trim()},
  );
}
