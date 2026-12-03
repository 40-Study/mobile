import 'package:equatable/equatable.dart';

/// Mức hiệu suất theo backend (model.PerformanceBand*).
enum SessionEvaluationBand { excellent, good, average, needsAttention, unknown }

/// Nguồn buổi được đánh giá: video bài học hay livestream.
enum SessionEvaluationSource { video, live, unknown }

SessionEvaluationBand _band(Object? value) => switch (value) {
  'excellent' => SessionEvaluationBand.excellent,
  'good' => SessionEvaluationBand.good,
  'average' => SessionEvaluationBand.average,
  'needs_attention' => SessionEvaluationBand.needsAttention,
  _ => SessionEvaluationBand.unknown,
};

SessionEvaluationSource _source(Object? value) => switch (value) {
  'video' => SessionEvaluationSource.video,
  'live' => SessionEvaluationSource.live,
  _ => SessionEvaluationSource.unknown,
};

// Score thành phần nullable (vd hiểu bài chỉ có khi đã trả lời câu hỏi)
int? _score(Object? value) =>
    value is int && value >= 0 && value <= 100 ? value : null;

int _nonNegativeInt(Object? value) => value is num && value >= 0
    ? value.round()
    : value == null
    ? 0
    : throw const FormatException();

/// Một dòng của GET /me/session-evaluations (dto.SessionEvaluationItemDTO).
final class SessionEvaluationItem extends Equatable {
  const SessionEvaluationItem({
    required this.id,
    required this.source,
    required this.sessionTitle,
    required this.contextTitle,
    required this.startedAt,
    required this.durationSeconds,
    required this.activeSeconds,
    required this.overallScore,
    required this.band,
    this.focusScore,
    this.engagementScore,
    this.comprehensionScore,
    this.disciplineScore,
    this.headline = '',
    this.summary = '',
  });

  final String id;
  final SessionEvaluationSource source;
  final String sessionTitle;
  final String contextTitle;
  final DateTime startedAt;
  final int durationSeconds;
  final int activeSeconds;
  final int overallScore;
  final SessionEvaluationBand band;
  final int? focusScore;
  final int? engagementScore;
  final int? comprehensionScore;
  final int? disciplineScore;
  final String headline;
  final String summary;

  /// Throw [FormatException] khi thiếu field bắt buộc.
  static SessionEvaluationItem fromJson(Map<String, dynamic> j) {
    final id = j['id'];
    final overall = j['overall_score'];
    final started = j['session_started_at'];
    if (id is! String ||
        id.isEmpty ||
        overall is! int ||
        overall < 0 ||
        overall > 100 ||
        started is! String) {
      throw const FormatException();
    }
    return SessionEvaluationItem(
      id: id,
      source: _source(j['source_type']),
      sessionTitle: j['session_title'] is String
          ? (j['session_title'] as String).trim()
          : '',
      contextTitle: j['context_title'] is String
          ? (j['context_title'] as String).trim()
          : '',
      startedAt: DateTime.parse(started).toLocal(),
      durationSeconds: _nonNegativeInt(j['duration_seconds']),
      activeSeconds: _nonNegativeInt(j['active_seconds']),
      overallScore: overall,
      band: _band(j['performance_band']),
      focusScore: _score(j['focus_score']),
      engagementScore: _score(j['engagement_score']),
      comprehensionScore: _score(j['comprehension_score']),
      disciplineScore: _score(j['discipline_score']),
      headline: j['headline'] is String ? (j['headline'] as String).trim() : '',
      summary: j['summary'] is String ? (j['summary'] as String).trim() : '',
    );
  }

