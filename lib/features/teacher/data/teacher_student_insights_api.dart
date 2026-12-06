import 'package:dio/dio.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';

/// Theo dõi học viên của giáo viên: cảnh báo, chỉ số, hồ sơ học tập, ngưỡng.
/// BE: /teachers/me/student-alerts, /student-insights, /alert-thresholds.

/// Tín hiệu cảnh báo (model/student_insight.go, thứ tự hiển thị).
const teacherAlertSignals = [
  'absent_streak',
  'missed_assignments',
  'score_drop',
  'inactive',
  'ai_needs_attention',
  'no_parent',
];

/// BE ép page_size tối đa 100.
const teacherInsightPageSize = 100;

DateTime? _date(dynamic value) =>
    value == null ? null : DateTime.tryParse('$value')?.toLocal();
double? _double(dynamic value) => value is num ? value.toDouble() : null;
int _int(dynamic value) => value is num ? value.toInt() : 0;

/// Người/lớp nhúng trong response insight.
class TeacherInsightRef {
  TeacherInsightRef(this.json);
  final Map<String, dynamic> json;
  String get id => '${json['id'] ?? ''}';
  String get name {
    final name = '${json['name'] ?? ''}'.trim();
    return name.isNotEmpty ? name : '${json['user_name'] ?? ''}';
  }

  String? get avatarUrl => json['avatar_url']?.toString();
}

class TeacherStudentAlert {
  TeacherStudentAlert(this.json);
  final Map<String, dynamic> json;
  String get id => '${json['id'] ?? ''}';
  String get signal => '${json['signal'] ?? ''}';

  /// Mức của học viên trong lớp: high (>= 2 cảnh báo mở) | medium (1).
  String get studentLevel => '${json['student_alert_level'] ?? 'medium'}';
  String get status => '${json['status'] ?? 'open'}';
  String get reason => '${json['reason'] ?? ''}';
  DateTime? get detectedAt => _date(json['detected_at']);
  TeacherInsightRef get student =>
      TeacherInsightRef(teacherMap(json['student']));
  TeacherInsightRef get classRef =>
      TeacherInsightRef(teacherMap(json['class']));
  List<TeacherInsightRef> get parents =>
      teacherList(json['parents']).map(TeacherInsightRef.new).toList();
}

class TeacherAlertList {
  TeacherAlertList(this.json);
  final Map<String, dynamic> json;
  late final List<TeacherStudentAlert> items = teacherList(
    json['items'],
  ).map(TeacherStudentAlert.new).toList();
  Map<String, int> _counts(String key) => {
    for (final e in teacherMap(json[key]).entries) e.key: _int(e.value),
  };
  Map<String, int> get bySignal => _counts('by_signal');
  Map<String, int> get byLevel => _counts('by_level');
}

/// Nhóm cảnh báo theo (học viên, lớp) cho tab "Cần chú ý".
class TeacherAlertGroup {
  TeacherAlertGroup(this.alerts);
  final List<TeacherStudentAlert> alerts;
  TeacherStudentAlert get first => alerts.first;
  bool get high => first.studentLevel == 'high' || alerts.length >= 2;
  List<String> get signals => [
    for (final s in teacherAlertSignals)
      if (alerts.any((a) => a.signal == s)) s,
  ];
}

List<TeacherAlertGroup> teacherGroupAlerts(List<TeacherStudentAlert> alerts) {
  final groups = <String, List<TeacherStudentAlert>>{};
  for (final a in alerts) {
    groups.putIfAbsent('${a.student.id}|${a.classRef.id}', () => []).add(a);
  }
  final result = groups.values.map(TeacherAlertGroup.new).toList();
  // Mức cao trước; giữ thứ tự BE (số cảnh báo mở, mới nhất) trong cùng mức
  final order = {for (var i = 0; i < result.length; i++) result[i]: i};
  result.sort((a, b) {
    if (a.high != b.high) return a.high ? -1 : 1;
    return order[a]!.compareTo(order[b]!);
  });
  return result;
}

