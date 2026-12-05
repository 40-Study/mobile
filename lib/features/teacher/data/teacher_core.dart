import 'package:study/di/di_container.dart';
import 'package:study/features/auth/data/auth_storage.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/l10n/app_localizations.dart';

String teacherDate(DateTime value) =>
    '${value.year}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';

/// BE tính giờ buổi theo múi cố định Asia/Ho_Chi_Minh (UTC+7, không DST).
const teacherVnOffset = Duration(hours: 7);

/// Ngày hiện tại theo giờ VN (date-only), không theo múi giờ của máy.
DateTime teacherVnToday([DateTime? now]) {
  final vn = (now ?? DateTime.now()).toUtc().add(teacherVnOffset);
  return DateTime(vn.year, vn.month, vn.day);
}

String teacherTime(dynamic value) {
  final text = value?.toString() ?? '';
  return text.length >= 5 ? text.substring(0, 5) : text;
}

Map<String, dynamic> teacherPayload(dynamic value) {
  final map = teacherMap(value);
  return map['data'] is Map ? teacherMap(map['data']) : map;
}

class TeacherClassData {
  TeacherClassData(this.json);
  final Map<String, dynamic> json;
  String get id => json['id']?.toString() ?? '';
  String get name =>
      json['name']?.toString() ?? teacherL10n().teacherClassFallbackName;
  String? get organizationId => json['organization_id']?.toString();
  bool get archived => json['status'] == 'archived';
  bool get canManage => json['can_manage'] == true && !archived;
  bool get canSchedule =>
      !archived && (canManage || json['_schedule_write'] == true);
  bool get canAssignTeachers =>
      json['can_assign_teachers'] == true && !archived;
  bool inScope(String? organizationId) => this.organizationId == organizationId;

  /// Lớp chỉ dạy thay một buổi (GET /classes/me teacher_role).
  bool get substitute => json['teacher_role'] == 'substitute';

  /// Dòng dạy thay chưa tới cửa sổ truy cập: chi tiết lớp còn 404 tới lúc này.
  DateTime? get accessOpensAt =>
      DateTime.tryParse('${json['access_opens_at'] ?? ''}');
  bool get locked => accessOpensAt != null;
}

/// "HH:mm dd/MM" theo giờ VN (BE tính cửa sổ theo Asia/Ho_Chi_Minh).
String teacherVnClock(DateTime value) {
  final vn = value.toUtc().add(teacherVnOffset);
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(vn.hour)}:${two(vn.minute)} ${two(vn.day)}/${two(vn.month)}';
}

Future<List<TeacherClassData>> teacherAssignedClasses(TeacherApi api) async {
  final response = await api.get('/classes/me');
  return teacherList(
    response,
    keys: const ['classes'],
  ).map((row) => TeacherClassData(teacherMap(row))).toList();
}

/// These APIs paginate inside data. Fetch every page before scoping or editing
/// attendance so an unloaded student is never mistaken for an absent student.
Future<List<Map<String, dynamic>>> teacherAllPages(
  TeacherApi api,
  String path,
  String key, {
  int pageSize = 100,
  Map<String, dynamic>? query,
}) async {
  final result = <Map<String, dynamic>>[];
  final seen = <String>{};
  for (var page = 1; page <= 500; page++) {
    final payload = teacherPayload(
      await api.get(
        path,
        query: {...?query, 'page': page, 'page_size': pageSize},
      ),
    );
    final rows = teacherList(payload, keys: [key]).map(teacherMap).toList();
    // BE có thể ép page_size nhỏ hơn → dùng size thật để biết trang cuối
    final served = payload['page_size'] ?? payload['limit'];
    final size = served is num && served > 0 ? served.toInt() : pageSize;
    var added = 0;
    for (final row in rows) {
      final id = row['id']?.toString();
      if (id != null && id.isNotEmpty && !seen.add(id)) continue;
      result.add(row);
      added++;
    }
    final total = payload['total'];
    // Trang không thêm gì mới = BE bỏ qua page → dừng tránh loop
    if (rows.isEmpty ||
        added == 0 ||
        (total is num && result.length >= total) ||
        (total is! num && rows.length < size)) {
      break;
    }
  }
  return result;
}

/// Lớp có trong /me/timetable nhưng không có trong /classes/me (dự phòng; BE đã
/// trả cả lớp dạy thay) → dựng tạm từ dòng lịch, chỉ đọc.
List<TeacherClassData> teacherTimetableClasses(
  List<TeacherClassData> classes,
  Map<String, dynamic> timetable,
) {
  final result = [...classes];
  final ids = {for (final c in classes) c.id};
  for (final row in teacherList(
    timetable,
    keys: const ['entries'],
  ).map(teacherMap)) {
    final id = row['class_id']?.toString();
    if (id == null || id.isEmpty || !ids.add(id)) continue;
    result.add(
      TeacherClassData({
        'id': id,
        'name': ?row['class_name'],
        'organization_id': ?row['organization_id'],
        'can_manage': false,
        'from_timetable': true,
      }),
    );
  }
  return result;
}

class TeacherOccurrence {
  TeacherOccurrence({
    required this.json,
    required this.date,
    required this.classData,
  });
  final Map<String, dynamic> json;
  final DateTime date;
  final TeacherClassData classData;
  String? get sessionId => json['session_id']?.toString();
  String get classId => classData.id;
  String get topic => json['topic']?.toString() ?? '';
  String get start => teacherTime(json['start_time']);
  String get end => teacherTime(json['end_time']);
  String get status => json['status']?.toString() ?? 'scheduled';
  bool get projected => sessionId == null;
}

