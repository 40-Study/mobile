import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/common/teacher_command_cubit.dart';
import 'package:study/features/teacher/data/teacher_assignment_manage_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/repository/teacher_assignment_repository.dart';

export '../common/teacher_command_cubit.dart';

typedef TeacherAssignmentDetailState =
    TeacherCommandState<TeacherAssignmentDetailData>;

/// Quản lý một bài tập: tải bài + roster/stats/gia hạn, lệnh nhắc / cho 0
/// điểm / đóng-mở / chấm lại / công bố. Lệnh nút chống bấm trùng và tải lại
/// roster sau khi thành công; lệnh chạy trong form/sheet (gia hạn, chốt điểm,
/// duyệt gia hạn, sao bài) do form tự khoá nút, xong thì màn gọi [refresh].
class TeacherAssignmentDetailCubit
    extends TeacherCommandCubit<TeacherAssignmentDetailData> {
  TeacherAssignmentDetailCubit({
    required TeacherAssignmentRepository assignments,
    required this.assignmentId,
  }) : _repo = assignments,
       super(() => assignments.assignmentDetail(assignmentId));

  final TeacherAssignmentRepository _repo;
  final String assignmentId;

  Future<ApiResult<void>?> setPublished({required bool published}) =>
      run(() => _repo.setPublished(assignmentId, published: published));

  /// Nhắc cả lớp ([studentId] null) hoặc một học viên.
  Future<ApiResult<RemindResult>?> remind({String? studentId}) => run(
    () => _repo.remind(
      assignmentId,
      studentIds: studentId == null ? null : [studentId],
    ),
  );

  Future<ApiResult<ZeroResult>?> zeroGrades() =>
      run(() => _repo.zeroGrades(assignmentId));

  Future<ApiResult<ZeroResult>?> undoZero(String studentId) =>
      run(() => _repo.undoZeroGrades(assignmentId, [studentId]));

  /// Đóng bài sớm (tên khác `close` của Cubit).
  Future<ApiResult<void>?> closeAssignment() =>
      run(() => _repo.close(assignmentId));

  Future<ApiResult<void>?> reopen() => run(() => _repo.reopen(assignmentId));

  Future<ApiResult<Map<String, dynamic>>?> regrade() =>
      run(() => _repo.regrade(assignmentId));

  // ---------- Lệnh trong form/sheet ----------

  Future<ApiResult<void>> extend(DateTime endTime) =>
      _repo.extend(assignmentId, endTime);

  /// [mode]: `accepted` | `auto_graded`; [dryRun] = chỉ xem trước.
  Future<ApiResult<FinalizeResult>> finalize(
    String mode, {
    required bool dryRun,
  }) => _repo.finalize(assignmentId, mode: mode, dryRun: dryRun);

  Future<ApiResult<void>> approveExtension(
    String requestId, {
    DateTime? until,
    String? note,
  }) => _repo.approveExtension(requestId, approvedUntil: until, note: note);

  Future<ApiResult<void>> rejectExtension(String requestId, {String? note}) =>
      _repo.rejectExtension(requestId, note: note);

  Future<ApiResult<List<TeacherClassData>>> duplicateTargets() =>
      _repo.duplicateTargets(state.data?.assignment['class_id']?.toString());

  Future<ApiResult<int>> duplicate({required String classId, String? title}) =>
      _repo.duplicate(assignmentId, classId: classId, title: title);
}
