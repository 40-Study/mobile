import 'package:bloc/bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/teacher/bloc/schedule/teacher_submit_state.dart';
import 'package:study/features/teacher/repository/teacher_assignment_repository.dart';

export '../schedule/teacher_submit_state.dart';

/// Form tạo / sửa bài tập lập trình: chỉ giữ trạng thái gửi; trường form là
/// state cục bộ của màn.
class TeacherAssignmentEditorCubit extends Cubit<TeacherSubmitState<bool>> {
  TeacherAssignmentEditorCubit({
    required TeacherAssignmentRepository assignments,
    this.classId,
    this.assignmentId,
  }) : _repo = assignments,
       super(const TeacherSubmitState<bool>());

  final TeacherAssignmentRepository _repo;

  /// Lớp của bài mới (bắt buộc khi tạo).
  final String? classId;

  /// Bài đang sửa; null = tạo mới.
  final String? assignmentId;

  bool get editing => assignmentId != null;

  /// [data] = trường chung của form; tạo mới thì thêm lớp, loại bài và giới
  /// hạn chấm mặc định (như form cũ). Đang gửi thì bỏ qua lần bấm thứ hai.
  Future<void> save(Map<String, dynamic> data, {required String type}) async {
    if (isClosed || state.isSubmitting) return;
    emit(TeacherSubmitState.submitting<bool>());
    final id = assignmentId;
    final result = id != null
        ? await _repo.updateAssignment(id, data)
        : await _repo.createAssignment({
            ...data,
            'class_id': classId,
            'type': type,
            'time_limit': 2,
            'memory_limit': 256,
          });
    if (isClosed) return;
    emit(
      result.when(
        success: (_) => const TeacherSubmitState<bool>(
          status: TeacherSubmitStatus.success,
          result: true,
        ),
        failure: (Failure failure) => TeacherSubmitState<bool>(
          status: TeacherSubmitStatus.failure,
          failure: failure,
        ),
      ),
    );
  }
}
