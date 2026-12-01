import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/notification_settings/notification_settings_models.dart';

enum NotificationSettingsStatus { initial, loading, success, failure }

@immutable
class NotificationSettingsState extends Equatable {
  const NotificationSettingsState({
    this.status = NotificationSettingsStatus.initial,
    this.settings,
    this.loadFailure,
    this.saveFailure,
    this.saveFailureCount = 0,
  });

  final NotificationSettingsStatus status;

  /// Giá trị đang hiển thị (gồm cả thay đổi lạc quan chưa lưu xong).
  final NotificationSettings? settings;
  final Failure? loadFailure;

  /// Lỗi lưu gần nhất; [saveFailureCount] tăng mỗi lần để UI báo snackbar.
  final Failure? saveFailure;
  final int saveFailureCount;

  NotificationSettingsState copyWith({
    NotificationSettingsStatus? status,
    NotificationSettings? settings,
    Failure? loadFailure,
    bool clearLoadFailure = false,
    Failure? saveFailure,
    int? saveFailureCount,
  }) => NotificationSettingsState(
    status: status ?? this.status,
    settings: settings ?? this.settings,
    loadFailure: clearLoadFailure ? null : loadFailure ?? this.loadFailure,
    saveFailure: saveFailure ?? this.saveFailure,
    saveFailureCount: saveFailureCount ?? this.saveFailureCount,
  );

  @override
  List<Object?> get props => [
    status,
    settings,
    loadFailure,
    saveFailure,
    saveFailureCount,
  ];
}
