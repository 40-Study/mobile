import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/teacher/data/models/teacher_schedule_inputs.dart';
import 'package:study/features/teacher/data/schedule_api.dart';
import 'package:study/features/teacher/repository/teacher_schedule_repository_impl.dart';

import '_teacher_api_mock.dart';

DioException _offline() => DioException(
  requestOptions: RequestOptions(path: '/x'),
  error: const SocketException('down'),
);

void main() {
  late MockTeacherApi api;
  late TeacherScheduleRepositoryImpl repo;

  setUp(() {
    api = MockTeacherApi();
    repo = TeacherScheduleRepositoryImpl(api);
  });

  void whenPut() => when(
    () => api.put(any(), data: any<dynamic>(named: 'data')),
  ).thenAnswer((_) async => <String, dynamic>{});

  group('saveAttendances error normalisation', () {
    Future<Failure> fail(Object error) async {
      api.whenPost().thenThrow(error);
      final result = await repo.saveAttendances(
        'sess',
        creates: {'s1': (status: 'present', note: '')},
        updates: const {},
      );
      return result.errorOrNull!;
    }

    test('socket errors become NetworkFailure', () async {
      expect(teacherIsNetworkFailure(await fail(_offline())), isTrue);
      expect(
        teacherIsNetworkFailure(await fail(const SocketException('x'))),
        isTrue,
      );
    });

    test(
      '409 / "already recorded" are conflicts, CLASS_ARCHIVED is not',
      () async {
        expect(
          teacherIsAttendanceConflictFailure(
            await fail(teacherDioError(409, {'message': 'x'})),
          ),
          isTrue,
        );
        // 500 kèm câu thô: vẫn nhận ra conflict như trên exception gốc
        expect(
          teacherIsAttendanceConflictFailure(
            await fail(teacherDioError(500, {'error': 'already recorded'})),
          ),
          isTrue,
        );
        expect(
          teacherIsAttendanceConflictFailure(
            await fail(teacherDioError(409, {'code': 'CLASS_ARCHIVED'})),
          ),
          isFalse,
        );
      },
    );

    test('422 / "chưa tới giờ" mean not started', () async {
      expect(
        teacherIsSessionNotStartedFailure(
          await fail(teacherDioError(422, {'message': 'x'})),
        ),
        isTrue,
      );
      expect(
        teacherIsSessionNotStartedFailure(
          await fail(teacherDioError(500, {'error': 'Buổi chưa tới giờ'})),
        ),
        isTrue,
      );
      final other = await fail(teacherDioError(500, {'message': 'boom'}));
      expect(teacherIsNetworkFailure(other), isFalse);
      expect(teacherIsAttendanceConflictFailure(other), isFalse);
      expect(teacherIsSessionNotStartedFailure(other), isFalse);
    });

    test('bulk creates then PUT updates', () async {
      api.whenPost().thenAnswer((_) async => <String, dynamic>{});
      whenPut();
      final result = await repo.saveAttendances(
        'sess',
        creates: {'s1': (status: 'present', note: '')},
        updates: {'s2': (id: 'a2', entry: (status: 'late', note: 'x'))},
      );
      expect(result.isSuccess, isTrue);
      verify(
        () => api.post(
          '/sessions/sess/attendances/bulk',
          data: any<dynamic>(named: 'data'),
        ),
      ).called(1);
      verify(
        () => api.put(
          '/sessions/sess/attendances/a2',
          data: {'status': 'late', 'note': 'x'},
        ),
      ).called(1);
    });
  });

  group('attendanceSheet', () {
    test('stops before students when the viewer cannot mark', () async {
      api
          .whenGet('/classes/c1')
          .thenAnswer(
            (_) async => {
              'data': {'id': 'c1', 'can_manage': true},
            },
          );
      api
          .whenGet('/classes/c1/sessions/sess')
          .thenAnswer(
            (_) async => {
              'data': {
                'id': 'sess',
                'viewer': {'can_mark_attendance': false},
              },
            },
          );
      final sheet = (await repo.attendanceSheet(
        classId: 'c1',
        sessionId: 'sess',
      )).valueOrNull!;
      expect(sheet.canMark, isFalse);
      verifyNever(
        () => api.get('/classes/c1/students', query: any(named: 'query')),
      );
    });

    test('session and excused errors do not block the sheet', () async {
      api
          .whenGet('/classes/c1')
          .thenAnswer(
            (_) async => {
              'data': {'id': 'c1', 'can_manage': true},
            },
          );
      api
          .whenGet('/classes/c1/sessions/sess')
          .thenThrow(teacherDioError(500, null));
      api
          .whenGet('/classes/c1/students')
          .thenAnswer(
            (_) async => {
              'data': {
                'students': [
                  {'student_id': 's1'},
                ],
              },
            },
          );
      api
          .whenGet('/sessions/sess/attendances')
          .thenAnswer(
            (_) async => {
              'data': [
                {'id': 'a1', 'student_id': 's1', 'status': 'present'},
              ],
            },
          );
      api.whenGet('/absence-requests').thenThrow(teacherDioError(403, null));
      final sheet = (await repo.attendanceSheet(
        classId: 'c1',
        sessionId: 'sess',
      )).valueOrNull!;
      expect(sheet.session, isNull);
      expect(sheet.canMark, isTrue);
      expect(sheet.students.single['student_id'], 's1');
      expect(sheet.saved['s1']!.id, 'a1');
      expect(sheet.excused, isEmpty);
    });
  });

  group('schedule writes', () {
    test('creating a session posts the payload and returns the id', () async {
      api
          .whenPost('/classes/c1/sessions')
          .thenAnswer(
            (_) async => {
              'data': {'id': 'new'},
            },
          );
      final result = await repo.saveSchedule(
        'c1',
        TeacherScheduleInput.session(
          date: DateTime(2026, 12, 8),
          start: '08:00',
          end: '09:00',
          topic: ' Ôn ',
          roomChanged: true,
        ),
      );
      expect(result.valueOrNull, 'new');
      final data =
          verify(
                () => api.post(
                  '/classes/c1/sessions',
                  data: captureAny<dynamic>(named: 'data'),
                ),
              ).captured.single
              as Map;
      expect(data['date'], '2026-12-08');
      expect(data['topic'], 'Ôn');
      // Tạo mới không gửi clear_room
      expect(data.containsKey('clear_room'), isFalse);
    });

    test('updating a recurring schedule PUTs and returns null', () async {
      whenPut();
      final result = await repo.saveSchedule(
        'c1',
        TeacherScheduleInput.recurring(
          weekday: 2,
          from: DateTime(2026, 12),
          start: '08:00',
          end: '09:30',
          room: ' P1 ',
        ),
        id: 'sch',
      );
      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull, isNull);
      verify(
        () => api.put(
          '/classes/c1/schedules/sch',
          data: {
            'day_of_week': 2,
            'start_time': '08:00',
            'end_time': '09:30',
            'room': 'P1',
            'effective_from': '2026-12-01',
          },
        ),
      ).called(1);
    });

    test(
      'generate 409 with skipped days returns the report + failure',
      () async {
        api
            .whenPost('/classes/c1/sessions/generate')
            .thenThrow(
              teacherDioError(409, {
                'code': 'ERR_CONFLICT',
                'skipped': [
                  {'date': '2026-12-08', 'reason': 'overlap'},
                ],
              }),
            );
        final value = (await repo.generateSessions(
          'c1',
          from: DateTime(2026, 12),
          until: DateTime(2026, 12, 31),
        )).valueOrNull!;
        expect(value.report.skipped.single['reason'], 'overlap');
        expect(value.failure, isA<ServerFailure>());
      },
    );

    test('generate 409 without skipped is a plain failure', () async {
      api
          .whenPost('/classes/c1/sessions/generate')
          .thenThrow(teacherDioError(409, {'code': 'ERR_CONFLICT'}));
      final result = await repo.generateSessions(
        'c1',
        from: DateTime(2026, 12),
        until: DateTime(2026, 12, 31),
      );
      expect(result.errorOrNull, isA<ServerFailure>());
    });

    test('generate success counts created rows', () async {
      api
          .whenPost('/classes/c1/sessions/generate')
          .thenAnswer(
            (_) async => {
              'data': [<String, dynamic>{}, <String, dynamic>{}],
              'skipped': const <Object>[],
            },
          );
      final value = (await repo.generateSessions(
        'c1',
        from: DateTime(2026, 12),
        until: DateTime(2026, 12, 31),
      )).valueOrNull!;
      expect(value.report.created, 2);
      expect(value.failure, isNull);
    });

    test('cancelSession sends status + reason', () async {
      whenPut();
      await repo.cancelSession('c1', 's1', reason: 'ốm');
      verify(
        () => api.put(
          '/classes/c1/sessions/s1',
          data: {'status': 'cancelled', 'cancel_reason': 'ốm'},
        ),
      ).called(1);
    });
  });

  group('live', () {
    test('createLive posts RFC3339 UTC times and returns the id', () async {
      api
          .whenPost('/livestream')
          .thenAnswer(
            (_) async => {
              'data': {'id': 'live-1'},
            },
          );
      final result = await repo.createLive(
        TeacherLiveSessionInput(
          title: 'Ôn',
          classId: 'c1',
          start: DateTime.utc(2026, 12, 8, 13),
          end: DateTime.utc(2026, 12, 8, 14),
          location: 'P1',
        ),
      );
      expect(result.valueOrNull, 'live-1');
      verify(
        () => api.post(
          '/livestream',
          data: {
            'title': 'Ôn',
            'class_id': 'c1',
            'max_viewers': 100,
            'is_recorded': false,
            'scheduled_at': '2026-12-08T13:00:00Z',
            'scheduled_end_at': '2026-12-08T14:00:00Z',
            'location': 'P1',
          },
        ),
      ).called(1);
    });

    test('updateLive sends only non-null fields', () async {
      whenPut();
      await repo.updateLive(
        'live-1',
        const TeacherLiveSessionInput(title: 'Mới', location: ''),
      );
      verify(
        () => api.put(
          '/livestream/live-1',
          data: {'title': 'Mới', 'location': ''},
        ),
      ).called(1);
    });
  });

  test('TeacherLeaveRequestInput validates and maps', () {
    const empty = TeacherLeaveRequestInput(reason: '  ');
    expect(empty.sessionMissing, isTrue);
    expect(empty.reasonMissing, isTrue);
    const input = TeacherLeaveRequestInput(sessionId: 's1', reason: ' Ốm ');
    expect(input.isValid, isTrue);
    expect(input.toMap(), {'session_id': 's1', 'reason': 'Ốm'});
  });
}
