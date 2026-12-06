import 'package:bloc/bloc.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/classes/teacher_class_detail_state.dart';
import 'package:study/features/teacher/bloc/common/teacher_load_state.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/repository/teacher_class_repository.dart';

export '../common/teacher_load_state.dart';
export 'teacher_class_detail_state.dart';

/// Chi tiết lớp: GET lớp + quyền ghi bài tập; giữ phòng Dạy ngay đang mở.
class TeacherClassDetailCubit extends Cubit<TeacherClassDetailState> {
  TeacherClassDetailCubit({
    required TeacherClassRepository classes,
    required this.classId,
  }) : _classes = classes,
       super(const TeacherClassDetailState());

  final TeacherClassRepository _classes;
  final String classId;
  int _seq = 0;

  /// Tải lần đầu / thử lại.
  Future<void> load() => _run(keepData: false);

  /// Tải lại, giữ nội dung đang hiện.
  Future<void> refresh() => _run(keepData: true);

  /// Dạy ngay mở được phòng [liveId].
  void liveOpened(String liveId) {
    if (isClosed) return;
    emit(state.copyWith(openLiveId: () => liveId));
  }

  /// Phòng đã đóng / vào lỗi → lần sau bấm Dạy ngay tạo/lấy lại buổi.
  void liveClosed() {
    if (isClosed) return;
    emit(state.copyWith(openLiveId: () => null));
  }

  void setJoining(bool joining) {
    if (isClosed) return;
    emit(state.copyWith(joining: joining));
  }

  Future<void> _run({required bool keepData}) async {
    if (isClosed) return;
    final seq = ++_seq;
    final keep = keepData && state.load.hasData;
    emit(
      state.copyWith(
        load: TeacherLoadState<TeacherClassData>(
          status: TeacherLoadStatus.loading,
          data: keep ? state.load.data : null,
          hasData: keep,
        ),
      ),
    );
    final result = await _fetch();
    if (isClosed || seq != _seq) return;
    emit(
      state.copyWith(
        load: result.when(
          success: (data) => TeacherLoadState<TeacherClassData>(
            status: TeacherLoadStatus.success,
            data: data,
            hasData: true,
          ),
          failure: (failure) => state.load.copyWith(
            status: TeacherLoadStatus.failure,
            failure: () => failure,
          ),
        ),
      ),
    );
  }

  Future<ApiResult<TeacherClassData>> _fetch() async {
    final result = await _classes.classDetail(classId);
    final detail = result.valueOrNull;
    if (detail == null) return result;
    // Quyền ghi bài tập cần đúng người dạy lớp, không chỉ can_manage
    final write = await _classes.assignmentWriteAccess(detail);
    final failure = write.errorOrNull;
    if (failure != null) return Result.failure(failure);
    detail.json['_assignment_write'] = write.valueOrNull;
    return Result.success(detail);
  }
}
