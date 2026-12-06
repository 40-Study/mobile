import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/common/teacher_load_state.dart';

export 'teacher_load_state.dart';

/// Danh sách phân trang phía BE: trang hiện tại + trạng thái tải trang đó.
@immutable
class TeacherPagedState<T> extends Equatable {
  const TeacherPagedState({
    this.page = 1,
    this.load = const TeacherLoadState(),
  });

  final int page;
  final TeacherLoadState<T> load;

  TeacherPagedState<T> copyWith({int? page, TeacherLoadState<T>? load}) =>
      TeacherPagedState<T>(page: page ?? this.page, load: load ?? this.load);

  @override
  List<Object?> get props => [page, load];
}

/// Tải từng trang qua [_fetch]; đổi trang/tải lại giữ dữ liệu đang hiện
/// (thanh tiến độ trên nội dung). Response của trang cũ về muộn bị bỏ.
class TeacherPagedCubit<T> extends Cubit<TeacherPagedState<T>> {
  TeacherPagedCubit(this._fetch) : super(TeacherPagedState<T>());

  final Future<ApiResult<T>> Function(int page) _fetch;
  int _seq = 0;

  /// Tải trang hiện tại từ đầu (hiện loading toàn màn).
  Future<void> load() => _run(keepData: false);

  /// Tải lại trang hiện tại, giữ dữ liệu đang hiện.
  Future<void> refresh() => _run(keepData: true);

  /// Sang trang [page] (≥ 1).
  Future<void> goTo(int page) async {
    if (isClosed || page < 1 || page == state.page) return;
    emit(state.copyWith(page: page));
    await _run(keepData: true);
  }

  Future<void> _run({required bool keepData}) async {
    if (isClosed) return;
    final seq = ++_seq;
    emit(state.copyWith(load: state.load.loading(keepData: keepData)));
    final result = await _fetch(state.page);
    // Bỏ response cũ khi đã có request mới hơn
    if (isClosed || seq != _seq) return;
    emit(state.copyWith(load: state.load.loaded(result)));
  }
}
