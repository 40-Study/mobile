import 'package:study/features/teacher/data/teacher_api.dart';

class TeacherRoom {
  const TeacherRoom(this.id, this.name, this.branchName);
  final String id;
  final String name;
  final String branchName;
  String get label => branchName.isEmpty ? name : '$branchName · $name';
}

/// Server kiểm scope tổ chức; không lấy phòng từ lớp/tổ chức khác làm fallback.
Future<List<TeacherRoom>> teacherRooms(TeacherApi api, String orgId) async {
  final path = '/organizations/${Uri.encodeComponent(orgId)}';
  final (rooms, branches) = await (
    api.get('$path/rooms', query: {'status': 'active'}),
    api.get('$path/branches', query: {'status': 'active'}),
  ).wait;
  final activeBranches = teacherList(branches)
      .where((b) => b['organization_id'] == orgId && b['status'] == 'active')
      .map((b) => b['id'])
      .toSet();
  final rows = teacherList(rooms);
  return rows
      .where((r) => r['organization_id'] == orgId && r['status'] == 'active')
      .where(
        (r) =>
            '${r['id'] ?? ''}'.isNotEmpty &&
            activeBranches.contains(r['branch_id']),
      )
      .map(
        (r) => TeacherRoom(
          '${r['id']}',
          '${r['name'] ?? ''}',
          '${r['branch_name'] ?? ''}',
        ),
      )
      .toList();
}

/// Phòng từ GET /organizations/:org/rooms/:id; null khi server trả sai scope
/// (không hiển thị dữ liệu của tổ chức khác).
TeacherRoom? teacherRoomOf(dynamic response, String orgId) {
  final room = teacherMap(response);
  if (room['organization_id'] != orgId) return null;
  return TeacherRoom(
    '${room['id'] ?? ''}',
    '${room['name'] ?? ''}',
    '${room['branch_name'] ?? ''}',
  );
}

/// Chỉ ghi khi người dùng đổi phòng; clear_room khác room_id bị bỏ trống.
Map<String, dynamic> teacherRoomUpdate({
  required bool changed,
  required String? roomId,
  required bool creating,
}) => {
  if (changed && roomId != null) 'room_id': roomId,
  if (changed && roomId == null && !creating) 'clear_room': true,
};