class TeacherStudentMetrics {
  TeacherStudentMetrics(this.json);
  final Map<String, dynamic> json;

  /// Phần trăm 0-100; null = chưa có dữ liệu.
  double? get attendanceRate => _double(json['attendance_rate']);
  double? get submissionRate => _double(json['submission_rate']);

  /// Điểm TB thang 100 của BE.
  double? get avgScore => _double(json['avg_score']);
}

/// Một dòng (học viên, lớp) của GET /teachers/me/student-insights.
class TeacherStudentInsight {
  TeacherStudentInsight(this.json);
  final Map<String, dynamic> json;
  TeacherInsightRef get student =>
      TeacherInsightRef(teacherMap(json['student']));
  TeacherInsightRef get classRef =>
      TeacherInsightRef(teacherMap(json['class']));
  TeacherStudentMetrics get metrics =>
      TeacherStudentMetrics(teacherMap(json['metrics']));

  /// high | medium | none.
  String get alertLevel => '${json['alert_level'] ?? 'none'}';
  int get openAlerts => _int(json['open_alerts']);
  List<String> get signals => [
    for (final s in (json['signals'] as List?) ?? const []) '$s',
  ];
  int get currentStreak => _int(json['current_streak']);
  bool get hasParent => json['has_parent'] == true;
}

class TeacherProfileClass {
  TeacherProfileClass(this.json);
  final Map<String, dynamic> json;
  TeacherInsightRef get classRef =>
      TeacherInsightRef(teacherMap(json['class']));
  bool get archived => json['class_status'] == 'archived';
  DateTime? get enrolledAt => _date(json['enrolled_at']);
  TeacherStudentMetrics get metrics =>
      TeacherStudentMetrics(teacherMap(json['metrics']));
  String get alertLevel => '${json['alert_level'] ?? 'none'}';
  List<TeacherStudentAlert> get openAlerts =>
      teacherList(json['open_alerts']).map(TeacherStudentAlert.new).toList();
}

/// Tổng quan hồ sơ: GET /teachers/me/student-insights/:studentId.
class TeacherInsightProfile {
  TeacherInsightProfile(this.json);
  final Map<String, dynamic> json;
  TeacherInsightRef get student =>
      TeacherInsightRef(teacherMap(json['student']));
  List<TeacherProfileClass> get classes =>
      teacherList(json['classes']).map(TeacherProfileClass.new).toList();
  Map<String, dynamic> get _streak => teacherMap(json['streak']);
  int get currentStreak => _int(_streak['current_streak']);
  DateTime? get lastActiveDate => _date(_streak['last_active_date']);
  List<TeacherInsightRef> get parents =>
      teacherList(json['parents']).map(TeacherInsightRef.new).toList();
  bool get hasParent => json['has_parent'] == true || parents.isNotEmpty;
}

class TeacherProfileAssignment {
  TeacherProfileAssignment(this.json);
  final Map<String, dynamic> json;
  String get title => '${json['title'] ?? ''}';
  DateTime? get deadline => _date(json['deadline']);

  /// submitted | late | missed | pending | not_required.
  String get status => '${json['status'] ?? 'pending'}';
  int? get bestScore => (json['best_score'] as num?)?.toInt();
  DateTime? get lastSubmittedAt => _date(json['last_submitted_at']);
}

class TeacherProfileSession {
  TeacherProfileSession(this.json);
  final Map<String, dynamic> json;
  int get sessionNumber => _int(json['session_number']);
  String? get topic => json['topic']?.toString();
  DateTime? get date => DateTime.tryParse('${json['date']}');

  /// present | late | absent | excused | not_recorded.
  String get attendance => '${json['attendance'] ?? 'not_recorded'}';
  int get lateMinutes => _int(json['late_minutes']);
  bool get cancelled => json['session_status'] == 'cancelled';
}

