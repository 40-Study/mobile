import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/teacher/repository/teacher_requests_repository_impl.dart';

import '_teacher_api_mock.dart';

void main() {
  late MockTeacherApi api;
  late TeacherRequestsRepositoryImpl repo;

  setUp(() {
    api = MockTeacherApi();
    repo = TeacherRequestsRepositoryImpl(api);
  });

  group('TeacherRequestsRepositoryImpl', () {
    test('should return absence requests on success', () async {
      api
          .whenGet('/absence-requests')
          .thenAnswer(
            (_) async => {
              'data': {
                'items': [
                  {'id': 'a1', 'student_name': 'An', 'status': 'pending'},
                ],
                'total': 1,
              },
            },
          );
      final result = await repo.absenceRequests(status: 'pending');
      expect(result.valueOrNull?.single.studentName, 'An');
      final query =
          verify(
                () => api.get(
                  '/absence-requests',
                  query: captureAny(named: 'query'),
                ),
              ).captured.single
              as Map<String, dynamic>;
      expect(query['status'], 'pending');
    });

    test('should approve leave request and parse result', () async {
      api
          .whenPost('/leave-requests/l1/approve')
          .thenAnswer(
            (_) async => {
              'data': {'id': 'l1', 'status': 'approved'},
            },
          );
      final result = await repo.approveLeaveRequest('l1', note: ' ok ');
      expect(result.valueOrNull?.status, 'approved');
      verify(
        () => api.post('/leave-requests/l1/approve', data: {'note': 'ok'}),
      ).called(1);
    });

    test('should return success for void commands', () async {
      api.whenPost('/me/leave-requests/l1/cancel').thenAnswer((_) async => {});
      final result = await repo.cancelLeaveRequest('l1');
      expect(result.isSuccess, isTrue);
    });

    test('should map dio error to ServerFailure', () async {
      api.whenPost().thenThrow(
        teacherDioError(400, {'message': 'Đơn đã được duyệt'}),
      );
      final result = await repo.reviewAbsence('a1', approve: true);
      expect(
        result.errorOrNull,
        const ServerFailure(message: 'Đơn đã được duyệt', statusCode: 400),
      );
    });

    test('should map format error to UnknownFailure', () async {
      api.whenGet().thenThrow(const FormatException('Dữ liệu sai'));
      final result = await repo.leaveRequests();
      expect(result.errorOrNull, const UnknownFailure('Dữ liệu sai'));
    });
  });
}
