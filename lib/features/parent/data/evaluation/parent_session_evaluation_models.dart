import 'package:equatable/equatable.dart';

/// `risk_level` của phiếu đánh giá (backend: low | medium | high).
enum ParentEvalRisk {
  low,
  medium,
  high,
  unknown;

  static ParentEvalRisk parse(Object? raw) => switch (raw) {
    'low' => ParentEvalRisk.low,
    'medium' => ParentEvalRisk.medium,
    'high' => ParentEvalRisk.high,
    _ => ParentEvalRisk.unknown,
  };
}

/// `source_type`: video (bài học video) | live (buổi livestream).
enum ParentEvalSource {
  video,
  live,
  unknown;

  static ParentEvalSource parse(Object? raw) => switch (raw) {
    'video' => ParentEvalSource.video,
    'live' => ParentEvalSource.live,
    _ => ParentEvalSource.unknown,
  };
}

String? _text(Object? raw) {
  if (raw is! String) return null;
  final v = raw.trim();
  return v.isEmpty ? null : v;
}

int? _int(Object? raw) => raw is num && raw.isFinite ? raw.toInt() : null;

// Điểm 0..100; ngoài khoảng → null để UI không vẽ sai
int? _score(Object? raw) {
  final v = _int(raw);
  return v == null || v < 0 || v > 100 ? null : v;
}

DateTime? _date(Object? raw) =>
    raw is String && raw.isNotEmpty ? DateTime.tryParse(raw)?.toLocal() : null;

List<String> _strings(Object? raw) =>
    raw is List ? [for (final e in raw) ?_text(e)] : const <String>[];

/// Một phiếu đánh giá buổi học của con (`SessionEvaluationItemDTO`).
class ParentSessionEvaluation extends Equatable {
  const ParentSessionEvaluation({
    required this.id,
    required this.source,
    required this.sourceSessionId,
    required this.sessionTitle,
    required this.overallScore,
    required this.risk,
    required this.sessionEndedAt,
    this.contextTitle,
    this.studentName,
    this.sessionStartedAt,
    this.durationSeconds = 0,
    this.activeSeconds = 0,
    this.focusScore,
    this.engagementScore,
    this.comprehensionScore,
    this.disciplineScore,
    this.performanceBand,
    this.headline,
    this.summary,
    this.parentViewedAt,
    this.parentNote,
    this.parentNoteAt,
    this.gradesHidden = false,
  });

  /// null khi thiếu id/ngày → bỏ dòng hỏng thay vì vỡ cả list
  static ParentSessionEvaluation? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = _text(raw['id']);
    final ended = _date(raw['session_ended_at']) ?? _date(raw['created_at']);
    final overall = _score(raw['overall_score']);
    if (id == null || ended == null || overall == null) return null;
    return ParentSessionEvaluation(
      id: id,
      source: ParentEvalSource.parse(raw['source_type']),
      sourceSessionId: _text(raw['source_session_id']) ?? '',
      sessionTitle: _text(raw['session_title']) ?? '',
      contextTitle: _text(raw['context_title']),
      studentName: _text(raw['student_name']),
      sessionStartedAt: _date(raw['session_started_at']),
      sessionEndedAt: ended,
      durationSeconds: _int(raw['duration_seconds']) ?? 0,
      activeSeconds: _int(raw['active_seconds']) ?? 0,
      overallScore: overall,
      focusScore: _score(raw['focus_score']),
      engagementScore: _score(raw['engagement_score']),
      comprehensionScore: _score(raw['comprehension_score']),
      disciplineScore: _score(raw['discipline_score']),
      performanceBand: _text(raw['performance_band']),
      risk: ParentEvalRisk.parse(raw['risk_level']),
      headline: _text(raw['headline']),
      summary: _text(raw['summary']),
      parentViewedAt: _date(raw['parent_viewed_at']),
      parentNote: _text(raw['parent_note']),
      parentNoteAt: _date(raw['parent_note_at']),
      gradesHidden: raw['grades_hidden'] == true,
    );
  }

  final String id;
  final ParentEvalSource source;

  /// Id phiên video / buổi live — khớp với danh sách buổi live.
  final String sourceSessionId;
  final String sessionTitle;
  final String? contextTitle;
  final String? studentName;
  final DateTime? sessionStartedAt;
  final DateTime sessionEndedAt;
  final int durationSeconds;
  final int activeSeconds;
  final int overallScore;
  final int? focusScore;
  final int? engagementScore;
  final int? comprehensionScore;
  final int? disciplineScore;
  final String? performanceBand;
  final ParentEvalRisk risk;
  final String? headline;
  final String? summary;
  final DateTime? parentViewedAt;
  final String? parentNote;
  final DateTime? parentNoteAt;

  /// Con tắt quyền xem điểm: điểm hiểu bài đã bị lược bỏ.
  final bool gradesHidden;

  bool get isUnread => parentViewedAt == null;

  ParentSessionEvaluation markedViewed(DateTime at) => ParentSessionEvaluation(
    id: id,
    source: source,
    sourceSessionId: sourceSessionId,
    sessionTitle: sessionTitle,
    contextTitle: contextTitle,
    studentName: studentName,
    sessionStartedAt: sessionStartedAt,
    sessionEndedAt: sessionEndedAt,
    durationSeconds: durationSeconds,
    activeSeconds: activeSeconds,
    overallScore: overallScore,
    focusScore: focusScore,
    engagementScore: engagementScore,
    comprehensionScore: comprehensionScore,
    disciplineScore: disciplineScore,
    performanceBand: performanceBand,
    risk: risk,
    headline: headline,
    summary: summary,
    parentViewedAt: parentViewedAt ?? at,
    parentNote: parentNote,
    parentNoteAt: parentNoteAt,
    gradesHidden: gradesHidden,
  );

  @override
  List<Object?> get props => [
    id,
    source,
    sourceSessionId,
    sessionTitle,
    contextTitle,
    studentName,
    sessionStartedAt,
    sessionEndedAt,
    durationSeconds,
    activeSeconds,
    overallScore,
    focusScore,
    engagementScore,
    comprehensionScore,
    disciplineScore,
    performanceBand,
    risk,
    headline,
    summary,
    parentViewedAt,
    parentNote,
    parentNoteAt,
    gradesHidden,
  ];
}

