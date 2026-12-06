import 'package:study/di/di_container.dart';
import 'package:study/features/teacher/data/teacher_api.dart';

/// Lấy repository cho màn giáo viên: có [api] (test/preview) thì `build(api)`;
/// không có thì dùng bản đăng ký trong DI, chưa đăng ký thì
/// `build(TeacherApi())`.
R teacherRepo<R extends Object>(
  TeacherApi? api,
  R Function(TeacherApi api) build,
) {
  if (api != null) return build(api);
  if (diContainer.isRegistered<R>()) return diContainer<R>();

  return build(TeacherApi());
}
