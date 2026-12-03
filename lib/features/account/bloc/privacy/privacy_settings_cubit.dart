import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/account/bloc/privacy/privacy_settings_state.dart';
import 'package:study/features/account/data/models/privacy_settings.dart';
import 'package:study/features/account/repository/account_repository.dart';

class PrivacySettingsCubit extends Cubit<PrivacySettingsState> {
  PrivacySettingsCubit(this._repository) : super(const PrivacySettingsState());

  final AccountRepository _repository;

  /// Bản server đã xác nhận, dùng để trả lại khi lưu lỗi
  PrivacySettings? _confirmed;
  int _version = 0;

  /// Version của lần lưu thành công mới nhất (response về lệch thứ tự)
  int _confirmedVersion = 0;

  Future<void> load() async {
    emit(const PrivacySettingsState());
    final result = await _repository.getPrivacySettings();
    if (isClosed) return;
    result.when(
      success: (settings) {
        _confirmed = settings;
        _confirmedVersion = _version;
        emit(
          state.copyWith(
            status: PrivacySettingsStatus.success,
            settings: settings,
          ),
        );
      },
      failure: (failure) => emit(
        PrivacySettingsState(
          status: PrivacySettingsStatus.failure,
          loadFailure: failure,
        ),
      ),
    );
  }

  /// Optimistic update rồi PUT; lỗi thì trả về lựa chọn cũ
  Future<void> change(PrivacyChange change) async {
    final current = state.settings;
    if (current == null) return;
    final next = change.applyTo(current);
    if (next == current) return;
    final version = ++_version;
    emit(state.copyWith(settings: next));

    final result = await _repository.updatePrivacySettings(change);
    if (isClosed) return;
    result.when(
      success: (saved) {
        // Response cũ về sau không được đè bản xác nhận mới hơn
        if (version > _confirmedVersion) {
          _confirmedVersion = version;
          _confirmed = saved;
        }
        // Bỏ response cũ khi user đã chọn tiếp
        if (version != _version) return;
        emit(state.copyWith(settings: saved, savedCount: state.savedCount + 1));
      },
      failure: (_) {
        if (version != _version) return;
        emit(
          state.copyWith(
            settings: _confirmed ?? current,
            saveFailedCount: state.saveFailedCount + 1,
          ),
        );
      },
    );
  }
}