class TeacherProfileGrade {
  TeacherProfileGrade(this.json);
  final Map<String, dynamic> json;
  String get title => '${json['title'] ?? ''}';
  double get score => _double(json['score']) ?? 0;
  double get maxScore => _double(json['max_score']) ?? 10;
  DateTime? get gradedAt => _date(json['graded_at']);
}

class TeacherProfileGradebook {
  TeacherProfileGradebook(this.json);
  final Map<String, dynamic> json;
  TeacherInsightRef get classRef =>
      TeacherInsightRef(teacherMap(json['class']));
  List<TeacherProfileGrade> get grades =>
      teacherList(json['grades']).map(TeacherProfileGrade.new).toList();
  double? get weightedAverage =>
      _double(teacherMap(json['final_grade'])['weighted_average']);
}

class TeacherProfileEvaluation {
  TeacherProfileEvaluation(this.json);
  final Map<String, dynamic> json;
  String get title {
    final session = '${json['session_title'] ?? ''}';
    return session.isNotEmpty ? session : '${json['context_title'] ?? ''}';
  }

  int get overallScore => _int(json['overall_score']);

  /// excellent | good | average | needs_attention...
  String get band => '${json['performance_band'] ?? ''}';
  DateTime? get startedAt => _date(json['session_started_at']);
}

// ===== API =====

Future<List<Map<String, dynamic>>> _pages(
  TeacherApi api,
  String path,
  Map<String, dynamic> query, {
  void Function(Map<String, dynamic> firstPage)? onFirst,
}) async {
  final result = <Map<String, dynamic>>[];
  for (var page = 1; page <= 50; page++) {
    final payload = teacherPayload(
      await api.get(
        path,
        query: {...query, 'page': page, 'page_size': teacherInsightPageSize},
      ),
    );
    if (page == 1) onFirst?.call(payload);
    final rows = teacherList(payload['items']);
    result.addAll(rows);
    final total = payload['total'];
    if (rows.isEmpty ||
        (total is num && result.length >= total) ||
        (total is! num && rows.length < teacherInsightPageSize)) {
      break;
    }
  }
  return result;
}

/// Cảnh báo đang mở (mọi trang); by_signal/by_level lấy từ trang đầu.
Future<TeacherAlertList> teacherStudentAlerts(
  TeacherApi api, {
  String? classId,
  String? signal,
  String? level,
  String status = 'open',
}) async {
  var first = <String, dynamic>{};
  final items = await _pages(api, '/teachers/me/student-alerts', {
    'class_id': ?classId,
    'signal': ?signal,
    'level': ?level,
    'status': status,
  }, onFirst: (p) => first = p);
  return TeacherAlertList({...first, 'items': items});
}

Future<TeacherStudentAlert> teacherDismissAlert(
  TeacherApi api,
  String alertId, {
  String? note,
}) async => TeacherStudentAlert(
  teacherPayload(
    await api.post(
      '/teachers/me/student-alerts/$alertId/dismiss',
      data: {if (note != null && note.trim().isNotEmpty) 'note': note.trim()},
    ),
  ),
);

/// Tính lại cảnh báo một lớp (BE giới hạn 1 lần/phút/lớp → 429).
Future<void> teacherRecomputeAlerts(TeacherApi api, String classId) =>
    api.post('/teachers/me/student-alerts/recompute?class_id=$classId');

bool teacherIsRateLimited(Object error) =>
    error is DioException && error.response?.statusCode == 429;

/// Bản [teacherIsRateLimited] cho [Failure] từ repository.
bool teacherFailureRateLimited(Failure failure) =>
    failure is ServerFailure && failure.statusCode == 429;

/// Lớp giáo viên quản lý được (bỏ lớp lưu trữ / chỉ dạy thay / bị khoá).
Future<List<TeacherClassData>> teacherManagedClasses(TeacherApi api) async =>
    (await teacherAssignedClasses(
      api,
    )).where((c) => !c.archived && !c.substitute && !c.locked).toList();

