import 'package:equatable/equatable.dart';

/// Phân loại insight học tập định kỳ trong Family Insights Inbox
enum FamilyInsightCategory {
  /// Tiến bộ vượt bậc (Xanh lá - Growth / Achievement)
  breakthrough,

  /// Cần chú ý (Vàng/Cam - Warning / Need Support)
  attention,

  /// Khen thưởng / Thói quen tự học (Xanh dương - Discipline / Habit)
  reward,
}

/// Loại chỉ số từ API insight; UI map sang nhãn l10n
enum InsightMetricKind { averageScore, attendanceRate }

/// Kỳ thống kê của insight thật (`period`)
enum FamilyInsightPeriod { week, month }

/// Dữ liệu số liệu định lượng (Quantitative Evidence)
class InsightMetric extends Equatable {
  const InsightMetric({
    required this.label,
    required this.value,
    this.delta,
    this.isPositive = true,
    this.kind,
  });

  // Text sẵn chỉ cho preview; item API dùng [kind]
  final String label;
  final String value;
  final String? delta;
  final bool isPositive;
  final InsightMetricKind? kind;

  @override
  List<Object?> get props => [label, value, delta, isPositive, kind];
}

/// Dữ liệu chuỗi ngày học tập chuyên cần (Streak)
class InsightStreakInfo extends Equatable {
  const InsightStreakInfo({
    required this.currentDays,
    required this.activeDayLabels,
  });

  final int currentDays;
  final List<String> activeDayLabels;

  @override
  List<Object?> get props => [currentDays, activeDayLabels];
}

/// Model cho một thông báo phân tích trong Family Insights Inbox
class FamilyInsightItem extends Equatable {
  const FamilyInsightItem({
    required this.id,
    required this.childId,
    required this.childName,
    required this.className,
    required this.subjectOrSkill,
    required this.category,
    required this.timeAgoText,
    required this.title,
    required this.description,
    this.highlightText,
    this.metrics = const [],
    this.teacherQuote,
    this.streakInfo,
    this.hasEncouraged = false,
    this.actionLabel,
    this.actionRoute,
    this.isRead = false,
    this.isPreview = false,
    this.period,
    this.rangeFrom,
    this.rangeTo,
  });

  final String id;
  final String childId;
  final String childName;
  final String className;
  final String subjectOrSkill;
  final FamilyInsightCategory category;
  final String timeAgoText;
  final String title;
  final String description;
  final String? highlightText;

  // Dữ liệu cho các khối đặc thù:
  final List<InsightMetric> metrics;
  final String? teacherQuote;
  final InsightStreakInfo? streakInfo;
  final bool hasEncouraged;

  // Điều hướng:
  final String? actionLabel;
  final String? actionRoute;
  final bool isRead;

  // Dữ liệu demo, UI phải gắn nhãn
  final bool isPreview;

  // Chỉ có ở insight API: UI dựng phụ đề/khoảng ngày theo locale
  final FamilyInsightPeriod? period;
  final DateTime? rangeFrom;
  final DateTime? rangeTo;

  FamilyInsightItem copyWith({bool? hasEncouraged, bool? isRead}) {
    return FamilyInsightItem(
      id: id,
      childId: childId,
      childName: childName,
      className: className,
      subjectOrSkill: subjectOrSkill,
      category: category,
      timeAgoText: timeAgoText,
      title: title,
      description: description,
      highlightText: highlightText,
      metrics: metrics,
      teacherQuote: teacherQuote,
      streakInfo: streakInfo,
      hasEncouraged: hasEncouraged ?? this.hasEncouraged,
      actionLabel: actionLabel,
      actionRoute: actionRoute,
      isRead: isRead ?? this.isRead,
      isPreview: isPreview,
      period: period,
      rangeFrom: rangeFrom,
      rangeTo: rangeTo,
    );
  }

  @override
  List<Object?> get props => [
    id,
    childId,
    childName,
    className,
    subjectOrSkill,
    category,
    timeAgoText,
    title,
    description,
    highlightText,
    metrics,
    teacherQuote,
    streakInfo,
    hasEncouraged,
    actionLabel,
    actionRoute,
    isRead,
    isPreview,
    period,
    rangeFrom,
    rangeTo,
  ];
}
