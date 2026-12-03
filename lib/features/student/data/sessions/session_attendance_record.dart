import 'package:equatable/equatable.dart';

/// Dòng điểm danh của học viên cho một buổi (SessionAttendanceResponseDTO).
class SessionAttendanceRecord extends Equatable {
  const SessionAttendanceRecord({
    required this.sessionId,
    this.status,
    this.checkInTime,
    this.checkOutTime,
  });

  final String sessionId;
  final String? status;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;

  static SessionAttendanceRecord? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final sessionId = raw['session_id'];
    if (sessionId is! String || sessionId.isEmpty) return null;
    DateTime? time(Object? v) =>
        v is String ? DateTime.tryParse(v)?.toLocal() : null;
    return SessionAttendanceRecord(
      sessionId: sessionId,
      status: raw['status'] is String ? raw['status'] as String : null,
      checkInTime: time(raw['check_in_time']),
      checkOutTime: time(raw['check_out_time']),
    );
  }

  @override
  List<Object?> get props => [sessionId, status, checkInTime, checkOutTime];
}

enum SessionCheckAction { none, checkIn, checkOut }

/// Nút ở đáy theo giờ: check-in từ 15' trước giờ học tới hết giờ,
/// check-out từ 15' trước giờ kết thúc tới 30' sau (cùng ngày).
SessionCheckAction sessionCheckAction({
  required DateTime start,
  required DateTime end,
  required DateTime now,
  required SessionAttendanceRecord? record,
  bool cancelled = false,
}) {
  if (cancelled) return SessionCheckAction.none;
  final sameDay =
      now.year == start.year &&
      now.month == start.month &&
      now.day == start.day;
  if (!sameDay) return SessionCheckAction.none;
  final checkedIn = record?.checkInTime != null;
  if (!checkedIn) {
    final open = !now.isBefore(start.subtract(const Duration(minutes: 15)));
    return open && !now.isAfter(end)
        ? SessionCheckAction.checkIn
        : SessionCheckAction.none;
  }
  if (record?.checkOutTime != null) return SessionCheckAction.none;
  final outOpen = !now.isBefore(end.subtract(const Duration(minutes: 15)));
  return outOpen && !now.isAfter(end.add(const Duration(minutes: 30)))
      ? SessionCheckAction.checkOut
      : SessionCheckAction.none;
}
