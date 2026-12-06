import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/features/teacher/bloc/common/teacher_load_state.dart';
import 'package:study/features/teacher/repository/teacher_account_repository.dart';

export '../common/teacher_load_state.dart';

@immutable
class TeacherApplicantState extends Equatable {
  const TeacherApplicantState({
    this.load = const TeacherLoadState(),
    this.busy = false,
    this.error,
  });

  /// Hồ sơ ứng tuyển; `{}` = chưa nộp.
  final TeacherLoadState<Map<String, dynamic>> load;
  final bool busy;

  /// Lỗi lệnh gần nhất: `Failure` (nộp lại) hoặc exception (đổi vai trò).
  final Object? error;

  TeacherApplicantState copyWith({
    TeacherLoadState<Map<String, dynamic>>? load,
    bool? busy,
    Object? Function()? error,
  }) => TeacherApplicantState(
    load: load ?? this.load,
    busy: busy ?? this.busy,
    error: error == null ? this.error : error(),
  );

  @override
  List<Object?> get props => [load, busy, error];
}

/// Màn ứng viên giáo viên: trạng thái hồ sơ, nộp lại, bắt đầu dạy.
class TeacherApplicantCubit extends Cubit<TeacherApplicantState> {
  TeacherApplicantCubit({required TeacherAccountRepository account})
    : _repo = account,
      super(const TeacherApplicantState());

  final TeacherAccountRepository _repo;
  int _seq = 0;

  /// Tải lại từ đầu (như mở lại màn).
  Future<void> load() async {
    if (isClosed) return;
    final seq = ++_seq;
    emit(state.copyWith(load: state.load.loading(keepData: false)));
    final result = await _repo.application();
    if (isClosed || seq != _seq) return;
    emit(state.copyWith(load: state.load.loaded(result)));
  }

  /// Nộp lại hồ sơ bị từ chối; thành công thì tải lại.
  Future<void> resubmit() async {
    if (isClosed || state.busy) return;
    emit(state.copyWith(busy: true, error: () => null));
    final result = await _repo.resubmitApplication();
    if (isClosed) return;
    final failure = result.errorOrNull;
    emit(state.copyWith(busy: false, error: () => failure));
    if (failure == null) await load();
  }

  /// Chạy lệnh ngoài repository (đổi sang vai trò giáo viên qua auth);
  /// lỗi ném ra được ghi vào [TeacherApplicantState.error].
  Future<void> runExternal(Future<void> Function() action) async {
    if (isClosed || state.busy) return;
    emit(state.copyWith(busy: true, error: () => null));
    Object? error;
    try {
      await action();
    } catch (e) {
      error = e;
    }
    if (isClosed) return;
    emit(state.copyWith(busy: false, error: () => error));
  }
}
