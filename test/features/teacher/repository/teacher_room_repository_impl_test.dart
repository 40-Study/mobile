import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/teacher/repository/teacher_room_repository_impl.dart';

import '_teacher_api_mock.dart';

void main() {
  late MockTeacherApi api;
  late TeacherRoomRepositoryImpl repo;

  setUp(() {
    api = MockTeacherApi();
    repo = TeacherRoomRepositoryImpl(api);
  });

  test('rooms keeps active rooms of active branches in the org', () async {
    api
        .whenGet('/organizations/o1/rooms')
        .thenAnswer(
          (_) async => {
            'data': [
              {
                'id': 'r1',
                'name': 'P1',
                'branch_name': 'CS1',
                'organization_id': 'o1',
                'status': 'active',
                'branch_id': 'b1',
              },
              {
                'id': 'r2',
                'organization_id': 'o2',
                'status': 'active',
                'branch_id': 'b1',
              },
            ],
          },
        );
    api
        .whenGet('/organizations/o1/branches')
        .thenAnswer(
          (_) async => {
            'data': [
              {'id': 'b1', 'organization_id': 'o1', 'status': 'active'},
            ],
          },
        );
    final rooms = (await repo.rooms('o1')).valueOrNull!;
    expect(rooms.single.label, 'CS1 · P1');
  });

  test('room hides data from another organization', () async {
    api
        .whenGet('/organizations/o1/rooms/r1')
        .thenAnswer(
          (_) async => {
            'data': {'id': 'r1', 'name': 'P1', 'organization_id': 'o2'},
          },
        );
    expect((await repo.room('o1', 'r1')).valueOrNull, isNull);
  });

  test('room in scope maps to TeacherRoom', () async {
    api
        .whenGet('/organizations/o1/rooms/r1')
        .thenAnswer(
          (_) async => {
            'data': {'id': 'r1', 'name': 'P1', 'organization_id': 'o1'},
          },
        );
    expect((await repo.room('o1', 'r1')).valueOrNull?.label, 'P1');
  });

  test('room errors map to Failure', () async {
    api
        .whenGet('/organizations/o1/rooms/r1')
        .thenThrow(teacherDioError(404, null));
    expect((await repo.room('o1', 'r1')).errorOrNull, isA<ServerFailure>());
  });
}
