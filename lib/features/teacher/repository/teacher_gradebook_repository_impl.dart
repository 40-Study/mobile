import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/data/class_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_error_mapper.dart';
import 'package:study/features/teacher/data/tool_pagination.dart';
import 'package:study/features/teacher/repository/teacher_gradebook_repository.dart';

class TeacherGradebookRepositoryImpl implements TeacherGradebookRepository {
  TeacherGradebookRepositoryImpl(this._api);

  final TeacherApi _api;

  @override
  Future<ApiResult<TeacherGradebook>> gradebook(
    String classId, {
    bool withFinalizedAt = false,
  }) => teacherGuard(() async {
    // Ghép sĩ số lớp để học sinh chưa có điểm vẫn hiện
    final book = await teacherLoadGradebook(_api, classId);
    return TeacherGradebook(
      columns: book.columns,
      students: book.students,
      locked: book.finalized,
      finalizedAt: withFinalizedAt ? await _finalizedAt(classId) : null,
    );
  });

  // Final grades chỉ để hiện "Đã chốt"; lỗi thì bỏ qua
  Future<DateTime?> _finalizedAt(String classId) async {
    DateTime? finalized;
    try {
      for (final r in await toolPages(_api, '/classes/$classId/final-grades')) {
        final at = DateTime.tryParse('${r['finalized_at']}');
        if (at != null && (finalized == null || at.isAfter(finalized))) {
          finalized = at;
        }
      }
    } catch (_) {}

    return finalized?.toLocal();
  }

  @override
  Future<ApiResult<List<Map<String, dynamic>>>> gradeColumns(String classId) =>
      teacherGuard(
        () async =>
            teacherList(await _api.get('/classes/$classId/grade-columns')),
      );

  @override
  Future<ApiResult<void>> saveGradeColumn(
    String classId,
    Map<String, dynamic> data, {
    String? columnId,
  }) => teacherGuard(
    () => columnId == null
        ? _api.post('/classes/$classId/grade-columns', data: data)
        : _api.put('/classes/$classId/grade-columns/$columnId', data: data),
  );

  @override
  Future<ApiResult<void>> deleteGradeColumn(String classId, String columnId) =>
      teacherGuard(
        () => _api.delete('/classes/$classId/grade-columns/$columnId'),
      );

  @override
  Future<ApiResult<void>> reorderGradeColumns(
    String classId,
    List<String> columnIds,
  ) => teacherGuard(
    () => _api.put(
      '/classes/$classId/grade-columns/reorder',
      data: {'column_ids': columnIds},
    ),
  );

  @override
  Future<ApiResult<void>> insertGrades(
    String classId,
    List<Map<String, dynamic>> grades,
  ) => teacherGuard(
    () => _api.post('/classes/$classId/grades/bulk', data: {'grades': grades}),
  );

  @override
  Future<ApiResult<void>> updateGrade(String gradeId, num score) =>
      teacherGuard(() => _api.put('/grades/$gradeId', data: {'score': score}));

  @override
  Future<ApiResult<TeacherFinalGradesData>> finalGrades(String classId) =>
      teacherGuard(() async {
        final (rows, columns) = await (
          toolPages(_api, '/classes/$classId/final-grades'),
          _api.get('/classes/$classId/grade-columns'),
        ).wait;
        return TeacherFinalGradesData(rows, teacherList(columns).length);
      });

  @override
  Future<ApiResult<void>> computeFinalGrades(
    String classId, {
    required bool finalize,
  }) => teacherGuard(() async {
    final path = '/classes/$classId/final-grades';
    // Chốt luôn tính lại trước để không chốt số liệu cũ
    await _api.post('$path/calculate');
    if (finalize) await _api.post('$path/finalize');
  });

  @override
  Future<ApiResult<void>> overrideFinalGrade(
    String classId,
    String rowId,
    Map<String, dynamic> body,
  ) => teacherGuard(
    () => _api.put('/classes/$classId/final-grades/$rowId', data: body),
  );
}