  static SessionEvaluationItem? tryParse(Object? value) {
    if (value is! Map<String, dynamic>) return null;
    try {
      return SessionEvaluationItem.fromJson(value);
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  /// Tiêu đề hiển thị: ưu tiên tên buổi, fallback ngữ cảnh (khoá/lớp).
  String get displayTitle =>
      sessionTitle.isNotEmpty ? sessionTitle : contextTitle;

  @override
  List<Object?> get props => [
    id,
    source,
    sessionTitle,
    contextTitle,
    startedAt,
    durationSeconds,
    activeSeconds,
    overallScore,
    band,
    focusScore,
    engagementScore,
    comprehensionScore,
    disciplineScore,
    headline,
    summary,
  ];

  // Privacy: không đưa nội dung nhận xét vào Bloc logger.
  @override
  String toString() => 'SessionEvaluationItem($id, $overallScore)';
}

/// Chỉ số thô (dto.SessionEvaluationMetricsDTO) mà màn chi tiết dùng.
final class SessionEvaluationMetrics extends Equatable {
  const SessionEvaluationMetrics({
    this.rewindCount = 0,
    this.joinedLateMinutes = 0,
    this.leftEarlyMinutes = 0,
    this.chatMessagesCount = 0,
  });

  final int rewindCount;
  final int joinedLateMinutes;
  final int leftEarlyMinutes;
  final int chatMessagesCount;

  static SessionEvaluationMetrics fromJson(Object? value) {
    if (value is! Map<String, dynamic>) return const SessionEvaluationMetrics();
    return SessionEvaluationMetrics(
      rewindCount: _nonNegativeInt(value['rewind_count']),
      joinedLateMinutes: _nonNegativeInt(value['joined_late_minutes']),
      leftEarlyMinutes: _nonNegativeInt(value['left_early_minutes']),
      chatMessagesCount: _nonNegativeInt(value['chat_messages_count']),
    );
  }

  @override
  List<Object?> get props => [
    rewindCount,
    joinedLateMinutes,
    leftEarlyMinutes,
    chatMessagesCount,
  ];
}

/// GET /me/session-evaluations/:evalId (dto.SessionEvaluationDetailDTO).
final class SessionEvaluationDetail extends Equatable {
  const SessionEvaluationDetail({required this.item, required this.metrics});

  final SessionEvaluationItem item;
  final SessionEvaluationMetrics metrics;

  static SessionEvaluationDetail fromJson(Map<String, dynamic> j) =>
      SessionEvaluationDetail(
        item: SessionEvaluationItem.fromJson(j),
        metrics: SessionEvaluationMetrics.fromJson(j['metrics']),
      );

  @override
  List<Object?> get props => [item, metrics];

  @override
  String toString() => 'SessionEvaluationDetail(${item.id})';
}

/// Trang danh sách + tổng hợp (dto.SessionEvaluationListResponseDTO).
final class SessionEvaluationPage extends Equatable {
  SessionEvaluationPage({
    required List<SessionEvaluationItem> items,
    required this.total,
    required this.summaryTotal,
    this.avgOverallScore,
  }) : items = List.unmodifiable(items);

  final List<SessionEvaluationItem> items;

  /// Tổng số dòng theo filter (để phân trang).
  final int total;

  /// summary.total: tổng buổi đã đánh giá (không theo filter).
  final int summaryTotal;
  final double? avgOverallScore;

  static SessionEvaluationPage fromJson(Object? value) {
    if (value is! Map<String, dynamic> || value['items'] is! List) {
      throw const FormatException();
    }
    final summary = value['summary'];
    final avg = summary is Map<String, dynamic>
        ? summary['avg_overall_score']
        : null;
    return SessionEvaluationPage(
      items: (value['items'] as List<dynamic>)
          .map(SessionEvaluationItem.tryParse)
          .whereType<SessionEvaluationItem>()
          .toList(),
      total: _nonNegativeInt(value['total']),
      summaryTotal: summary is Map<String, dynamic>
          ? _nonNegativeInt(summary['total'])
          : 0,
      avgOverallScore: avg is num ? avg.toDouble() : null,
    );
  }

  @override
  List<Object?> get props => [
    List.of(items),
    total,
    summaryTotal,
    avgOverallScore,
  ];
}
