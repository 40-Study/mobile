import 'package:equatable/equatable.dart';

/// Mức nhắc học theo số ngày nghỉ: gentle 1–2 ngày, strong từ 3 ngày.
enum LearningReminderStage { none, gentle, strong }

/// Một ô trong dải 7 ngày (dto.LearningDayDTO), [date] là ngày giờ VN.
final class LearningDay extends Equatable {
  const LearningDay({required this.date, required this.active});

  final DateTime date;
  final bool active;

  @override
  List<Object?> get props => [date, active];
}

/// GET /student/learning-streak (dto.LearningStreakDTO), đọc thẳng từ hoạt
/// động học nên khác chuỗi gamification và không có đóng băng.
final class LearningStreak extends Equatable {
  const LearningStreak({
    required this.current,
    required this.longest,
    required this.inactiveDays,
    required this.activeToday,
    required this.atRisk,
    required this.reminderStage,
    required this.last7Days,
    required this.activities,
  });

  final int current;
  final int longest;

  /// null khi chưa từng học.
  final int? inactiveDays;
  final bool activeToday;

  /// Chuỗi còn nhưng hôm nay chưa học.
  final bool atRisk;
  final LearningReminderStage reminderStage;
  final List<LearningDay> last7Days;

  /// Nhãn hoạt động được tính là "học" (lesson_progress, submission...).
  final List<String> activities;

  static LearningStreak fromJson(Object? value) {
    if (value is! Map<String, dynamic>) throw const FormatException();
    final inactive = value['inactive_days'];
    return LearningStreak(
      current: _count(value['current_streak']),
      longest: _count(value['longest_streak']),
      inactiveDays: inactive == null ? null : _count(inactive),
      activeToday: value['active_today'] as bool,
      atRisk: value['at_risk'] as bool,
      reminderStage: switch (value['reminder_stage']) {
        'gentle' => LearningReminderStage.gentle,
        'strong' => LearningReminderStage.strong,
        _ => LearningReminderStage.none,
      },
      last7Days: [
        for (final day in (value['last_7_days'] as List?) ?? const [])
          LearningDay(
            date: DateTime.parse(
              (day as Map<String, dynamic>)['date'] as String,
            ),
            active: day['active'] as bool,
          ),
      ],
      activities: [
        for (final item in (value['activities'] as List?) ?? const [])
          item as String,
      ],
    );
  }

  static int _count(Object? value) =>
      value is int && value >= 0 ? value : throw const FormatException();

  @override
  List<Object?> get props => [
    current,
    longest,
    inactiveDays,
    activeToday,
    atRisk,
    reminderStage,
    last7Days,
    activities,
  ];
}
