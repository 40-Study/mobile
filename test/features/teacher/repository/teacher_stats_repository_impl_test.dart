import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/teacher/repository/teacher_stats_repository_impl.dart';

import '_teacher_api_mock.dart';

void main() {
  late MockTeacherApi api;
  late TeacherStatsRepositoryImpl repo;

  setUp(() {
    api = MockTeacherApi();
    repo = TeacherStatsRepositoryImpl(api);
  });

  group('TeacherStatsRepositoryImpl', () {
    test('rewindHeatmap should parse buckets', () async {
      api
          .whenGet('/teacher/courses/k1/rewind-heatmap')
          .thenAnswer(
            (_) async => {
              'data': {
                'duration_seconds': 600,
                'buckets': [
                  {'from_seconds': 0, 'to_seconds': 30, 'rewind_count': 2},
                  {'from_seconds': 30, 'to_seconds': 60, 'rewind_count': 5},
                ],
              },
            },
          );
      final result = await repo.rewindHeatmap('k1', 'l1');
      expect(result.valueOrNull?.hottest?.from, 30);
    });

    test('should map errors to Failure', () async {
      api
          .whenGet('/courses/mine')
          .thenThrow(teacherDioError(403, {'code': 'FORBIDDEN'}));
      final result = await repo.courses();
      expect(result.errorOrNull, isA<ServerFailure>());
    });
  });
}
