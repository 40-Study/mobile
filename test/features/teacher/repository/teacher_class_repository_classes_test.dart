import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/teacher/data/models/teacher_class_input.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/repository/teacher_class_repository_impl.dart';

import '_teacher_api_mock.dart';

void main() {
  late MockTeacherApi api;
  late TeacherClassRepositoryImpl repo;

  setUp(() {
    api = MockTeacherApi();
    repo = TeacherClassRepositoryImpl(api);
  });

  group('TeacherClassInput.toMap', () {
    test('create sends trimmed fields and never clear_room', () {
      final input = TeacherClassInput(
        name: '  Toán 6 ',
        description: ' mô tả ',
        maxStudents: 30,
        startDate: DateTime(2026, 9, 1),
        endDate: DateTime(2027, 1, 15),
        roomChanged: true,
      );
      expect(input.toMap(creating: true), {
        'name': 'Toán 6',
        'description': 'mô tả',
        'max_students': 30,
        'start_date': '2026-09-01',
        'end_date': '2027-01-15',
      });
    });

    test('update clears a removed room and sends status last', () {
      const input = TeacherClassInput(
        name: 'Lớp',
        roomChanged: true,
        status: 'archived',
      );
      final map = input.toMap(creating: false);
      expect(map, {
        'name': 'Lớp',
        'description': '',
        'clear_room': true,
        'status': 'archived',
      });
      expect(map.keys.last, 'status');
    });

    test('unchanged room sends no room keys', () {
      const input = TeacherClassInput(name: 'Lớp', roomId: 'r1');
      expect(input.toMap(creating: false).containsKey('room_id'), isFalse);
    });
  });

  group('TeacherClassRepositoryImpl (lớp)', () {
    test('accessibleClasses pages GET /classes', () async {
      api
          .whenGet('/classes')
          .thenAnswer(
            (_) async => {
              'data': {
                'classes': [
                  {'id': 'c1', 'name': 'A'},
                ],
                'total': 1,
              },
            },
          );
      final result = await repo.accessibleClasses();
      expect(result.valueOrNull?.map((c) => c.id), ['c1']);
    });

    test(
      'assignmentWriteAccess is false without can_manage (no request)',
      () async {
        final result = await repo.assignmentWriteAccess(
          TeacherClassData({'id': 'c1', 'can_manage': false}),
        );
        expect(result.valueOrNull, isFalse);
        verifyNever(() => api.get(any(), query: any(named: 'query')));
      },
    );

    test('assignmentWriteAccess is true for an assigned teacher', () async {
      api
          .whenGet('/classes/me')
          .thenAnswer(
            (_) async => {
              'data': {
                'classes': [
                  {'id': 'c1'},
                ],
              },
            },
          );
      final result = await repo.assignmentWriteAccess(
        TeacherClassData({'id': 'c1', 'can_manage': true}),
      );
      expect(result.valueOrNull, isTrue);
    });

    test('assignmentWriteAccess maps a lookup error to failure', () async {
      api
          .whenGet('/classes/me')
          .thenThrow(teacherDioError(403, {'code': 'FORBIDDEN'}));
      final result = await repo.assignmentWriteAccess(
        TeacherClassData({'id': 'c1', 'can_manage': true}),
      );
      expect(result.errorOrNull, isA<ServerFailure>());
    });

    test('createClass posts creating payload', () async {
      api.whenPost('/classes').thenAnswer((_) async => {});
      final result = await repo.createClass(
        const TeacherClassInput(name: 'Lớp'),
      );
      expect(result.isSuccess, isTrue);
      verify(
        () => api.post('/classes', data: {'name': 'Lớp', 'description': ''}),
      ).called(1);
    });

    test('updateClass puts payload with status', () async {
      when(
        () => api.put(any(), data: any<dynamic>(named: 'data')),
      ).thenAnswer((_) async => {});
      await repo.updateClass(
        'c1',
        const TeacherClassInput(name: 'Lớp', status: 'active'),
      );
      verify(
        () => api.put(
          '/classes/c1',
          data: {'name': 'Lớp', 'description': '', 'status': 'active'},
        ),
      ).called(1);
    });

    test('classOverview keeps partial data when a source fails', () async {
      api.whenGet().thenAnswer((invocation) async {
        final path = invocation.positionalArguments.first as String;
        if (path == '/classes/c1/teachers') {
          throw teacherDioError(500, null);
        }
        if (path == '/classes/c1/sessions') {
          return {
            'data': {
              'data': [
                {'id': 's1', 'status': 'completed'},
              ],
              'total': 1,
            },
          };
        }
        if (path == '/classes/c1/assignments') {
          return {
            'data': [
              {'id': 'a1'},
              {'id': 'a2'},
            ],
          };
        }
        if (path == '/absence-requests') {
          return {
            'data': [
              {'id': 'r1', 'class_id': 'c1', 'status': 'pending'},
            ],
          };
        }
        return {'data': <dynamic>[]};
      });
      final result = await repo.classOverview('c1');
      final data = result.valueOrNull!;
      expect(data.teachers, isNull);
      expect(data.sessions?.single['id'], 's1');
      expect(data.assignments, 2);
      expect(data.pending, 1);
    });

    test('classSessions fails when schedules fail', () async {
      api.whenGet().thenAnswer((invocation) async {
        final path = invocation.positionalArguments.first as String;
        if (path == '/classes/c1/schedules') throw teacherDioError(500, null);
        return {
          'data': {'data': <dynamic>[], 'total': 0},
        };
      });
      final result = await repo.classSessions('c1');
      expect(result.isFailure, isTrue);
    });

    test('classSessions returns sessions and schedules', () async {
      api.whenGet().thenAnswer((invocation) async {
        final path = invocation.positionalArguments.first as String;
        if (path == '/classes/c1/schedules') {
          return {
            'data': {
              'schedules': [
                {'id': 'sch1'},
              ],
            },
          };
        }
        return {
          'data': {
            'data': [
              {'id': 's1'},
            ],
            'total': 1,
          },
        };
      });
      final data = (await repo.classSessions('c1')).valueOrNull!;
      expect(data.sessions.single['id'], 's1');
      expect(data.schedules.single['id'], 'sch1');
    });

    test('searchMembers queries assignable teachers by keyword', () async {
      api.whenGet().thenAnswer(
        (_) async => {
          'data': {
            'teachers': [
              {'id': 't1'},
            ],
            'total': 1,
          },
        },
      );
      final result = await repo.searchMembers(
        'c1',
        teachers: true,
        keyword: 'an',
      );
      expect(result.valueOrNull?.single['id'], 't1');
      final query =
          verify(
                () => api.get(
                  '/classes/c1/assignable-teachers',
                  query: captureAny(named: 'query'),
                ),
              ).captured.single
              as Map<String, dynamic>;
      expect(query['keyword'], 'an');
    });

    test('addMember sends role only for teachers', () async {
      api.whenPost().thenAnswer((_) async => {});
      await repo.addMember(
        'c1',
        teachers: true,
        personId: 't1',
        role: 'primary',
      );
      await repo.addMember('c1', teachers: false, personId: 's1');
      verify(
        () => api.post(
          '/classes/c1/teachers',
          data: {'teacher_id': 't1', 'role': 'primary'},
        ),
      ).called(1);
      verify(
        () => api.post('/classes/c1/students', data: {'student_id': 's1'}),
      ).called(1);
    });

    test('removeMember deletes the member path', () async {
      when(
        () => api.delete(any(), data: any<dynamic>(named: 'data')),
      ).thenAnswer((_) async => {});
      await repo.removeMember('c1', teachers: false, memberId: 's1');
      verify(() => api.delete('/classes/c1/students/s1')).called(1);
    });

    test('makePrimary keeps the BE code on failure', () async {
      when(
        () => api.put(any(), data: any<dynamic>(named: 'data')),
      ).thenThrow(teacherDioError(403, {'code': 'PRIMARY_TEACHER_FORBIDDEN'}));
      final result = await repo.makePrimary('c1', 't1');
      expect(result.errorOrNull?.code, 'PRIMARY_TEACHER_FORBIDDEN');
      verify(
        () => api.put('/classes/c1/teachers/t1', data: {'role': 'primary'}),
      ).called(1);
    });
  });

  group('startNow', () {
    const path = '/classes/c1/sessions/start-now';

    test('returns the opened session', () async {
      api
          .whenPost(path)
          .thenAnswer(
            (_) async => {
              'data': {'session_id': 's1', 'livestream_id': 'l1'},
            },
          );
      final attempt = await repo.startNow(
        'c1',
        durationMinutes: 45,
        topic: ' Ôn tập ',
      );
      expect(attempt.result.valueOrNull?.livestreamId, 'l1');
      expect(attempt.retrySessionId, isNull);
      verify(
        () => api.post(path, data: {'duration_minutes': 45, 'topic': 'Ôn tập'}),
      ).called(1);
    });

    test('room not open keeps session_id for retry', () async {
      api
          .whenPost(path)
          .thenThrow(
            teacherDioError(503, {
              'code': 'ERR_ROOM_NOT_OPEN',
              'session_id': 'kept',
            }),
          );
      final attempt = await repo.startNow('c1', durationMinutes: 60);
      expect(attempt.result.errorOrNull?.code, 'ERR_ROOM_NOT_OPEN');
      expect(attempt.retrySessionId, 'kept');
    });

    test('other errors give no retry id', () async {
      api
          .whenPost(path)
          .thenThrow(
            teacherDioError(409, {
              'code': 'ERR_START_NOW_CLASS_OVERLAP',
              'session_id': 'x',
            }),
          );
      final attempt = await repo.startNow('c1', durationMinutes: 60);
      expect(attempt.retrySessionId, isNull);
    });

    test('missing livestream id is a failure', () async {
      api
          .whenPost(path)
          .thenAnswer(
            (_) async => {
              'data': {'session_id': 's1'},
            },
          );
      final attempt = await repo.startNow('c1', durationMinutes: 60);
      expect(attempt.result.errorOrNull, isA<UnknownFailure>());
    });
  });
}
