import 'package:injectable/injectable.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/repository/teacher_account_repository.dart';
import 'package:study/features/teacher/repository/teacher_account_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_insights_repository.dart';
import 'package:study/features/teacher/repository/teacher_insights_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_stats_repository.dart';
import 'package:study/features/teacher/repository/teacher_stats_repository_impl.dart';

/// DI tài khoản giáo viên: theo dõi học viên, thống kê, ví/hồ sơ/nhắc lịch.
/// Cubit không đăng ký DI (màn tự tạo qua `teacherRepo`).
@module
abstract class TeacherAccountModule {
  @lazySingleton
  TeacherInsightsRepository provideTeacherInsightsRepository(TeacherApi api) =>
      TeacherInsightsRepositoryImpl(api);

  @lazySingleton
  TeacherStatsRepository provideTeacherStatsRepository(TeacherApi api) =>
      TeacherStatsRepositoryImpl(api);

  @lazySingleton
  TeacherAccountRepository provideTeacherAccountRepository(TeacherApi api) =>
      TeacherAccountRepositoryImpl(api);
}
