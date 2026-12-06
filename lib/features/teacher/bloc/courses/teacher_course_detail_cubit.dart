import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/common/teacher_load_cubit.dart';
import 'package:study/features/teacher/repository/teacher_course_content_repository.dart';
import 'package:study/features/teacher/repository/teacher_course_repository.dart';

export '../common/teacher_load_cubit.dart';

/// Chi tiết khoá + tóm tắt giáo trình. Giáo trình lỗi riêng thì chỉ khối
/// giáo trình báo lỗi (khoá vẫn hiện).
class TeacherCourseDetailData {
  const TeacherCourseDetailData(
    this.course, {
    this.sections,
    this.sectionsFailure,
  });
  final Map<String, dynamic> course;
  final List<Map<String, dynamic>>? sections;
  final Failure? sectionsFailure;

  String get status => '${course['status'] ?? ''}';
}

/// Chi tiết khoá học (mobile chỉ xem): GET /courses/:id + giáo trình song song.
class TeacherCourseDetailCubit
    extends TeacherLoadCubit<TeacherCourseDetailData> {
  TeacherCourseDetailCubit({
    required TeacherCourseRepository courses,
    required TeacherCourseContentRepository content,
    required String courseId,
  }) : super(() => _fetch(courses, content, courseId));

  static Future<ApiResult<TeacherCourseDetailData>> _fetch(
    TeacherCourseRepository courses,
    TeacherCourseContentRepository content,
    String courseId,
  ) async {
    final sections = content.sections(courseId);
    final course = await courses.course(courseId);
    final outline = await sections;

    return course.map(
      (data) => TeacherCourseDetailData(
        data,
        sections: outline.valueOrNull,
        sectionsFailure: outline.errorOrNull,
      ),
    );
  }
}
