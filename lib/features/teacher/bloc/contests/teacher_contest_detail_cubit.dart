import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/common/teacher_command_cubit.dart';
import 'package:study/features/teacher/repository/teacher_contest_repository.dart';

export '../common/teacher_command_cubit.dart';

typedef TeacherContestDetailState = TeacherCommandState<Map<String, dynamic>>;

/// Chi tiết cuộc thi + lệnh gửi duyệt / xoá bản nháp (chặn bấm trùng).
class TeacherContestDetailCubit
    extends TeacherCommandCubit<Map<String, dynamic>> {
  TeacherContestDetailCubit({
    required TeacherContestRepository contests,
    required this.contestId,
  }) : _repo = contests,
       super(() => contests.contest(contestId));

  final TeacherContestRepository _repo;
  final String contestId;

  /// Gửi duyệt; thành công thì tải lại chi tiết.
  Future<ApiResult<void>?> submitReview() =>
      run(() => _repo.submitReview(contestId));

  /// Xoá bản nháp; không tải lại (màn đóng ngay khi xong).
  Future<ApiResult<void>?> delete() =>
      run(() => _repo.delete(contestId), reload: false);
}
