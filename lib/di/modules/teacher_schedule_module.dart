import 'package:injectable/injectable.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/repository/teacher_room_repository.dart';
import 'package:study/features/teacher/repository/teacher_room_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_schedule_repository.dart';
import 'package:study/features/teacher/repository/teacher_schedule_repository_impl.dart';

/// DI lịch dạy giáo viên: buổi học, điểm danh, live, phòng học.
/// Cubit không đăng ký DI (màn tự tạo qua `teacherRepo`).
@module
abstract class TeacherScheduleModule {
  @lazySingleton
  TeacherScheduleRepository provideTeacherScheduleRepository(TeacherApi api) =>
      TeacherScheduleRepositoryImpl(api);

  @lazySingleton
  TeacherRoomRepository provideTeacherRoomRepository(TeacherApi api) =>
      TeacherRoomRepositoryImpl(api);
}
