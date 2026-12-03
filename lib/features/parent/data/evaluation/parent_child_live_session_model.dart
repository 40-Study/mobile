import 'package:equatable/equatable.dart';

/// Trạng thái buổi live (backend đã quy buổi quá giờ chưa mở về `ended`).
enum ParentLiveStatus {
  scheduled,
  live,
  ended,
  cancelled,
  unknown;

  static ParentLiveStatus parse(Object? raw) => switch (raw) {
    'scheduled' => ParentLiveStatus.scheduled,
    'live' => ParentLiveStatus.live,
    'ended' => ParentLiveStatus.ended,
    'cancelled' => ParentLiveStatus.cancelled,
    _ => ParentLiveStatus.unknown,
  };
}

DateTime? _date(Object? raw) =>
    raw is String && raw.isNotEmpty ? DateTime.tryParse(raw)?.toLocal() : null;

/// Một buổi live của con (`ParentChildLiveSessionDto`).
class ParentChildLiveSession extends Equatable {
  const ParentChildLiveSession({
    required this.id,
    required this.title,
    required this.status,
    this.className,
    this.scheduledAt,
    this.scheduledEndAt,
    this.startedAt,
    this.endedAt,
    this.hasRecording = false,
  });

  static ParentChildLiveSession? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    if (id is! String || id.isEmpty) return null;
    final title = raw['title'];
    final className = raw['class_name'];
    return ParentChildLiveSession(
      id: id,
      title: title is String ? title.trim() : '',
      className: className is String && className.trim().isNotEmpty
          ? className.trim()
          : null,
      status: ParentLiveStatus.parse(raw['status']),
      scheduledAt: _date(raw['scheduled_at']),
      scheduledEndAt: _date(raw['scheduled_end_at']),
      startedAt: _date(raw['started_at']),
      endedAt: _date(raw['ended_at']),
      hasRecording: raw['has_recording'] == true,
    );
  }

  final String id;
  final String title;
  final String? className;
  final ParentLiveStatus status;
  final DateTime? scheduledAt;
  final DateTime? scheduledEndAt;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final bool hasRecording;

  /// Mốc bắt đầu để hiển thị: giờ mở thật, fallback giờ hẹn.
  DateTime? get startTime => startedAt ?? scheduledAt;

  DateTime? get endTime => endedAt ?? scheduledEndAt;

  @override
  List<Object?> get props => [
    id,
    title,
    className,
    status,
    scheduledAt,
    scheduledEndAt,
    startedAt,
    endedAt,
    hasRecording,
  ];
}

/// Một trang `GET /parent/children/:id/live-sessions`.
class ParentLiveSessionPage extends Equatable {
  const ParentLiveSessionPage({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  final List<ParentChildLiveSession> items;
  final int total;
  final int page;
  final int pageSize;

  bool get hasMore => page * pageSize < total;

  @override
  List<Object?> get props => [items, total, page, pageSize];
}
