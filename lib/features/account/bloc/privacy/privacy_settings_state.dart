import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/account/data/models/privacy_settings.dart';

enum PrivacySettingsStatus { loading, success, failure }

@immutable
class PrivacySettingsState extends Equatable {
  const PrivacySettingsState({
    this.status = PrivacySettingsStatus.loading,
    this.settings,
    this.loadFailure,
    this.savedCount = 0,
    this.saveFailedCount = 0,
  });

  final PrivacySettingsStatus status;
  final PrivacySettings? settings;
  final Failure? loadFailure;

  /// Tăng mỗi lần lưu xong / lưu lỗi → listener hiện toast một lần
  final int savedCount;
  final int saveFailedCount;

  PrivacySettingsState copyWith({
    PrivacySettingsStatus? status,
    PrivacySettings? settings,
    Failure? loadFailure,
    int? savedCount,
    int? saveFailedCount,
  }) => PrivacySettingsState(
    status: status ?? this.status,
    settings: settings ?? this.settings,
    loadFailure: loadFailure ?? this.loadFailure,
    savedCount: savedCount ?? this.savedCount,
    saveFailedCount: saveFailedCount ?? this.saveFailedCount,
  );

  @override
  List<Object?> get props => [
    status,
    settings,
    loadFailure,
    savedCount,
    saveFailedCount,
  ];
}
