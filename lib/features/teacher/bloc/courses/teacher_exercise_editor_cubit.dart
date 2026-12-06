import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/common/teacher_command_cubit.dart';
import 'package:study/features/teacher/repository/teacher_course_content_repository.dart';

export '../common/teacher_command_cubit.dart';

typedef TeacherExerciseEditorState = TeacherCommandState<TeacherExerciseData>;

/// Soạn bài code: tải bài + testcase, xoá testcase, xoá bài. Lưu thiết lập /
/// testcase chạy trong form, xong thì màn gọi [opened] / [refresh]. Chưa có
/// bài ([exerciseId] null) thì không tải gì.
class TeacherExerciseEditorCubit
    extends TeacherCommandCubit<TeacherExerciseData> {
  TeacherExerciseEditorCubit({
    required TeacherCourseContentRepository content,
    String? exerciseId,
  }) : this._(content, _ExerciseRef(exerciseId));

  TeacherExerciseEditorCubit._(this._repo, this._ref)
    : super(() => _repo.exercise(_ref.id!));

  final TeacherCourseContentRepository _repo;
  final _ExerciseRef _ref;

  String? get exerciseId => _ref.id;

  /// Tên bài lần tải gần nhất (hộp xác nhận xoá).
  String get title => '${state.data?.exercise['title'] ?? ''}';

  @override
  Future<void> load() => exerciseId == null ? Future.value() : super.load();

  @override
  Future<void> refresh() =>
      exerciseId == null ? Future.value() : super.refresh();

  /// Chuyển sang bài [id] (vừa tạo / vừa sửa) và tải lại.
  Future<void> opened(String id) {
    final same = id == _ref.id;
    _ref.id = id;

    return same ? refresh() : load();
  }

  /// Xoá testcase; lỗi hiện trên tab Testcase.
  Future<ApiResult<void>?> deleteTestcase(String testcaseId) {
    final id = exerciseId;
    if (id == null) return Future.value();

    return run(
      () => _repo.deleteTestcase(id, testcaseId),
      recordFailure: true,
      awaitRefresh: true,
    );
  }

  /// DELETE /exercises/:id (BE xoá mềm; màn đóng khi thành công, lỗi thì
  /// báo snackbar).
  Future<ApiResult<void>?> deleteExercise() {
    final id = exerciseId;
    if (id == null) return Future.value();

    return run(() => _repo.deleteExercise(id), reload: false);
  }
}

class _ExerciseRef {
  _ExerciseRef(this.id);
  String? id;
}
