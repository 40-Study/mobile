import 'package:study/core/error/result.dart';
import 'package:study/features/parent/data/attendance/child_attendance_models.dart';

abstract class ChildAttendanceRepository {
  Future<ApiResult<ChildAttendancePage>> getAttendance(
    String childId, {
    int page = 1,
  });
}
