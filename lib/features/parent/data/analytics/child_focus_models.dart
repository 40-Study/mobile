import 'package:equatable/equatable.dart';
import 'package:study/features/parent/data/analytics/child_report_period.dart';

/// Một mốc của `GET /parent/children/:id/focus`.
class ChildFocusPoint extends Equatable {
  const ChildFocusPoint({
    required this.bucketStart,
    required this.focusScore,
    required this.studyMinutes,
  });

  /// Ngày bắt đầu mốc (giờ VN, chỉ phần ngày).
  final DateTime bucketStart;

  /// null = không có phiên có điểm trong mốc.
  final double? focusScore;
  final int studyMinutes;

  /// Parse an toàn; mốc sai định dạng → null để bỏ qua.
  static ChildFocusPoint? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final date = _parseDay(raw['bucket_start']);
    if (date == null) return null;
    final score = raw['focus_score'];
    final minutes = raw['study_minutes'];
    final focus = score is num && score.isFinite
        ? score.toDouble().clamp(0, 100).toDouble()
        : null;
    return ChildFocusPoint(
      bucketStart: date,
      focusScore: focus,
      studyMinutes: minutes is num && minutes.isFinite && minutes > 0
          ? minutes.toInt()
          : 0,
    );
  }

  // "YYYY-MM-DD" → DateTime local, tránh lệch ngày do timezone
  static DateTime? _parseDay(Object? v) {
    if (v is! String) return null;
    final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})').firstMatch(v);
    if (m == null) return null;
    final y = int.parse(m[1]!), mo = int.parse(m[2]!), d = int.parse(m[3]!);
    if (mo < 1 || mo > 12 || d < 1 || d > 31) return null;
    return DateTime(y, mo, d);
  }

  @override
  List<Object?> get props => [bucketStart, focusScore, studyMinutes];
}

/// Chuỗi tập trung + phút học của con trong một kỳ.
class ChildFocusSeries extends Equatable {
  ChildFocusSeries({
    required this.period,
    required List<ChildFocusPoint> points,
  }) : points = List.unmodifiable(points);

  final ChildReportPeriod period;
  final List<ChildFocusPoint> points;

  int get totalMinutes => points.fold(0, (sum, p) => sum + p.studyMinutes);

  /// TB điểm các mốc có điểm; null khi không mốc nào có điểm.
  double? get averageFocus {
    final scores = [
      for (final p in points)
        if (p.focusScore != null) p.focusScore!,
    ];
    if (scores.isEmpty) return null;
    return scores.reduce((a, b) => a + b) / scores.length;
  }

  bool get hasFocusScore => points.any((p) => p.focusScore != null);

  /// Không có phút học lẫn điểm → UI hiện "Chưa có dữ liệu".
  bool get isEmpty => totalMinutes == 0 && !hasFocusScore;

  @override
  List<Object?> get props => [period, points];
}
