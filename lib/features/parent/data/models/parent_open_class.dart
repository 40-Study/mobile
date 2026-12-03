import 'package:equatable/equatable.dart';

/// Lịch định kỳ của lớp: [weekday] theo `DateTime.weekday` (1 = Thứ Hai).
class ParentOpenClassSchedule extends Equatable {
  const ParentOpenClassSchedule({
    required this.weekday,
    required this.startTime,
    required this.endTime,
  });

  final int weekday;

  /// "HH:MM" giờ VN.
  final String startTime;
  final String endTime;

  @override
  List<Object?> get props => [weekday, startTime, endTime];
}

/// Lớp đang mở của khoá (`GET /courses/:id/open-classes`, `OpenClassDTO`).
class ParentOpenClass extends Equatable {
  const ParentOpenClass({
    required this.id,
    required this.name,
    this.startDate,
    this.seatsLeft,
    this.isFull = false,
    this.teacherNames = const [],
    this.schedules = const [],
  });

  static ParentOpenClass? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    if (id is! String || id.isEmpty) return null;
    final name = raw['name'];
    final start = raw['start_date'];
    final seats = raw['seats_left'];
    return ParentOpenClass(
      id: id,
      name: name is String ? name.trim() : '',
      // Cột DATE "2006-01-02" → ngày local, không lệch timezone
      startDate: start is String ? _day(start) : null,
      seatsLeft: seats is num ? seats.toInt() : null,
      isFull: raw['is_full'] == true,
      teacherNames: [
        if (raw['teachers'] is List)
          for (final t in raw['teachers'] as List)
            if (t is Map &&
                t['full_name'] is String &&
                (t['full_name'] as String).trim().isNotEmpty)
              (t['full_name'] as String).trim(),
      ],
      schedules: [
        if (raw['schedules'] is List)
          for (final s in raw['schedules'] as List) ?_schedule(s),
      ],
    );
  }

  static DateTime? _day(String v) {
    final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})').firstMatch(v);
    if (m == null) return null;
    return DateTime(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
  }

  // Backend day_of_week: 0 = Chủ nhật … 6 = Thứ bảy
  static ParentOpenClassSchedule? _schedule(Object? raw) {
    if (raw is! Map) return null;
    final dow = raw['day_of_week'];
    final start = raw['start_time'];
    final end = raw['end_time'];
    if (dow is! num || dow < 0 || dow > 6 || start is! String) return null;
    return ParentOpenClassSchedule(
      weekday: dow == 0 ? DateTime.sunday : dow.toInt(),
      startTime: start,
      endTime: end is String ? end : '',
    );
  }

  final String id;
  final String name;
  final DateTime? startDate;

  /// null = không giới hạn chỗ.
  final int? seatsLeft;
  final bool isFull;
  final List<String> teacherNames;
  final List<ParentOpenClassSchedule> schedules;

  @override
  List<Object?> get props => [
    id,
    name,
    startDate,
    seatsLeft,
    isFull,
    teacherNames,
    schedules,
  ];
}
