import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/common/teacher_load_cubit.dart';
import 'package:study/features/teacher/repository/teacher_course_repository.dart';

export '../common/teacher_load_cubit.dart';

/// Form thông tin khoá: tải danh mục (state) + lưu khoá. Trường form giữ
/// setState cục bộ; nút lưu do `CourseFormPage` khoá.
class TeacherCourseMetadataCubit
    extends TeacherLoadCubit<List<Map<String, dynamic>>> {
  TeacherCourseMetadataCubit({
    required TeacherCourseRepository courses,
    this.courseId,
  }) : _repo = courses,
       super(courses.categories);

  final TeacherCourseRepository _repo;

  /// null = tạo khoá mới.
  final String? courseId;

  /// POST /courses/ | PUT /courses/:id; trả body thô (giá trị pop của form).
  Future<ApiResult<dynamic>> save(Map<String, dynamic> payload) =>
      _repo.saveCourse(payload, courseId: courseId);
}
