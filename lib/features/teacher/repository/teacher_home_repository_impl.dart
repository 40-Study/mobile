import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/data/schedule_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_error_mapper.dart';
import 'package:study/features/teacher/repository/teacher_home_repository.dart';

class TeacherHomeRepositoryImpl implements TeacherHomeRepository {
  TeacherHomeRepositoryImpl(this._api);

  final TeacherApi _api;

  @override
  Future<ApiResult<(List<TeacherClassData>, List<TeacherOccurrence>)>>
  daySchedule(String? organizationId, DateTime day) =>
      teacherGuard(() => teacherScheduleLoad(_api, organizationId, day, day));

  @override
  Future<ApiResult<List<Map<String, dynamic>>>> liveNow() => teacherGuard(
    () =>
        teacherAllPages(_api, '/livestream', 'data', query: {'status': 'live'}),
  );
}
