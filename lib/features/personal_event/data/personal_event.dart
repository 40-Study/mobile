import 'package:study/features/parent/data/ai/parent_personal_event_api.dart';

/// Lịch riêng của chính người dùng (dto.PersonalEventResponseDTO). Giờ đã đổi
/// sang giờ máy; sự kiện cả ngày lưu 00:00–23:59 của ngày đó.
class PersonalEvent {
  const PersonalEvent({
    required this.id,
    required this.title,
    required this.start,
    required this.end,
    this.description,
    this.location,
    this.isAllDay = false,
    this.reminderMinutes,
  });

  /// Shape sai (thiếu id/giờ) → FormatException để repository báo lỗi.
  factory PersonalEvent.fromJson(Map<Object?, Object?> json) {
    final id = json['id']?.toString();
    final start = DateTime.tryParse(json['start_time']?.toString() ?? '');
    final end = DateTime.tryParse(json['end_time']?.toString() ?? '');
    if (id == null || id.isEmpty || start == null || end == null) {
      throw const FormatException('invalid personal event');
    }
    final reminder = json['reminder_minutes'];
    return PersonalEvent(
      id: id,
      title: json['title']?.toString() ?? '',
      start: start.toLocal(),
      end: end.toLocal(),
      description: _text(json['description']),
      location: _text(json['location']),
      isAllDay: json['is_all_day'] == true,
      reminderMinutes: reminder is num ? reminder.toInt() : null,
    );
  }

  final String id;
  final String title;
  final DateTime start;
  final DateTime end;
  final String? description;
  final String? location;
  final bool isAllDay;

  /// Null hoặc 0 = không nhắc (BE bỏ qua nhắc khi ≤ 0).
  final int? reminderMinutes;

  /// Sự kiện có giao với ngày [day] (giờ máy) không; kết thúc đúng 00:00
  /// không tính sang ngày sau.
  bool occursOn(DateTime day) {
    final from = DateTime(day.year, day.month, day.day);
    final to = DateTime(day.year, day.month, day.day + 1);
    return start.isBefore(to) && (end.isAfter(from) || !start.isBefore(from));
  }

  static String? _text(Object? value) {
    final s = value?.toString().trim();
    return s == null || s.isEmpty ? null : s;
  }
}

/// Giá trị form thêm/sửa lịch riêng (giờ máy).
class PersonalEventDraft {
  const PersonalEventDraft({
    required this.title,
    required this.start,
    required this.end,
    this.isAllDay = false,
    this.location = '',
    this.description = '',
    this.reminderMinutes = 0,
  });

  final String title;
  final DateTime start;
  final DateTime end;
  final bool isAllDay;
  final String location;
  final String description;
  final int reminderMinutes;

  /// Body POST /me/events (dto.CreatePersonalEventDTO): bỏ trường trống.
  Map<String, dynamic> toCreateJson() => {
    'title': title.trim(),
    'start_time': rfc3339(start),
    'end_time': rfc3339(end),
    'is_all_day': isAllDay,
    if (location.trim().isNotEmpty) 'location': location.trim(),
    if (description.trim().isNotEmpty) 'description': description.trim(),
    if (reminderMinutes > 0) 'reminder_minutes': reminderMinutes,
  };

  /// Body PUT /me/events/:id: chỉ trường đổi so với [old]. BE không xoá được
  /// về null nên xoá chữ = gửi chuỗi rỗng, tắt nhắc = gửi 0.
  Map<String, dynamic> toUpdateJson(PersonalEvent old) => {
    if (title.trim() != old.title) 'title': title.trim(),
    if (!start.isAtSameMomentAs(old.start)) 'start_time': rfc3339(start),
    if (!end.isAtSameMomentAs(old.end)) 'end_time': rfc3339(end),
    if (isAllDay != old.isAllDay) 'is_all_day': isAllDay,
    if (location.trim() != (old.location ?? '')) 'location': location.trim(),
    if (description.trim() != (old.description ?? ''))
      'description': description.trim(),
    if (reminderMinutes != (old.reminderMinutes ?? 0))
      'reminder_minutes': reminderMinutes,
  };

  /// BE parse `time.RFC3339`: dùng lại helper UTC của thẻ AI phụ huynh.
  static String rfc3339(DateTime t) => ParentPersonalEventDraft.rfc3339(t);
}
