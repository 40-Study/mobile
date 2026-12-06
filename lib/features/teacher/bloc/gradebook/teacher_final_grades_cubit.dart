import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/common/teacher_command_cubit.dart';
import 'package:study/features/teacher/repository/teacher_gradebook_repository.dart';

export '../common/teacher_command_cubit.dart';

typedef TeacherFinalGradesState = TeacherCommandState<TeacherFinalGradesData>;

/// Điểm tổng kết: tính lại / chốt (chốt = tính lại + finalize).
class TeacherFinalGradesCubit
    extends TeacherCommandCubit<TeacherFinalGradesData> {
  TeacherFinalGradesCubit({
    required TeacherGradebookRepository gradebook,
    required this.classId,
  }) : _repo = gradebook,
       super(() => gradebook.finalGrades(classId));

  final TeacherGradebookRepository _repo;
  final String classId;

  Future<ApiResult<void>?> compute({required bool finalize}) =>
      run(() => _repo.computeFinalGrades(classId, finalize: finalize));
}
