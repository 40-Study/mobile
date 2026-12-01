/// Ghép ngày + giờ buổi học từ JSON backend (`date` + "HH:MM:SS").
abstract final class ParentSessionTime {
  static const _vnOffset = Duration(hours: 7);

  /// Ngày lịch theo giờ Việt Nam (+7), không phụ thuộc TZ máy.
  static DateTime vnDay(DateTime instant) {
    final vn = instant.toUtc().add(_vnOffset);
    return DateTime(vn.year, vn.month, vn.day);
  }

  /// Hôm nay theo giờ Việt Nam.
  static DateTime vnToday([DateTime? now]) => vnDay(now ?? DateTime.now());

  /// Y-M-D lấy thẳng từ chuỗi để không lệch ngày do UTC.
  static DateTime? day(Object? value) {
    if (value is! String) return null;
    final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})').firstMatch(value);
    if (m == null) return null;
    return DateTime(
      int.parse(m.group(1)!),
      int.parse(m.group(2)!),
      int.parse(m.group(3)!),
    );
  }

  static DateTime? atTime(DateTime day, Object? value) {
    if (value == null) return null;
    final m = RegExp(r'(\d{1,2}):(\d{2})').firstMatch(value.toString());
    if (m == null) return null;
    return DateTime(
      day.year,
      day.month,
      day.day,
      int.parse(m.group(1)!),
      int.parse(m.group(2)!),
    );
  }

  /// Chỉ nhận chuỗi ngày-giờ đầy đủ; chuỗi chỉ có giờ => null.
  static DateTime? full(Object? value) {
    if (value is! String || !value.contains('-')) return null;
    return DateTime.tryParse(value)?.toLocal();
  }

  /// Start/end của 1 buổi; null khi thiếu ngày (không gán nhầm hôm nay).
  static ({DateTime start, DateTime? end})? range(
    Map<String, dynamic> json, {
    List<String> startKeys = const ['start_time', 'start_date'],
    List<String> endKeys = const ['end_time', 'end_date'],
  }) {
    Object? pick(List<String> keys) => keys
        .map((k) => json[k])
        .firstWhere((v) => v != null, orElse: () => null);
    final rawStart = pick(startKeys);
    final rawEnd = pick(endKeys);
    final d = day(json['date']);
    final start = d != null ? atTime(d, rawStart) : full(rawStart);
    if (start == null) return null;
    final end = d != null ? atTime(d, rawEnd) : full(rawEnd);
    return (start: start, end: end);
  }
}
