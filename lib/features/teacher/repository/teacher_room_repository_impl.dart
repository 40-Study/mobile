import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_error_mapper.dart';
import 'package:study/features/teacher/data/teacher_rooms.dart';
import 'package:study/features/teacher/repository/teacher_room_repository.dart';

class TeacherRoomRepositoryImpl implements TeacherRoomRepository {
  TeacherRoomRepositoryImpl(this._api);

  final TeacherApi _api;

  @override
  Future<ApiResult<List<TeacherRoom>>> rooms(String organizationId) =>
      teacherGuard(() => teacherRooms(_api, organizationId));

  @override
  Future<ApiResult<TeacherRoom?>> room(String organizationId, String roomId) =>
      teacherGuard(
        () async => teacherRoomOf(
          await _api.get(
            '/organizations/${Uri.encodeComponent(organizationId)}/rooms/'
            '${Uri.encodeComponent(roomId)}',
          ),
          organizationId,
        ),
      );
}
