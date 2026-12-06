import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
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

  group('TeacherClassRepositoryImpl', () {
    test('should return assigned classes on success', () async {
      api
          .whenGet('/classes/me')
          .thenAnswer(
            (_) async => {
              'data': {
                'classes': [
                  {'id': 'c1', 'name': 'Toán 6'},
                ],
              },
            },
          );
      final result = await repo.assignedClasses();
      expect(result.valueOrNull?.map((c) => c.name), ['Toán 6']);
    });

    test('should load timetable in organization scope', () async {
      api
          .whenGet('/classes/me')
          .thenAnswer(
            (_) async => {
              'data': [
                {'id': 'c1', 'organization_id': null},
              ],
            },
          );
      api
          .whenGet('/me/timetable')
          .thenAnswer(
            (_) async => {
              'data': {
                'entries': [
                  {
                    'class_id': 'c1',
                    'session_id': 's1',
                    'date': '2026-10-14',
                    'start_time': '08:00:00',
                  },
                ],
              },
            },
          );
      final result = await repo.timetable(
        organizationId: null,
        from: DateTime(2026, 10, 12),
        to: DateTime(2026, 10, 18),
      );
      expect(result.valueOrNull?.single.sessionId, 's1');
    });

    test('should map dio error to ServerFailure', () async {
      api
          .whenGet('/classes/me')
          .thenThrow(teacherDioError(409, {'code': 'CLASS_ARCHIVED'}));
      final result = await repo.assignedClasses();
      expect(
        result.errorOrNull,
        const ServerFailure(code: 'CLASS_ARCHIVED', statusCode: 409),
      );
    });

    test('should map format error to failure', () async {
      api
          .whenGet('/classes/me')
          .thenThrow(TeacherFormatException(TeacherErrorCode.noNewSession));
      final result = await repo.assignedClasses();
      expect(
        result.errorOrNull,
        const ServerFailure(code: 'teacher.noNewSession'),
      );
    });

    test(
      'should grant schedule write access when class is manageable',
      () async {
        final result = await repo.scheduleWriteAccess(
          TeacherClassData({'id': 'c1', 'can_manage': true}),
        );
        expect(result.valueOrNull, isTrue);
        verifyNever(() => api.get(any(), query: any(named: 'query')));
      },
    );

    test('classDetail unwraps GET /classes/:id', () async {
      api
          .whenGet('/classes/c1')
          .thenAnswer(
            (_) async => {
              'data': {'id': 'c1', 'name': 'Lớp 1'},
            },
          );
      final result = await repo.classDetail('c1');
      expect(result.valueOrNull?.name, 'Lớp 1');
    });
  });
}