/// Chỉ số hành vi (`SessionEvaluationMetricsDTO`), chỉ giữ phần UI dùng.
class ParentEvalMetrics extends Equatable {
  const ParentEvalMetrics({
    this.joinedLateMinutes = 0,
    this.leftEarlyMinutes = 0,
    this.chatMessagesCount = 0,
    this.rewindCount = 0,
    this.forwardSeeks = 0,
    this.pauseCount = 0,
    this.tabSwitches = 0,
  });

  factory ParentEvalMetrics.fromJson(Object? raw) {
    if (raw is! Map) return const ParentEvalMetrics();
    int n(String key) => (_int(raw[key]) ?? 0).clamp(0, 1 << 30);
    return ParentEvalMetrics(
      joinedLateMinutes: n('joined_late_minutes'),
      leftEarlyMinutes: n('left_early_minutes'),
      chatMessagesCount: n('chat_messages_count'),
      rewindCount: n('rewind_count'),
      forwardSeeks: n('forward_seeks'),
      pauseCount: n('pause_count'),
      tabSwitches: n('tab_switches'),
    );
  }

  final int joinedLateMinutes;
  final int leftEarlyMinutes;
  final int chatMessagesCount;
  final int rewindCount;
  final int forwardSeeks;
  final int pauseCount;
  final int tabSwitches;

  @override
  List<Object?> get props => [
    joinedLateMinutes,
    leftEarlyMinutes,
    chatMessagesCount,
    rewindCount,
    forwardSeeks,
    pauseCount,
    tabSwitches,
  ];
}

/// Chi tiết phiếu: item + chỉ số + nhận xét AI (`SessionEvaluationDetailDTO`).
class ParentSessionEvaluationDetail extends Equatable {
  const ParentSessionEvaluationDetail({
    required this.evaluation,
    this.metrics = const ParentEvalMetrics(),
    this.strengths = const [],
    this.areasToImprove = const [],
    this.parentActionItems = const [],
  });

  static ParentSessionEvaluationDetail? tryParse(Object? raw) {
    final item = ParentSessionEvaluation.tryParse(raw);
    if (item == null || raw is! Map) return null;
    final ai = raw['ai_analysis'];
    final analysis = ai is Map ? ai : const <Object?, Object?>{};
    return ParentSessionEvaluationDetail(
      evaluation: item,
      metrics: ParentEvalMetrics.fromJson(raw['metrics']),
      strengths: _strings(analysis['strengths']),
      areasToImprove: _strings(analysis['areas_to_improve']),
      parentActionItems: _strings(analysis['parent_action_items']),
    );
  }

  final ParentSessionEvaluation evaluation;
  final ParentEvalMetrics metrics;
  final List<String> strengths;
  final List<String> areasToImprove;
  final List<String> parentActionItems;

  @override
  List<Object?> get props => [
    evaluation,
    metrics,
    strengths,
    areasToImprove,
    parentActionItems,
  ];
}

/// Tổng hợp toàn bộ phiếu của con (`SessionEvaluationSummaryDTO`).
class ParentEvalSummary extends Equatable {
  const ParentEvalSummary({
    this.total = 0,
    this.avgOverallScore,
    this.needsAttentionCount = 0,
    this.unreadCount = 0,
  });

  factory ParentEvalSummary.fromJson(Object? raw) {
    if (raw is! Map) return const ParentEvalSummary();
    final avg = raw['avg_overall_score'];
    return ParentEvalSummary(
      total: _int(raw['total']) ?? 0,
      avgOverallScore: avg is num && avg.isFinite ? avg.toDouble() : null,
      needsAttentionCount: _int(raw['needs_attention_count']) ?? 0,
      unreadCount: _int(raw['unread_count']) ?? 0,
    );
  }

  final int total;
  final double? avgOverallScore;

  /// band needs_attention hoặc risk high.
  final int needsAttentionCount;
  final int unreadCount;

  @override
  List<Object?> get props => [
    total,
    avgOverallScore,
    needsAttentionCount,
    unreadCount,
  ];
}

/// Một trang `GET /parent/children/:id/session-evaluations`.
class ParentEvalPage extends Equatable {
  const ParentEvalPage({
    required this.items,
    required this.summary,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  /// Sai shape (thiếu `items`) → FormatException
  factory ParentEvalPage.fromJson(Object? raw) {
    if (raw is! Map || raw['items'] is! List) {
      throw const FormatException('session-evaluations shape');
    }
    final items = [
      for (final e in raw['items'] as List)
        ?ParentSessionEvaluation.tryParse(e),
    ];
    return ParentEvalPage(
      items: List.unmodifiable(items),
      summary: ParentEvalSummary.fromJson(raw['summary']),
      total: _int(raw['total']) ?? items.length,
      page: _int(raw['page']) ?? 1,
      pageSize: _int(raw['page_size']) ?? items.length,
    );
  }

  final List<ParentSessionEvaluation> items;
  final ParentEvalSummary summary;
  final int total;
  final int page;
  final int pageSize;

  bool get hasMore => page * pageSize < total;

  @override
  List<Object?> get props => [items, summary, total, page, pageSize];
}
