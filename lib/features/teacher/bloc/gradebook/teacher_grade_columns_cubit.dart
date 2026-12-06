import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/common/teacher_command_cubit.dart';
import 'package:study/features/teacher/repository/teacher_gradebook_repository.dart';

export '../common/teacher_command_cubit.dart';

typedef TeacherGradeColumnsState =
    TeacherCommandState<List<Map<String, dynamic>>>;

/// Quản lý cột điểm: xoá, đổi thứ tự (thêm/sửa qua form riêng).
class TeacherGradeColumnsCubit
    extends TeacherCommandCubit<List<Map<String, dynamic>>> {
  TeacherGradeColumnsCubit({
    required TeacherGradebookRepository gradebook,
    required this.classId,
  }) : _repo = gradebook,
       super(() => gradebook.gradeColumns(classId));

  final TeacherGradebookRepository _repo;
  final String classId;

  Future<ApiResult<void>?> delete(Map<String, dynamic> column) =>
      run(() => _repo.deleteGradeColumn(classId, '${column['id']}'));

  /// Đổi chỗ cột [index] với cột trên ([up]) / dưới; ra ngoài danh sách thì
  /// bỏ qua (null).
  Future<ApiResult<void>?> move(int index, {required bool up}) async {
    final columns = state.data ?? const <Map<String, dynamic>>[];
    final target = up ? index - 1 : index + 1;
    if (index < 0 || index >= columns.length) return null;
    if (target < 0 || target >= columns.length) return null;
    final ids = columns.map((c) => '${c['id']}').toList();
    ids[index] = ids[target];
    ids[target] = '${columns[index]['id']}';

    return run(() => _repo.reorderGradeColumns(classId, ids));
  }
}
