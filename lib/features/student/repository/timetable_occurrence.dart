// Status không còn học (schedule tắt / session bị hủy)
const _inactiveStatuses = {'inactive', 'cancelled', 'canceled'};

DateTime? _parseDay(Object? value) {
  if (value is! String || value.isEmpty) return null;
  final parsed = DateTime.tryParse(value);
  if (parsed == null) return null;
  return DateTime(parsed.year, parsed.month, parsed.day);
}

/// Check entry `/api/me/timetable` có diễn ra vào [day] không.
// Lặp theo day_of_week (0=CN) nhưng chỉ trong effective_from..effective_until
bool timetableEntryOccursOn(Map<Object?, Object?> entry, DateTime day) {
  final status = entry['status'];
  if (status is String && _inactiveStatuses.contains(status)) return false;

  final target = DateTime(day.year, day.month, day.day);
  // Session đơn lẻ có date cụ thể
  final date = _parseDay(entry['date']);
  if (date != null) return date == target;

  final dow = target.weekday == DateTime.sunday ? 0 : target.weekday;
  if (entry['day_of_week'] != dow) return false;

  final from = _parseDay(entry['effective_from']);
  if (from != null && target.isBefore(from)) return false;
  final until = _parseDay(entry['effective_until']);
  if (until != null && target.isAfter(until)) return false;
  return true;
}

String _dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// Một buổi trong ngày từ `/api/me/timetable?sessions_from&sessions_to`.
typedef TimetableOccurrence = ({
  Map<Object?, Object?> entry,
  bool cancelled,
  bool extra,
});

/// Buổi trong [day]: buổi cụ thể (session_id) thay cho lịch lặp cùng
/// schedule_id; ngày lặp nằm trong cancelled_occurrences → buổi đã huỷ.
List<TimetableOccurrence> timetableOccurrencesOn(
  Map<Object?, Object?> data,
  DateTime day,
) {
  final entries = (data['entries'] as List? ?? const [])
      .whereType<Map<Object?, Object?>>()
      .toList();
  final key = _dayKey(day);
  final cancelled = {
    for (final c in (data['cancelled_occurrences'] as List? ?? const []))
      if (c is Map && c['date'] == key) c['schedule_id'],
  };
  final result = <TimetableOccurrence>[];
  final coveredSchedules = <Object?>{};
  for (final e in entries) {
    if (e['session_id'] == null || !timetableEntryOccursOn(e, day)) continue;
    if (e['schedule_id'] != null) coveredSchedules.add(e['schedule_id']);
    // Buổi ngoài lịch lặp (không schedule_id): tạo tay / học bù
    result.add((entry: e, cancelled: false, extra: e['schedule_id'] == null));
  }
  for (final e in entries) {
    if (e['session_id'] != null) continue;
    final id = e['schedule_id'];
    if (coveredSchedules.contains(id)) continue;
    if (cancelled.contains(id)) {
      // timetableEntryOccursOn bỏ qua status; huỷ chỉ áp dụng ngày này
      if (_recurringOn(e, day)) {
        result.add((entry: e, cancelled: true, extra: false));
      }
      continue;
    }
    if (timetableEntryOccursOn(e, day)) {
      result.add((entry: e, cancelled: false, extra: false));
    }
  }
  return result;
}

bool _recurringOn(Map<Object?, Object?> entry, DateTime day) =>
    timetableEntryOccursOn({...entry, 'status': null}, day);
