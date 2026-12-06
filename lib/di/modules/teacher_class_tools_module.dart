import 'package:injectable/injectable.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/repository/teacher_assignment_repository.dart';
import 'package:study/features/teacher/repository/teacher_assignment_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_gradebook_repository.dart';
import 'package:study/features/teacher/repository/teacher_gradebook_repository_impl.dart';

/// DI công cụ lớp giáo viên: bài tập + sổ điểm.
/// Cubit không đăng ký DI (màn tự tạo qua `teacherRepo`).
@module
abstract class TeacherClassToolsModule {
  @lazySingleton
  TeacherAssignmentRepository provideTeacherAssignmentRepository(
    TeacherApi api,
  ) => TeacherAssignmentRepositoryImpl(api);

  @lazySingleton
  TeacherGradebookRepository provideTeacherGradebookRepository(
    TeacherApi api,
  ) => TeacherGradebookRepositoryImpl(api);
}
