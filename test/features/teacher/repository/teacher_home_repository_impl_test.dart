import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/teacher/repository/teacher_home_repository_impl.dart';

import '_teacher_api_mock.dart';

void main() {
  late MockTeacherApi api;
  late TeacherHomeRepositoryImpl repo;

  setUp(() {
    api = MockTeacherApi();
    repo = TeacherHomeRepositoryImpl(api);
  });

  group('TeacherHomeRepositoryImpl', () {
    test('daySchedule reads the timetable for exactly one day', () async {
      // /me/timetable + /classes/me (lớp được giao) đều rỗng
      api.whenGet().thenAnswer((_) async => {'data': <String, dynamic>{}});
      final result = await repo.daySchedule(null, DateTime(2026, 12, 7));
      expect(result.isSuccess, isTrue);
      final query =
          verify(
                () =>
                    api.get('/me/timetable', query: captureAny(named: 'query')),
              ).captured.single
              as Map<String, dynamic>;
      expect(query['sessions_from'], '2026-12-07');
      expect(query['sessions_to'], '2026-12-07');
    });

    test('daySchedule maps API errors to Failure', () async {
      api
          .whenGet('/me/timetable')
          .thenThrow(teacherDioError(409, {'code': 'CLASS_ARCHIVED'}));
      final result = await repo.daySchedule('org', DateTime(2026, 12, 7));
      expect(result.errorOrNull, isA<ServerFailure>());
    });

    test('liveNow asks only for live rooms', () async {
      api
          .whenGet('/livestream')
          .thenAnswer(
            (_) async => {
              'data': [
                {'id': 'l1', 'title': 'Live'},
              ],
              'total': 1,
            },
          );
      final result = await repo.liveNow();
      expect(result.valueOrNull?.single['id'], 'l1');
      final query =
          verify(
                () => api.get('/livestream', query: captureAny(named: 'query')),
              ).captured.first
              as Map<String, dynamic>;
      expect(query['status'], 'live');
    });

    test('liveNow maps API errors to Failure', () async {
      api.whenGet('/livestream').thenThrow(teacherDioError(500, null));
      final result = await repo.liveNow();
      expect(result.isFailure, isTrue);
    });
  });
}
