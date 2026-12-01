import 'dart:convert';

import 'package:equatable/equatable.dart';

/// Buổi học trực tiếp (LivestreamResponseDTO của backend `/api/livestream`).
class StudentLiveSession extends Equatable {
  const StudentLiveSession({
    required this.id,
    required this.title,
    required this.status,
    this.classId,
    this.scheduledAt,
    this.scheduledEndAt,
    this.startedAt,
    this.hostId,
    this.whiteboardLocked = false,
  });

  final String id;
  final String title;

  /// `scheduled` | `live` | `ended` | `cancelled` (server tính quá giờ).
  final String status;
  final String? classId;
  final DateTime? scheduledAt;
  final DateTime? scheduledEndAt;
  final DateTime? startedAt;

  /// user id của giáo viên chủ buổi (= LiveKit identity)
  final String? hostId;

  /// `settings.whiteboard_locked` lúc tải buổi
  final bool whiteboardLocked;

  bool get isLive => status == 'live';

  /// Buổi đã kết thúc/huỷ thì không join được nữa
  bool get isFinished => status == 'ended' || status == 'cancelled';

  /// Bỏ item lỗi format (thiếu id/status) thay vì hỏng cả list
  static StudentLiveSession? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    final status = raw['status'];
    if (id is! String || id.isEmpty || status is! String) return null;
    final title = raw['title'];
    final classId = raw['class_id'];
    final hostId = raw['host_id'];
    return StudentLiveSession(
      id: id,
      title: title is String ? title : '',
      status: status,
      classId: classId is String && classId.isNotEmpty ? classId : null,
      scheduledAt: _date(raw['scheduled_at']),
      scheduledEndAt: _date(raw['scheduled_end_at']),
      startedAt: _date(raw['started_at']),
      hostId: hostId is String && hostId.isNotEmpty ? hostId : null,
      whiteboardLocked: whiteboardLockedOf(raw['settings']),
    );
  }

  /// Backend trả `settings` dạng chuỗi JSON (hoặc map). Thiếu/hỏng format
  /// → coi như khoá (fail closed, khớp `session-settings.ts` của web).
  static bool whiteboardLockedOf(Object? settings) {
    var value = settings;
    if (value is String) {
      try {
        value = jsonDecode(value);
      } on FormatException {
        return true;
      }
    }
    if (value is! Map) return true;
    return value['whiteboard_locked'] == true;
  }

  static DateTime? _date(Object? value) =>
      value is String ? DateTime.tryParse(value)?.toLocal() : null;

  @override
  List<Object?> get props => [
    id,
    title,
    status,
    classId,
    scheduledAt,
    scheduledEndAt,
    startedAt,
    hostId,
    whiteboardLocked,
  ];
}

/// Kết quả POST `/api/livestream/:id/join` — chứa token LiveKit, KHÔNG đưa vào state/log.
class StudentLiveJoinInfo {
  const StudentLiveJoinInfo({
    required this.token,
    required this.serverUrl,
    this.roomName,
    this.role,
  });

  final String token;
  final String serverUrl;
  final String? roomName;
  final String? role;

  static StudentLiveJoinInfo? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final token = raw['token'];
    final url = raw['server_url'];
    if (token is! String || token.isEmpty) return null;
    if (url is! String || url.isEmpty) return null;
    final room = raw['room_name'];
    final role = raw['role'];
    return StudentLiveJoinInfo(
      token: token,
      serverUrl: url,
      roomName: room is String ? room : null,
      role: role is String ? role : null,
    );
  }

  // Redact token để không lộ qua log
  @override
  String toString() => 'StudentLiveJoinInfo(room: $roomName, role: $role)';
}

/// Một trang danh sách buổi live (theo `total`/`page_size` của backend).
class StudentLiveSessionPage extends Equatable {
  const StudentLiveSessionPage({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  final List<StudentLiveSession> items;
  final int total;
  final int page;
  final int pageSize;

  bool get hasMore => pageSize > 0 && page * pageSize < total;

  @override
  List<Object?> get props => [items, total, page, pageSize];
}
