import 'package:injectable/injectable.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/repository/teacher_course_content_repository.dart';
import 'package:study/features/teacher/repository/teacher_course_content_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_course_repository.dart';
import 'package:study/features/teacher/repository/teacher_course_repository_impl.dart';

/// DI khoá học giáo viên: khoá học + nội dung khoá học.
/// Cubit không đăng ký DI (màn tự tạo qua `teacherRepo`).
@module
abstract class TeacherCoursesModule {
  @lazySingleton
  TeacherCourseRepository provideTeacherCourseRepository(TeacherApi api) =>
      TeacherCourseRepositoryImpl(api);

  @lazySingleton
  TeacherCourseContentRepository provideTeacherCourseContentRepository(
    TeacherApi api,
  ) => TeacherCourseContentRepositoryImpl(api);
}
