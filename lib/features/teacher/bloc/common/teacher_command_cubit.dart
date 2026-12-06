import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable, protected;
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/common/teacher_load_state.dart';

export 'teacher_load_state.dart';

/// Màn có dữ liệu tải ([load]) + lệnh ghi ([busy] = đang chạy một lệnh).
/// [failure]/[failedCommand]: lỗi lệnh gần nhất, chỉ ghi khi lệnh chạy với
/// `recordFailure: true` (màn hiện lỗi ngay trên danh sách).
@immutable
class TeacherCommandState<T> extends Equatable {
  const TeacherCommandState({
    this.load = const TeacherLoadState(),
    this.busy = false,
    this.failure,
    this.failedCommand,
  });

  final TeacherLoadState<T> load;
  final bool busy;
  final Failure? failure;

  /// Nhãn lệnh bị lỗi (vd enum của màn) để chọn câu báo.
  final Object? failedCommand;

  T? get data => load.data;

  TeacherCommandState<T> copyWith({
    TeacherLoadState<T>? load,
    bool? busy,
    (Failure, Object?)? Function()? failure,
  }) {
    final next = failure?.call();

    return TeacherCommandState<T>(
      load: load ?? this.load,
      busy: busy ?? this.busy,
      failure: failure == null ? this.failure : next?.$1,
      failedCommand: failure == null ? failedCommand : next?.$2,
    );
  }

  @override
  List<Object?> get props => [load, busy, failure, failedCommand];
}

/// Cubit tải + chạy lệnh ghi dùng chung: [run] chống bấm trùng và tải lại
/// (giữ dữ liệu đang hiện) sau khi lệnh thành công.
class TeacherCommandCubit<T> extends Cubit<TeacherCommandState<T>> {
  TeacherCommandCubit(this._fetch) : super(TeacherCommandState<T>());

  final Future<ApiResult<T>> Function() _fetch;
  int _seq = 0;

  /// Tải lần đầu / tải lại từ đầu (hiện loading toàn màn).
  Future<void> load() => _load(keepData: false);

  /// Tải lại, giữ dữ liệu đang hiển thị.
  Future<void> refresh() => _load(keepData: true);

  Future<void> _load({required bool keepData}) async {
    if (isClosed) return;
    final seq = ++_seq;
    // Tải lại thì bỏ lỗi lệnh cũ
    emit(
      state.copyWith(
        load: state.load.loading(keepData: keepData),
        failure: () => null,
      ),
    );
    final result = await _fetch();
    // Bỏ response cũ khi đã có request mới hơn
    if (isClosed || seq != _seq) return;
    emit(state.copyWith(load: state.load.loaded(result)));
  }

  /// Chạy một lệnh ghi; đang có lệnh khác thì bỏ qua (trả null).
  /// Thành công (hoặc [refreshOnFailure]) thì tải lại để đồng bộ dữ liệu
  /// ([reload] = false: không tải lại; [awaitRefresh]: chờ tải lại xong).
  /// [recordFailure]: xoá lỗi cũ khi bắt đầu, ghi lỗi (kèm [command]) khi
  /// lệnh lỗi.
  @protected
  Future<ApiResult<R>?> run<R>(
    Future<ApiResult<R>> Function() action, {
    bool refreshOnFailure = false,
    bool reload = true,
    bool awaitRefresh = false,
    bool recordFailure = false,
    Object? command,
  }) async {
    if (isClosed || state.busy) return null;
    emit(
      recordFailure
          ? state.copyWith(busy: true, failure: () => null)
          : state.copyWith(busy: true),
    );
    final ApiResult<R> result;
    try {
      result = await action();
    } catch (_) {
      // Lệnh ném lỗi (không theo hợp đồng ApiResult): vẫn mở khoá rồi ném
      // lại để caller xử lý — không kẹt [busy].
      if (!isClosed) emit(state.copyWith(busy: false));
      rethrow;
    }
    if (isClosed) return result;
    final failure = result.errorOrNull;
    emit(
      recordFailure
          ? state.copyWith(
              busy: false,
              failure: () => failure == null ? null : (failure, command),
            )
          : state.copyWith(busy: false),
    );
    if (reload && (result.isSuccess || refreshOnFailure)) {
      final refreshing = refresh();
      if (awaitRefresh) {
        await refreshing;
      } else {
        unawaited(refreshing);
      }
    }

    return result;
  }
}
