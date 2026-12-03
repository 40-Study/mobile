import 'package:equatable/equatable.dart';

/// `reported_type` theo `CreateReportDTO`.
enum ReportTargetType {
  course('course'),
  review('review'),
  discussion('discussion'),
  user('user');

  const ReportTargetType(this.wire);

  final String wire;

  static ReportTargetType? fromWire(Object? value) {
    for (final type in values) {
      if (type.wire == value) return type;
    }
    return null;
  }
}

/// `reason` theo `CreateReportDTO`.
enum ReportReason {
  spam('spam'),
  inappropriate('inappropriate'),
  copyright('copyright'),
  harassment('harassment'),
  other('other');

  const ReportReason(this.wire);

  final String wire;

  static ReportReason? fromWire(Object? value) {
    for (final reason in values) {
      if (reason.wire == value) return reason;
    }
    return null;
  }
}

/// Trạng thái báo cáo (`model.Report.status`); giá trị lạ → [unknown].
enum ReportStatus {
  pending('pending'),
  reviewing('reviewing'),
  resolved('resolved'),
  dismissed('dismissed'),
  unknown('');

  const ReportStatus(this.wire);

  final String wire;

  static ReportStatus fromWire(Object? value) {
    for (final status in values) {
      if (status != unknown && status.wire == value) return status;
    }
    return unknown;
  }
}

String? _text(Object? value) =>
    value is String && value.trim().isNotEmpty ? value.trim() : null;

DateTime? _date(Object? value) {
  final date = value is String ? DateTime.tryParse(value) : null;
  return date != null && date.year > 1 ? date.toLocal() : null;
}

/// Một báo cáo của chính mình (`ReportResponseDTO`). `target` chỉ trả cho
/// kiểm duyệt nên app không có tên đối tượng.
class StudentReport extends Equatable {
  const StudentReport({
    required this.id,
    required this.type,
    required this.reason,
    required this.status,
    this.description,
    this.adminNotes,
    this.resolvedAt,
    this.createdAt,
  });

  final String id;
  final ReportTargetType? type;
  final ReportReason? reason;
  final ReportStatus status;
  final String? description;
  final String? adminNotes;
  final DateTime? resolvedAt;
  final DateTime? createdAt;

  static StudentReport? tryParse(Object? raw) {
    if (raw is! Map<String, dynamic>) return null;
    final id = _text(raw['id']);
    if (id == null) return null;
    return StudentReport(
      id: id,
      type: ReportTargetType.fromWire(raw['reported_type']),
      reason: ReportReason.fromWire(raw['reason']),
      status: ReportStatus.fromWire(raw['status']),
      description: _text(raw['description']),
      adminNotes: _text(raw['admin_notes']),
      resolvedAt: _date(raw['resolved_at']),
      createdAt: _date(raw['created_at']),
    );
  }

  @override
  List<Object?> get props => [
    id,
    type,
    reason,
    status,
    description,
    adminNotes,
    resolvedAt,
    createdAt,
  ];
}

/// `ReportListDTO`: `{data, total, page, page_size}`.
class StudentReportPage extends Equatable {
  const StudentReportPage({
    required this.items,
    required this.total,
    required this.page,
  });

  final List<StudentReport> items;
  final int total;
  final int page;

  static StudentReportPage? tryParse(Object? raw) {
    if (raw is! Map<String, dynamic>) return null;
    final list = raw['data'];
    if (list != null && list is! List) return null;
    return StudentReportPage(
      items: [
        for (final item in (list as List?) ?? const [])
          ?StudentReport.tryParse(item),
      ],
      total: raw['total'] is int ? raw['total'] as int : 0,
      page: raw['page'] is int ? raw['page'] as int : 1,
    );
  }

  @override
  List<Object?> get props => [items, total, page];
}
