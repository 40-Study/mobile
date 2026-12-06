import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/common/teacher_command_cubit.dart';
import 'package:study/features/teacher/repository/teacher_course_content_repository.dart';

export '../common/teacher_command_cubit.dart';

/// Lệnh quản lý quiz bị lỗi (hiện ghi chú "Không ... được"); lỗi lệnh câu
/// hỏi có `failedCommand` = null (hiện khung lỗi).
enum TeacherQuizManageAction { duplicate, delete }

typedef TeacherQuizEditorState = TeacherCommandState<Map<String, dynamic>>;

/// Soạn quiz: tải quiz + câu hỏi, xoá / đổi thứ tự câu hỏi, nhân bản, xoá quiz.
/// Lưu thiết lập / câu hỏi chạy trong form, xong thì màn gọi [opened] /
/// [refresh]. Chưa có quiz ([quizId] null) thì không tải gì.
class TeacherQuizEditorCubit extends TeacherCommandCubit<Map<String, dynamic>> {
  TeacherQuizEditorCubit({
    required TeacherCourseContentRepository content,
    String? quizId,
  }) : this._(content, _QuizRef(quizId));

  TeacherQuizEditorCubit._(this._repo, this._ref)
    : super(() => _repo.quiz(_ref.id!));

  final TeacherCourseContentRepository _repo;
  final _QuizRef _ref;

  /// Quiz đang soạn (đổi sau khi tạo / nhân bản).
  String? get quizId => _ref.id;

  @override
  Future<void> load() => quizId == null ? Future.value() : super.load();

  @override
  Future<void> refresh() => quizId == null ? Future.value() : super.refresh();

  /// Chuyển sang quiz [id] (vừa tạo / vừa sửa thiết lập) và tải lại.
  Future<void> opened(String id) {
    final same = id == _ref.id;
    _ref.id = id;

    return same ? refresh() : load();
  }

  Future<ApiResult<void>?> _questions(
    Future<ApiResult<void>> Function(String quizId) action,
  ) {
    final id = quizId;
    if (id == null) return Future.value();

    return run(() => action(id), recordFailure: true, awaitRefresh: true);
  }

  Future<ApiResult<void>?> deleteQuestion(String questionId) =>
      _questions((id) => _repo.deleteQuestion(id, questionId));

  /// Dời câu [index] lên (-1) / xuống (+1).
  Future<ApiResult<void>?> moveQuestion(
    List<Map<String, dynamic>> questions,
    int index,
    int offset,
  ) {
    final ids = questions.map((q) => '${q['id']}').toList();
    ids.insert(index + offset, ids.removeAt(index));

    return _questions((id) => _repo.reorderQuestions(id, ids));
  }

  /// POST /quizzes/:id/duplicate → mở luôn bản sao (BE thêm " (Copy)" vào
  /// tên). Trả id bản sao (null nếu BE không trả id).
  Future<ApiResult<String?>?> duplicate() async {
    final id = quizId;
    if (id == null) return null;
    final result = await run(
      () async {
        final copy = await _repo.duplicateQuiz(id);
        if (copy.valueOrNull case final copyId?) _ref.id = copyId;

        return copy;
      },
      reload: false,
      recordFailure: true,
      command: TeacherQuizManageAction.duplicate,
    );
    // Bản sao khác quiz đang hiện → tải từ đầu
    if (result?.valueOrNull != null) await load();

    return result;
  }

  /// Số lượt làm sẽ mất khi xoá (lỗi thì null, vẫn cho xoá). Xoá ghi chú
  /// lỗi cũ.
  Future<int?> deleteAttempts() async {
    final id = quizId;
    if (id == null) return null;
    final result = await run(
      () async => Result<int?, Failure>.success(
        (await _repo.quizAttempts(id)).valueOrNull,
      ),
      reload: false,
      recordFailure: true,
    );

    return result?.valueOrNull;
  }

  /// DELETE /quizzes/:id (màn đóng khi thành công); lỗi thì báo ghi chú
  /// "Không xoá được".
  Future<ApiResult<void>?> deleteQuiz() {
    final id = quizId;
    if (id == null) return Future.value();

    return run(
      () => _repo.deleteQuiz(id),
      reload: false,
      recordFailure: true,
      command: TeacherQuizManageAction.delete,
    );
  }
}

class _QuizRef {
  _QuizRef(this.id);
  String? id;
}
