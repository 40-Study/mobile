import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

/// Cột `push_*` điều khiển thông báo realtime trong app; `email_*` chưa có
/// nơi gửi nên app không dùng.
enum NotificationPushSetting {
  courseUpdates('push_course_updates'),
  quizReminders('push_quiz_reminders'),
  promotions('push_promotions'),
  achievements('push_achievements'),
  streakReminders('push_streak_reminders'),
  // Phụ huynh: con mất tập trung khi học video (child_distracted)
  childFocusAlerts('push_child_focus_alerts');

  const NotificationPushSetting(this.apiKey);

  final String apiKey;
}

@immutable
class NotificationSettings extends Equatable {
  NotificationSettings(Map<NotificationPushSetting, bool> values)
    : assert(values.length == NotificationPushSetting.values.length),
      _values = Map.unmodifiable(values);

  final Map<NotificationPushSetting, bool> _values;

  bool operator [](NotificationPushSetting setting) => _values[setting]!;

  NotificationSettings withValue(NotificationPushSetting setting, bool value) =>
      NotificationSettings({..._values, setting: value});

  /// Field khác so với [base] — dùng làm body PUT partial.
  Map<NotificationPushSetting, bool> changesFrom(NotificationSettings base) => {
    for (final s in NotificationPushSetting.values)
      if (this[s] != base[s]) s: this[s],
  };

  /// Thiếu field hoặc sai kiểu → null (không tự đoán mặc định).
  static NotificationSettings? tryParse(Object? json) {
    if (json is! Map) return null;
    final values = <NotificationPushSetting, bool>{};
    for (final s in NotificationPushSetting.values) {
      final raw = json[s.apiKey];
      if (raw is! bool) return null;
      values[s] = raw;
    }
    return NotificationSettings(values);
  }

  @override
  List<Object?> get props => [
    for (final s in NotificationPushSetting.values) _values[s],
  ];
}