Future<List<TeacherStudentInsight>> teacherStudentInsights(
  TeacherApi api, {
  String? classId,
  String? alertLevel,
  String? q,
}) async => (await _pages(api, '/teachers/me/student-insights', {
  'class_id': ?classId,
  'alert_level': ?alertLevel,
  if (q != null && q.trim().isNotEmpty) 'q': q.trim(),
})).map(TeacherStudentInsight.new).toList();

String _profilePath(String studentId, [String tail = '']) =>
    '/teachers/me/student-insights/$studentId$tail';

Future<TeacherInsightProfile> teacherInsightProfile(
  TeacherApi api,
  String studentId, {
  String? classId,
}) async => TeacherInsightProfile(
  teacherPayload(
    await api.get(_profilePath(studentId), query: {'class_id': ?classId}),
  ),
);

Future<List<TeacherProfileAssignment>> teacherInsightAssignments(
  TeacherApi api,
  String studentId, {
  String? classId,
}) async => (await _pages(api, _profilePath(studentId, '/assignments'), {
  'class_id': ?classId,
})).map(TeacherProfileAssignment.new).toList();

Future<List<TeacherProfileSession>> teacherInsightAttendance(
  TeacherApi api,
  String studentId, {
  String? classId,
}) async => (await _pages(api, _profilePath(studentId, '/attendance'), {
  'class_id': ?classId,
})).map(TeacherProfileSession.new).toList();

Future<List<TeacherProfileGradebook>> teacherInsightGrades(
  TeacherApi api,
  String studentId, {
  String? classId,
}) async => teacherList(
  teacherPayload(
    await api.get(
      _profilePath(studentId, '/grades'),
      query: {'class_id': ?classId},
    ),
  )['classes'],
).map(TeacherProfileGradebook.new).toList();

Future<List<TeacherProfileEvaluation>> teacherInsightEvaluations(
  TeacherApi api,
  String studentId, {
  String? classId,
}) async => (await _pages(api, _profilePath(studentId, '/ai-evaluations'), {
  'class_id': ?classId,
})).map(TeacherProfileEvaluation.new).toList();

// ===== Ngưỡng cảnh báo =====

/// Trường số của một mục ngưỡng + miền hợp lệ (service/student_insight_thresholds.go).
class TeacherThresholdField {
  const TeacherThresholdField(this.name, this.min, this.max);
  final String name;
  final int min;
  final int max;
}

/// Một mục bật/tắt trên màn ngưỡng.
class TeacherThresholdItem {
  const TeacherThresholdItem(this.signal, this.enabledField, this.fields);
  final String signal;
  final String enabledField;
  final List<TeacherThresholdField> fields;
}

const teacherThresholdItems = [
  TeacherThresholdItem('absent_streak', 'absent_enabled', [
    TeacherThresholdField('absent_consecutive', 1, 20),
  ]),
  TeacherThresholdItem('missed_assignments', 'missed_enabled', [
    TeacherThresholdField('missed_consecutive', 1, 20),
  ]),
  TeacherThresholdItem('score_drop', 'score_drop_enabled', [
    TeacherThresholdField('score_drop_percent', 5, 100),
    TeacherThresholdField('score_window', 2, 10),
  ]),
  TeacherThresholdItem('inactive', 'inactive_enabled', [
    TeacherThresholdField('inactive_days', 2, 60),
  ]),
  TeacherThresholdItem('ai_needs_attention', 'ai_needs_attention_enabled', []),
  TeacherThresholdItem('no_parent', 'no_parent_enabled', []),
];

/// Cấp ngưỡng: teacher | class | student.
enum TeacherThresholdScope { teacher, classScope, student }

