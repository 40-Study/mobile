import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/common/teacher_command_cubit.dart';
import 'package:study/features/teacher/repository/teacher_gradebook_repository.dart';

export '../common/teacher_command_cubit.dart';

typedef TeacherGradebookState = TeacherCommandState<TeacherGradebook>;

/// Sổ điểm lớp (kèm lúc chốt) + lệnh chốt sổ (tính lại rồi finalize).
class TeacherGradebookCubit extends TeacherCommandCubit<TeacherGradebook> {
  TeacherGradebookCubit({
    required TeacherGradebookRepository gradebook,
    required this.classId,
  }) : _repo = gradebook,
       super(() => gradebook.gradebook(classId, withFinalizedAt: true));

  final TeacherGradebookRepository _repo;
  final String classId;

  /// Sổ đã khoá (BE is_finalized): mọi màn con chỉ đọc.
  bool get locked => state.data?.locked ?? false;

  /// Chốt = calculate rồi finalize; sau đó BE khoá sửa (GRADES_FINALIZED).
  /// Sổ chưa có cột thật thì BE không tính được → bỏ qua.
  Future<ApiResult<void>?> finalize() async {
    if (!(state.data?.hasRealColumns ?? false)) return null;

    return run(() => _repo.computeFinalGrades(classId, finalize: true));
  }
}
