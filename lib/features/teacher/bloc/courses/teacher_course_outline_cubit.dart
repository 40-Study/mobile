import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/common/teacher_command_cubit.dart';
import 'package:study/features/teacher/repository/teacher_course_content_repository.dart';

export '../common/teacher_command_cubit.dart';

typedef TeacherCourseOutlineState =
    TeacherCommandState<List<Map<String, dynamic>>>;

/// Giáo trình khoá: chương kèm bài; xoá / đổi thứ tự chương và bài.
/// Tạo/sửa chạy trong form (`OutlineItemEditor`), xong thì màn gọi [refresh].
class TeacherCourseOutlineCubit
    extends TeacherCommandCubit<List<Map<String, dynamic>>> {
  TeacherCourseOutlineCubit({
    required TeacherCourseContentRepository content,
    required this.courseId,
  }) : _repo = content,
       super(() => content.sections(courseId));

  final TeacherCourseContentRepository _repo;

  // Lỗi lệnh hiện ngay trên danh sách; chờ tải lại xong rồi mới trả kết quả
  Future<ApiResult<void>?> _mutate(Future<ApiResult<void>> Function() action) =>
      run(action, recordFailure: true, awaitRefresh: true);
  final String courseId;

  Future<ApiResult<void>?> deleteSection(String sectionId) =>
      _mutate(() => _repo.deleteSection(courseId, sectionId));

  Future<ApiResult<void>?> deleteLesson(String lessonId) =>
      _mutate(() => _repo.deleteLesson(lessonId));

  /// Đưa chương [from] tới vị trí [to] (cả hai theo danh sách hiện tại).
  Future<ApiResult<void>?> moveSection(
    List<Map<String, dynamic>> sections,
    int from,
    int to,
  ) => _mutate(
    () =>
        _repo.reorderSections(courseId, teacherCourseMoved(sections, from, to)),
  );

  Future<ApiResult<void>?> moveLesson(
    String sectionId,
    List<Map<String, dynamic>> lessons,
    int from,
    int to,
  ) => _mutate(
    () =>
        _repo.reorderLessons(sectionId, teacherCourseMoved(lessons, from, to)),
  );
}

/// Bản sao [items] với phần tử [from] chuyển tới [to]
/// (như `insert(to, removeAt(from))`).
List<Map<String, dynamic>> teacherCourseMoved(
  List<Map<String, dynamic>> items,
  int from,
  int to,
) {
  final reordered = List<Map<String, dynamic>>.of(items);
  reordered.insert(to, reordered.removeAt(from));

  return reordered;
}
