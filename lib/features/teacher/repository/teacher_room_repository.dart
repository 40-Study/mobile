import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/data/teacher_rooms.dart';

/// Phòng học của tổ chức (bọc `teacher_rooms.dart`).
abstract class TeacherRoomRepository {
  /// Phòng đang hoạt động thuộc chi nhánh đang hoạt động của [organizationId].
  Future<ApiResult<List<TeacherRoom>>> rooms(String organizationId);

  /// Một phòng (kể cả đã ngừng dùng); null khi server trả sai scope.
  Future<ApiResult<TeacherRoom?>> room(String organizationId, String roomId);
}
