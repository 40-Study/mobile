import 'package:study/core/error/result.dart';
import 'package:study/features/parent/data/models/parent_timetable_entry.dart';

/// Thời khoá biểu lặp tuần của con (`/parent/children/:id/timetable`).
abstract class ParentScheduleTimetableRepository {
  /// 403 (tắt quyền xem) => success với `denied = true`, không phải lỗi.
  Future<ApiResult<ParentChildTimetable>> getTimetable(String childId);
}
