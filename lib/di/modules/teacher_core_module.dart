import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/repository/teacher_assignment_todo_repository.dart';
import 'package:study/features/teacher/repository/teacher_assignment_todo_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_class_repository.dart';
import 'package:study/features/teacher/repository/teacher_class_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_requests_repository.dart';
import 'package:study/features/teacher/repository/teacher_requests_repository_impl.dart';

/// DI nền tảng module giáo viên: `TeacherApi` + repository dùng chung.
/// Cubit không đăng ký DI (màn tự tạo qua `teacherRepo`).
@module
abstract class TeacherCoreModule {
  @lazySingleton
  TeacherApi provideTeacherApi(Dio dio) => TeacherApi(dio: dio);

  @lazySingleton
  TeacherClassRepository provideTeacherClassRepository(TeacherApi api) =>
      TeacherClassRepositoryImpl(api);

  @lazySingleton
  TeacherRequestsRepository provideTeacherRequestsRepository(TeacherApi api) =>
      TeacherRequestsRepositoryImpl(api);

  @lazySingleton
  TeacherAssignmentTodoRepository provideTeacherAssignmentTodoRepository(
    TeacherApi api,
  ) => TeacherAssignmentTodoRepositoryImpl(api);
}