/// Materialize weekly schedules without duplicating generated or cancelled
/// occurrences. Dates and HH:mm are local wall-clock values, not UTC instants.
List<TeacherOccurrence> teacherOccurrences({
  required Map<String, dynamic> timetable,
  required List<TeacherClassData> classes,
  required DateTime from,
  required DateTime to,
}) {
  final byId = {for (final c in classes) c.id: c};
  final rows = teacherList(
    timetable,
    keys: const ['entries'],
  ).map(teacherMap).toList();
  final cancelled = teacherList(
    timetable,
    keys: const ['cancelled_occurrences'],
  ).map(teacherMap);
  final excluded = <String>{
    for (final row in cancelled) '${row['schedule_id']}/${row['date']}',
    for (final row in rows)
      if (row['session_id'] != null && row['schedule_id'] != null)
        '${row['schedule_id']}/${row['date']}',
  };
  final result = <TeacherOccurrence>[];
  for (final row in rows) {
    final classData = byId[row['class_id']];
    if (classData == null || row['status'] == 'cancelled') continue;
    final rawDate = row['date']?.toString();
    if (rawDate != null) {
      final date = DateTime.tryParse(rawDate);
      if (date != null && !date.isBefore(from) && !date.isAfter(to)) {
        result.add(
          TeacherOccurrence(json: row, date: date, classData: classData),
        );
      }
      continue;
    }
    final effectiveFrom = DateTime.tryParse('${row['effective_from']}');
    final effectiveUntil = DateTime.tryParse('${row['effective_until']}');
    for (
      var day = from;
      !day.isAfter(to);
      day = DateTime(day.year, day.month, day.day + 1)
    ) {
      if (day.weekday % 7 != row['day_of_week'] ||
          (effectiveFrom != null && day.isBefore(effectiveFrom)) ||
          (effectiveUntil != null && day.isAfter(effectiveUntil)) ||
          excluded.contains('${row['schedule_id']}/${teacherDate(day)}')) {
        continue;
      }
      result.add(TeacherOccurrence(json: row, date: day, classData: classData));
    }
  }
  result.sort((a, b) {
    final date = a.date.compareTo(b.date);
    return date != 0 ? date : a.start.compareTo(b.start);
  });
  return result;
}

Future<List<TeacherOccurrence>> teacherLoadTimetable(
  TeacherApi api,
  String? organizationId,
  DateTime from,
  DateTime to,
) async {
  final classes = await teacherAssignedClasses(api);
  final raw = teacherPayload(
    await api.get(
      '/me/timetable',
      query: {
        'sessions_from': teacherDate(from),
        'sessions_to': teacherDate(to),
      },
    ),
  );
  return teacherOccurrences(
    timetable: raw,
    classes: teacherTimetableClasses(
      classes,
      raw,
    ).where((c) => c.inScope(organizationId)).toList(),
    from: from,
    to: to,
  );
}

String teacherStatus(dynamic value, {AppLocalizations? l10n}) {
  final t = teacherL10n(l10n);
  return switch (value) {
    'scheduled' => t.teacherStatusScheduled,
    'in_progress' => t.teacherStatusInProgress,
    'completed' => t.teacherStatusCompleted,
    'cancelled' => t.teacherStatusCancelled,
    'draft' => t.teacherStatusDraft,
    'active' => t.teacherStatusActive,
    'archived' => t.teacherStatusArchived,
    'pending' => t.teacherStatusPending,
    'approved' => t.teacherStatusApproved,
    'rejected' => t.teacherStatusRejected,
    _ => value?.toString() ?? '',
  };
}

/// Tiêu đề "Buổi N – chủ đề"; chủ đề đã mở đầu bằng "Buổi N" thì bỏ tiền tố.
String teacherSessionTitle(
  AppLocalizations l10n, {
  int? number,
  String topic = '',
  String fallback = '',
}) {
  final text = topic.trim();
  if (number == null || number <= 0) return text.isNotEmpty ? text : fallback;
  final prefix = l10n.teacherSchedSessionNo(number);
  if (text.isEmpty) return prefix;
  if (teacherTopicHasNumber(text, prefix)) return text;
  return '$prefix – $text';
}

/// Chủ đề đã có "Buổi N" ở đầu (không nhầm "Buổi 1" với "Buổi 14").
bool teacherTopicHasNumber(String topic, String prefix) {
  final t = topic.toLowerCase();
  final p = prefix.toLowerCase();
  if (!t.startsWith(p)) return false;
  return t.length == p.length || !RegExp(r'\d').hasMatch(t[p.length]);
}

/// Quyền lịch độc lập quyền sửa lớp; quyền tổ chức chỉ áp dụng đúng scope.
Future<bool> teacherScheduleWriteAccess(
  TeacherApi api,
  TeacherClassData detail, {
  String? activeOrganizationId,
}) async {
  if (detail.archived) return false;
  if (detail.canManage) return true;
  final org = detail.organizationId;
  if (org == null || org.isEmpty) return false;
  try {
    final selected =
        activeOrganizationId ??
        (await diContainer<AuthStorage>().getActiveOrg())?.id;
    if (selected != org) return false;
    final body = teacherPayload(await api.get('/auth/me/permissions'));
    final permissions = body['permissions'];
    return permissions is List &&
        permissions.any(
          (p) =>
              p == 'ORG_SCHEDULE_MANAGE' ||
              p == 'ORG_CLASSES_MANAGE' ||
              p == '*',
        );
  } catch (_) {
    return false;
  }
}
