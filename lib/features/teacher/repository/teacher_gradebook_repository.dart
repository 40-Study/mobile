import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/data/class_api.dart';

/// Sổ điểm đủ sĩ số của lớp.
class TeacherGradebook {
  const TeacherGradebook({
    required this.columns,
    required this.students,
    this.locked = false,
    this.finalizedAt,
  });
  final List<Map<String, dynamic>> columns;
  final List<Map<String, dynamic>> students;

  /// BE is_finalized: khoá sửa điểm + cột (409 GRADES_FINALIZED).
  final bool locked;

  /// Lần chốt mới nhất (giờ máy); chỉ có khi tải kèm tổng kết.
  final DateTime? finalizedAt;

  /// Cột ảo (điểm chưa gắn cột) không được BE tính khi chốt.
  bool get hasRealColumns => columns.any((c) => c['orphan'] != true);

  int get incompleteColumns => teacherIncompleteColumns(students, columns);
}

/// Điểm tổng kết + số cột điểm (0 cột thì không có gì để tính).
class TeacherFinalGradesData {
  const TeacherFinalGradesData(this.rows, this.columnCount);
  final List<Map<String, dynamic>> rows;
  final int columnCount;

  /// Lần chốt mới nhất theo `finalized_at` của các dòng; null = chưa chốt.
  DateTime? get finalizedAt => rows
      .map((r) => DateTime.tryParse('${r['finalized_at']}'))
      .nonNulls
      .fold<DateTime?>(null, (a, b) => a == null || b.isAfter(a) ? b : a);
}

/// Sổ điểm lớp: cột điểm, nhập điểm, tổng kết/chốt (bọc `class_api.dart`).
abstract class TeacherGradebookRepository {
  /// GET grades + sĩ số lớp; [withFinalizedAt] tải thêm tổng kết để biết
  /// lúc chốt (lỗi phần này thì bỏ qua).
  Future<ApiResult<TeacherGradebook>> gradebook(
    String classId, {
    bool withFinalizedAt = false,
  });

  /// GET /classes/:id/grade-columns.
  Future<ApiResult<List<Map<String, dynamic>>>> gradeColumns(String classId);

  /// POST (tạo, [columnId] null) hoặc PUT một cột điểm.
  Future<ApiResult<void>> saveGradeColumn(
    String classId,
    Map<String, dynamic> data, {
    String? columnId,
  });

  Future<ApiResult<void>> deleteGradeColumn(String classId, String columnId);

  /// PUT grade-columns/reorder theo thứ tự [columnIds].
  Future<ApiResult<void>> reorderGradeColumns(
    String classId,
    List<String> columnIds,
  );

  /// POST /classes/:id/grades/bulk (điểm mới).
  Future<ApiResult<void>> insertGrades(
    String classId,
    List<Map<String, dynamic>> grades,
  );

  /// PUT /grades/:id {score}.
  Future<ApiResult<void>> updateGrade(String gradeId, num score);

  /// Tổng kết (đủ mọi trang) + số cột điểm.
  Future<ApiResult<TeacherFinalGradesData>> finalGrades(String classId);

  /// Tính lại tổng kết; [finalize] thì chốt luôn sau khi tính (không chốt
  /// số liệu cũ). Chốt xong BE khoá sửa điểm/cột.
  Future<ApiResult<void>> computeFinalGrades(
    String classId, {
    required bool finalize,
  });

  /// PUT điểm chữ/GPA/ghi chú sửa tay của một dòng tổng kết.
  Future<ApiResult<void>> overrideFinalGrade(
    String classId,
    String rowId,
    Map<String, dynamic> body,
  );
}
