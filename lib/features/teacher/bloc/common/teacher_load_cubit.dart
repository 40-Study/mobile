import 'package:bloc/bloc.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/common/teacher_load_state.dart';

export 'teacher_load_state.dart';

/// Cubit tải dữ liệu dùng chung cho màn giáo viên: [load] (xoá dữ liệu cũ)
/// và [refresh] (giữ dữ liệu cũ). Response cũ bị bỏ khi đã có lần tải mới hơn.
class TeacherLoadCubit<T> extends Cubit<TeacherLoadState<T>> {
  TeacherLoadCubit(this._fetch) : super(TeacherLoadState<T>());

  final Future<ApiResult<T>> Function() _fetch;
  int _seq = 0;

  /// Tải lần đầu hoặc tải lại từ đầu (hiện loading toàn màn).
  Future<void> load() => _run(keepData: false);

  /// Tải lại, giữ dữ liệu đang hiển thị.
  Future<void> refresh() => _run(keepData: true);

  Future<void> _run({required bool keepData}) async {
    if (isClosed) return;
    final seq = ++_seq;
    final keep = keepData && state.hasData;
    emit(
      TeacherLoadState<T>(
        status: TeacherLoadStatus.loading,
        data: keep ? state.data : null,
        hasData: keep,
      ),
    );
    final result = await _fetch();
    // Bỏ response cũ khi đã có request mới hơn
    if (isClosed || seq != _seq) return;
    result.when(
      success: (data) => emit(
        TeacherLoadState<T>(
          status: TeacherLoadStatus.success,
          data: data,
          hasData: true,
        ),
      ),
      failure: (failure) => emit(
        state.copyWith(
          status: TeacherLoadStatus.failure,
          failure: () => failure,
        ),
      ),
    );
  }
}
