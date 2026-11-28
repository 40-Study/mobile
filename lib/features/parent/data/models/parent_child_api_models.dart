import 'package:equatable/equatable.dart';

/// Parse helpers dùng chung cho DTO `/parent/children/:id/*`.
abstract final class ParentJson {
  static String? string(Object? raw) {
    final value = raw?.toString().trim();
    return value == null || value.isEmpty ? null : value;
  }

  static int? integer(Object? raw) {
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    return int.tryParse(raw?.toString() ?? '');
  }

  // decimal.Decimal của backend có thể ra string ("150000") hoặc number
  static double? number(Object? raw) {
    if (raw is num) return raw.toDouble();
    return double.tryParse(raw?.toString() ?? '');
  }

  static DateTime? date(Object? raw) =>
      raw == null ? null : DateTime.tryParse(raw.toString());

  static Map<String, dynamic> map(Object? raw) =>
      raw is Map<String, dynamic> ? raw : const <String, dynamic>{};

  static List<Map<String, dynamic>> list(Object? raw) => raw is List
      ? raw.whereType<Map<String, dynamic>>().toList()
      : const <Map<String, dynamic>>[];
}

/// Một lớp của con từ `GET /classes` (items[]).
class ParentChildClassSummary extends Equatable {
  const ParentChildClassSummary({
    required this.id,
    required this.name,
    this.courseId,
    this.teacherName,
    this.instructorId,
    this.scheduleSummary,
    this.status,
  });

  factory ParentChildClassSummary.fromJson(Map<String, dynamic> json) {
    return ParentChildClassSummary(
      id: ParentJson.string(json['id']) ?? '',
      name: ParentJson.string(json['name']) ?? '',
      courseId: ParentJson.string(json['course_id']),
      teacherName: ParentJson.string(json['teacher_name']),
      instructorId: ParentJson.string(json['instructor_id']),
      scheduleSummary: ParentJson.string(json['schedule_summary']),
      status: ParentJson.string(json['status']),
    );
  }

  final String id;
  final String name;
  final String? courseId;
  final String? teacherName;
  // null = lớp chưa có giảng viên chính
  final String? instructorId;
  // vd "T2, T4 · 19:00–20:30"; null = lớp chưa có lịch lặp
  final String? scheduleSummary;
  final String? status;

  @override
  List<Object?> get props => [
    id,
    name,
    courseId,
    teacherName,
    instructorId,
    scheduleSummary,
    status,
  ];
}

/// Xu hướng so với kỳ trước (`trend` của backend).
enum ParentInsightTrend { up, down, flat }

/// Chỉ số có so sánh kỳ trước; value/previous null = kỳ đó không có dữ liệu.
class ParentInsightTrendMetric extends Equatable {
  const ParentInsightTrendMetric({
    this.value,
    this.previous,
    this.trend = ParentInsightTrend.flat,
    this.formula,
  });

  factory ParentInsightTrendMetric.fromJson(Map<String, dynamic> json) {
    return ParentInsightTrendMetric(
      value: ParentJson.number(json['value']),
      previous: ParentJson.number(json['previous']),
      trend: switch (json['trend']) {
        'up' => ParentInsightTrend.up,
        'down' => ParentInsightTrend.down,
        _ => ParentInsightTrend.flat,
      },
      formula: ParentJson.string(json['formula']),
    );
  }

  final double? value;
  final double? previous;
  final ParentInsightTrend trend;
  final String? formula;

  @override
  List<Object?> get props => [value, previous, trend, formula];
}

/// Một mốc của chuỗi insight (ngày nếu week, tuần nếu month).
class ParentInsightSeriesPoint extends Equatable {
  const ParentInsightSeriesPoint({
    required this.bucketStart,
    this.averageScore,
    this.submittedCount = 0,
  });

  final DateTime bucketStart;
  final double? averageScore;
  final int submittedCount;

  @override
  List<Object?> get props => [bucketStart, averageScore, submittedCount];
}

/// `GET /parent/children/:id/insights` — luật backend, không phải AI.
class ParentChildInsightsModel extends Equatable {
  const ParentChildInsightsModel({
    required this.childId,
    required this.period,
    this.rangeFrom,
    this.rangeTo,
    this.averageScore = const ParentInsightTrendMetric(),
    this.attendanceRate = const ParentInsightTrendMetric(),
    this.submittedCount = 0,
    this.overdueCount = 0,
    this.series = const [],
    this.notes = const [],
  });

  factory ParentChildInsightsModel.fromJson(
    String childId,
    Map<String, dynamic> json,
  ) {
    final range = ParentJson.map(json['range']);
    final metrics = ParentJson.map(json['metrics']);
    int count(String key) =>
        ParentJson.integer(ParentJson.map(metrics[key])['value']) ?? 0;
    return ParentChildInsightsModel(
      childId: childId,
      period: ParentJson.string(json['period']) ?? 'week',
      rangeFrom: ParentJson.date(range['from']),
      rangeTo: ParentJson.date(range['to']),
      averageScore: ParentInsightTrendMetric.fromJson(
        ParentJson.map(metrics['average_score']),
      ),
      attendanceRate: ParentInsightTrendMetric.fromJson(
        ParentJson.map(metrics['attendance_rate']),
      ),
      submittedCount: count('submitted_count'),
      overdueCount: count('overdue_count'),
      series: [
        for (final point in ParentJson.list(json['series']))
          if (ParentJson.date(point['bucket_start']) case final start?)
            ParentInsightSeriesPoint(
              bucketStart: start,
              averageScore: ParentJson.number(point['average_score']),
              submittedCount: ParentJson.integer(point['submitted_count']) ?? 0,
            ),
      ],
      notes: [
        if (json['notes'] is List)
          for (final note in json['notes'] as List)
            if (ParentJson.string(note) case final text?) text,
      ],
    );
  }

  final String childId;
  final String period;
  // [from, to) giờ Việt Nam; `to` là nửa đêm sau hôm nay
  final DateTime? rangeFrom;
  final DateTime? rangeTo;
  // Thang 0-100 (%)
  final ParentInsightTrendMetric averageScore;
  final ParentInsightTrendMetric attendanceRate;
  final int submittedCount;
  final int overdueCount;
  final List<ParentInsightSeriesPoint> series;
  final List<String> notes;

  // Có số liệu nào để hiện không (khác "kỳ trống")
  bool get hasData =>
      averageScore.value != null ||
      attendanceRate.value != null ||
      submittedCount > 0 ||
      overdueCount > 0 ||
      notes.isNotEmpty;

  @override
  List<Object?> get props => [
    childId,
    period,
    rangeFrom,
    rangeTo,
    averageScore,
    attendanceRate,
    submittedCount,
    overdueCount,
    series,
    notes,
  ];
}
