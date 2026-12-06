import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/courses/teacher_course_outline_cubit.dart';
import 'package:study/features/teacher/repository/teacher_course_content_repository.dart';

export '../common/teacher_command_cubit.dart';

typedef TeacherLessonContentsState =
    TeacherCommandState<List<Map<String, dynamic>>>;

/// Nội dung một bài học: xoá / đổi thứ tự. Tạo/sửa chạy trong form soạn nội
/// dung, xong thì màn gọi [refresh]. Tài liệu đính kèm do
/// `LessonAttachmentsCubit` riêng giữ (reload nội dung không huỷ upload).
class TeacherLessonContentsCubit
    extends TeacherCommandCubit<List<Map<String, dynamic>>> {
  TeacherLessonContentsCubit({
    required TeacherCourseContentRepository content,
    required this.lessonId,
  }) : _repo = content,
       super(() => content.lessonContents(lessonId));

  final TeacherCourseContentRepository _repo;

  // Lỗi lệnh hiện ngay trên danh sách; chờ tải lại xong rồi mới trả kết quả
  Future<ApiResult<void>?> _mutate(Future<ApiResult<void>> Function() action) =>
      run(action, recordFailure: true, awaitRefresh: true);
  final String lessonId;

  Future<ApiResult<void>?> delete(String contentId) =>
      _mutate(() => _repo.deleteLessonContent(lessonId, contentId));

  /// Dời nội dung [index] lên (-1) / xuống (+1).
  Future<ApiResult<void>?> move(
    List<Map<String, dynamic>> items,
    int index,
    int offset,
  ) => _mutate(
    () => _repo.reorderLessonContents(
      lessonId,
      teacherCourseMoved(items, index, index + offset),
    ),
  );
}
