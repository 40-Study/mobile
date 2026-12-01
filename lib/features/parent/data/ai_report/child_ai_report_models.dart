import 'package:equatable/equatable.dart';
import 'package:study/features/parent/data/analytics/child_report_period.dart';

/// Mức nguy cơ bỏ dở; [unknown] khi backend trả giá trị lạ.
enum ChildReportRisk { low, medium, high, unknown }

/// Một mục báo cáo: value số (%, điểm) hoặc null khi thiếu dữ liệu/quyền.
class ChildReportMetric extends Equatable {
  const ChildReportMetric({required this.value, required this.text});

  final double? value;
  final String text;

  static ChildReportMetric parse(Object? raw) {
    if (raw is! Map) return const ChildReportMetric(value: null, text: '');
    final v = raw['value'];
    final t = raw['text'];
    return ChildReportMetric(
      value: v is num && v.isFinite ? v.toDouble() : null,
      text: t is String ? t.trim() : '',
    );
  }

  @override
  List<Object?> get props => [value, text];
}

/// `GET /parent/children/:id/ai-report` — báo cáo rule-based, chỉ là text thuần.
class ChildAiReport extends Equatable {
  const ChildAiReport({
    required this.period,
    required this.summary,
    required this.attendance,
    required this.attitude,
    required this.focus,
    required this.progressVsGoal,
    required this.risk,
    required this.generatedAt,
    required this.source,
  });

  final ChildReportPeriod period;
  final String summary;
  final ChildReportMetric attendance;
  final ChildReportMetric attitude;
  final ChildReportMetric focus;
  final ChildReportMetric progressVsGoal;
  final ChildReportRisk risk;

  /// UTC từ backend; null khi thiếu/sai định dạng.
  final DateTime? generatedAt;
  final String source;

  static ChildAiReport parse(Map<Object?, Object?> j, ChildReportPeriod p) {
    final summary = j['summary'];
    final source = j['source'];
    final at = j['generated_at'];
    return ChildAiReport(
      period: p,
      summary: summary is String ? summary.trim() : '',
      attendance: ChildReportMetric.parse(j['attendance']),
      attitude: ChildReportMetric.parse(j['attitude']),
      focus: ChildReportMetric.parse(j['focus']),
      progressVsGoal: ChildReportMetric.parse(j['progress_vs_goal']),
      risk: switch (j['risk_level']) {
        'low' => ChildReportRisk.low,
        'medium' => ChildReportRisk.medium,
        'high' => ChildReportRisk.high,
        _ => ChildReportRisk.unknown,
      },
      generatedAt: at is String ? DateTime.tryParse(at) : null,
      source: source is String ? source.trim() : '',
    );
  }

  @override
  List<Object?> get props => [
    period,
    summary,
    attendance,
    attitude,
    focus,
    progressVsGoal,
    risk,
    generatedAt,
    source,
  ];
}