/// Một cấp ngưỡng: values (ghi đè của cấp này, null = kế thừa), inherited,
/// effective, sources {field: default|teacher|class|student}.
class TeacherAlertThresholds {
  TeacherAlertThresholds(this.json);
  final Map<String, dynamic> json;
  String get scope => '${json['scope'] ?? 'teacher'}';
  Map<String, dynamic> get values => teacherMap(json['values']);
  Map<String, dynamic> get inherited => teacherMap(json['inherited']);
  Map<String, dynamic> get effective => teacherMap(json['effective']);
  Map<String, dynamic> get sources => teacherMap(json['sources']);
  bool enabled(String field) => effective[field] != false;
  int? number(String field) => (effective[field] as num?)?.toInt();
  int? inheritedNumber(String field) => (inherited[field] as num?)?.toInt();
  String source(String field) => '${sources[field] ?? 'default'}';

  /// Cấp này đang ghi đè ít nhất một trường của mục.
  bool overrides(TeacherThresholdItem item) => [
    item.enabledField,
    ...item.fields.map((f) => f.name),
  ].any((f) => values[f] != null);

  /// Bản sao áp thay đổi cục bộ (cập nhật lạc quan trước khi PUT).
  TeacherAlertThresholds withValue(String field, Object value) =>
      TeacherAlertThresholds({
        ...json,
        'values': {...values, field: value},
        'effective': {...effective, field: value},
        'sources': {...sources, field: scope},
      });
}

String teacherThresholdPath(
  TeacherThresholdScope scope, {
  String? classId,
  String? studentId,
}) => switch (scope) {
  TeacherThresholdScope.teacher => '/teachers/me/alert-thresholds',
  TeacherThresholdScope.classScope =>
    '/teachers/me/alert-thresholds/classes/$classId',
  TeacherThresholdScope.student =>
    '/teachers/me/alert-thresholds/classes/$classId/students/$studentId',
};

Future<TeacherAlertThresholds> teacherGetThresholds(
  TeacherApi api,
  String path,
) async => TeacherAlertThresholds(teacherPayload(await api.get(path)));

/// PUT ghi THAY toàn bộ dòng của cấp → gửi đủ values (null = kế thừa).
Future<TeacherAlertThresholds> teacherPutThresholds(
  TeacherApi api,
  String path,
  Map<String, dynamic> values,
) async =>
    TeacherAlertThresholds(teacherPayload(await api.put(path, data: values)));

Future<TeacherAlertThresholds> teacherDeleteThresholds(
  TeacherApi api,
  String path,
) async => TeacherAlertThresholds(teacherPayload(await api.delete(path)));

/// Lỗi 400 INVALID_ALERT_THRESHOLD → (field, min, max); khác → null.
(String, int, int)? teacherInvalidThreshold(Object error) {
  if (teacherErrorCode(error) != 'INVALID_ALERT_THRESHOLD') return null;
  final body = (error as DioException).response?.data as Map;
  return ('${body['field'] ?? ''}', _int(body['min']), _int(body['max']));
}

const _invalidThresholdCode = 'INVALID_ALERT_THRESHOLD';

/// [Failure] mang khoảng hợp lệ của INVALID_ALERT_THRESHOLD: field nằm ở
/// `errors.first.field`, khoảng ở `errors.first.message` dạng "min:max"
/// (đọc lại bằng [teacherInvalidThresholdOf]).
ServerFailure teacherInvalidThresholdFailure(
  (String, int, int) invalid, {
  String? message,
}) => ServerFailure(
  code: _invalidThresholdCode,
  statusCode: 400,
  message: message,
  errors: [
    ValidationError(field: invalid.$1, message: '${invalid.$2}:${invalid.$3}'),
  ],
);

/// Đọc (field, min, max) từ [teacherInvalidThresholdFailure]; khác → null.
(String, int, int)? teacherInvalidThresholdOf(Failure failure) {
  if (failure is! ServerFailure || failure.code != _invalidThresholdCode) {
    return null;
  }
  final first = failure.errors?.firstOrNull;
  final range = first?.message.split(':');
  if (first == null || range == null || range.length != 2) return null;
  final min = int.tryParse(range[0]);
  final max = int.tryParse(range[1]);
  if (min == null || max == null) return null;
  return (first.field, min, max);
}
