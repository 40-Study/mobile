import 'package:injectable/injectable.dart';
import 'package:study/features/auth/data/auth_storage.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/repository/teacher_home_repository.dart';
import 'package:study/features/teacher/repository/teacher_home_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_workplace_repository.dart';
import 'package:study/features/teacher/repository/teacher_workplace_repository_impl.dart';

/// DI shell giáo viên: nơi làm việc + tab Hôm nay.
/// Cubit không đăng ký DI (shell/màn tự tạo qua `teacherRepo`).
@module
abstract class TeacherShellModule {
  @lazySingleton
  TeacherWorkplaceRepository provideTeacherWorkplaceRepository(
    TeacherApi api,
    AuthStorage storage,
    AuthRepository authRepository,
  ) => TeacherWorkplaceRepositoryImpl(
    api,
    storage: storage,
    authRepository: authRepository,
  );

  @lazySingleton
  TeacherHomeRepository provideTeacherHomeRepository(TeacherApi api) =>
      TeacherHomeRepositoryImpl(api);
}
