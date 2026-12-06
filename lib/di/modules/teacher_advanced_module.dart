import 'package:injectable/injectable.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/repository/teacher_ai_action_repository.dart';
import 'package:study/features/teacher/repository/teacher_ai_action_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_contest_repository.dart';
import 'package:study/features/teacher/repository/teacher_contest_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_live_repository.dart';
import 'package:study/features/teacher/repository/teacher_live_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_messaging_repository.dart';
import 'package:study/features/teacher/repository/teacher_messaging_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_video_upload_repository.dart';
import 'package:study/features/teacher/repository/teacher_video_upload_repository_impl.dart';

/// DI khu nâng cao giáo viên: live, cuộc thi, nhắn tin/thảo luận, upload
/// video, lệnh thẻ AI. Cubit không đăng ký DI (màn tự tạo qua `teacherRepo`).
@module
abstract class TeacherAdvancedModule {
  @lazySingleton
  TeacherLiveRepository provideTeacherLiveRepository(TeacherApi api) =>
      TeacherLiveRepositoryImpl(api);

  @lazySingleton
  TeacherContestRepository provideTeacherContestRepository(TeacherApi api) =>
      TeacherContestRepositoryImpl(api);

  @lazySingleton
  TeacherMessagingRepository provideTeacherMessagingRepository(
    TeacherApi api,
  ) => TeacherMessagingRepositoryImpl(api);

  @lazySingleton
  TeacherVideoUploadRepository provideTeacherVideoUploadRepository(
    TeacherApi api,
  ) => TeacherVideoUploadRepositoryImpl(api);

  @lazySingleton
  TeacherAiActionRepository provideTeacherAiActionRepository(TeacherApi api) =>
      TeacherAiActionRepositoryImpl(api);
}
