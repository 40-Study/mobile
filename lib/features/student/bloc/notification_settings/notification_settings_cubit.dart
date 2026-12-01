import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/notification_settings/notification_settings_state.dart';
import 'package:study/features/student/data/notification_settings/notification_settings_models.dart';
import 'package:study/features/student/data/notification_settings/notification_settings_repository.dart';

export 'notification_settings_state.dart';

/// Bật/tắt lạc quan; PUT tuần tự (một request một lúc), các lần bấm trong lúc
/// chờ được gộp vào request kế tiếp. Lỗi → hoàn tác về giá trị server.
class NotificationSettingsCubit extends Cubit<NotificationSettingsState> {
  NotificationSettingsCubit(this._repository)
    : super(const NotificationSettingsState());

  final NotificationSettingsRepository _repository;

  int _loadId = 0;
  bool _saving = false;

  // Giá trị server đã xác nhận gần nhất
  NotificationSettings? _confirmed;

  Future<void> load() async {
    if (state.status == NotificationSettingsStatus.loading || _saving) return;
    final id = ++_loadId;
    emit(
      state.copyWith(
        status: NotificationSettingsStatus.loading,
        clearLoadFailure: true,
      ),
    );
    final result = await _repository.fetch();
    if (isClosed || id != _loadId) return;
    result.when(
      success: (settings) {
        _confirmed = settings;
        emit(
          state.copyWith(
            status: NotificationSettingsStatus.success,
            settings: settings,
          ),
        );
      },
      failure: (failure) => emit(
        state.copyWith(
          status: NotificationSettingsStatus.failure,
          loadFailure: failure,
        ),
      ),
    );
  }

  void toggle(NotificationPushSetting setting, bool value) {
    final current = state.settings;
    if (state.status != NotificationSettingsStatus.success || current == null) {
      return;
    }
    if (current[setting] == value) return;
    emit(state.copyWith(settings: current.withValue(setting, value)));
    if (!_saving) unawaited(_flush());
  }

  Future<void> _flush() async {
    _saving = true;
    try {
      while (!isClosed) {
        final desired = state.settings!;
        final changes = desired.changesFrom(_confirmed!);
        if (changes.isEmpty) return;
        final result = await _repository.update(changes);
        if (isClosed) return;
        final failure = result.errorOrNull;
        if (failure != null) {
          // Hoàn tác mọi thay đổi chưa lưu về giá trị server
          emit(
            state.copyWith(
              settings: _confirmed,
              saveFailure: failure,
              saveFailureCount: state.saveFailureCount + 1,
            ),
          );
          return;
        }
        _confirmed = result.valueOrNull;
        // User không bấm thêm trong lúc chờ → hiển thị đúng giá trị server
        if (state.settings == desired) {
          emit(state.copyWith(settings: _confirmed));
        }
      }
    } finally {
      _saving = false;
    }
  }
}
