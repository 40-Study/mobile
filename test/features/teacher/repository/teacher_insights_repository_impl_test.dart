import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/teacher/data/teacher_preview_api.dart';
import 'package:study/features/teacher/data/teacher_student_insights_api.dart';
import 'package:study/features/teacher/repository/teacher_insights_repository_impl.dart';

import '_teacher_api_mock.dart';

const _previewWrite =
    'Dữ liệu mẫu chỉ dùng để xem giao diện, không lưu thay đổi.';

void main() {
  late MockTeacherApi api;
  late TeacherInsightsRepositoryImpl repo;

  setUp(() {
    api = MockTeacherApi();
    repo = TeacherInsightsRepositoryImpl(api);
  });

  group('TeacherInsightsRepositoryImpl', () {
    test('managedClasses should drop archived classes', () async {
      api
          .whenGet('/classes/me')
          .thenAnswer(
            (_) async => {
              'classes': [
                {'id': 'c1', 'name': 'K12-A', 'status': 'active'},
                {'id': 'old', 'name': 'Cũ', 'status': 'archived'},
              ],
            },
          );
      final result = await repo.managedClasses();
      expect(result.valueOrNull?.map((c) => c.id), ['c1']);
    });

    test('should keep field/min/max of INVALID_ALERT_THRESHOLD', () async {
      when(() => api.put(any(), data: any<dynamic>(named: 'data'))).thenThrow(
        teacherDioError(400, {
          'code': 'INVALID_ALERT_THRESHOLD',
          'message': 'Giá trị inactive_days phải trong khoảng 2-60.',
          'field': 'inactive_days',
          'min': 2,
          'max': 60,
        }),
      );
      final result = await repo.saveThresholds(
        '/teachers/me/alert-thresholds',
        {'inactive_days': 99},
      );
      final failure = result.errorOrNull!;
      expect(teacherInvalidThresholdOf(failure), ('inactive_days', 2, 60));
      expect((failure as ServerFailure).statusCode, 400);
    });

    test('should map other threshold errors normally', () async {
      api
          .whenGet('/teachers/me/alert-thresholds')
          .thenThrow(teacherDioError(409, {'code': 'X_Y'}));
      final result = await repo.thresholds('/teachers/me/alert-thresholds');
      expect(teacherInvalidThresholdOf(result.errorOrNull!), isNull);
      expect((result.errorOrNull! as ServerFailure).code, 'X_Y');
    });

    test('recompute 429 should be recognisable as rate limited', () async {
      api
          .whenPost('/teachers/me/student-alerts/recompute?class_id=c1')
          .thenThrow(teacherDioError(429, {'code': 'ERR_RATE_LIMITED'}));
      final result = await repo.recomputeAlerts('c1');
      expect(teacherFailureRateLimited(result.errorOrNull!), isTrue);
    });

    test(
      'preview should block threshold writes with the preview text',
      () async {
        final preview = TeacherInsightsRepositoryImpl(TeacherPreviewApi());
        for (final result in [
          await preview.saveThresholds('/teachers/me/alert-thresholds', {}),
          await preview.resetThresholds('/teachers/me/alert-thresholds'),
          await preview.dismissAlert('a1'),
        ]) {
          expect(result.errorOrNull, const UnknownFailure(_previewWrite));
        }
      },
    );
  });
}
