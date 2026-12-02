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
