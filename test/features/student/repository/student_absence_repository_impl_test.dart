import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';
import 'package:study/features/parent/data/absence/parent_absence_api_client.dart';
import 'package:study/features/parent/repository/absence/child_absence_repository_impl.dart';
import 'package:study/features/student/data/absence/student_absence_api_client.dart';
import 'package:study/features/student/repository/absence/student_absence_repository_impl.dart';

/// HTTP giả: ghi request, trả status + body theo thứ tự đăng ký.
class _Adapter implements HttpClientAdapter {
  _Adapter(this.status, this.body);

  final int status;
  final Object body;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

const _stats = {
  'month': '2026-12',
  'month_absences': 3,
  'class_sessions': 8,
  'class_absences': 2,
  'class_absence_rate': 0.25,
  'consecutive_absences': 1,
  'warnings': [
    {
      'code': 'MONTHLY_ABSENCES',
      'message': 'Đây sẽ là buổi vắng thứ 3 trong tháng 12/2026.',
    },
    {
      'code': 'CLASS_ABSENCE_RATE',
      'message': 'Số buổi vắng ở lớp PY sẽ là 2/8 buổi (25%).',
    },
  ],
};

Map<String, Object?> _item({
  String id = 'r1',
  String role = 'STUDENT',
  String status = 'pending',
}) => {
  'id': id,
  'student_id': 'st1',
  'student_name': 'Minh',
  if (role == 'PARENT') 'parent_id': 'p1',
  'parent_name': role == 'PARENT' ? 'Nguyễn Văn Hùng' : '',
  'requester_id': role == 'PARENT' ? 'p1' : 'st1',
  'requester_role': role,
  'requester_name': role == 'PARENT' ? 'Nguyễn Văn Hùng' : 'Minh',
  'session_id': 's1',
  'class_id': 'c1',
  'class_name': 'Python cơ bản',
  'session_number': 9,
  'session_date': '2026-12-06',
  'start_time': '18:00',
  'end_time': '19:30',
  'reason': 'Em bị sốt',
  'status': status,
  'created_at': '2026-12-04T13:15:00Z',
  if (status == 'pending') 'absence_stats': _stats,
};

(StudentAbsenceRepositoryImpl, _Adapter) _repo(int status, Object body) {
  final adapter = _Adapter(status, body);
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
    ..httpClientAdapter = adapter;
  return (StudentAbsenceRepositoryImpl(StudentAbsenceApiClient(dio)), adapter);
}

void main() {
  group('StudentAbsenceRepositoryImpl', () {
    test('preview should call student route and parse warnings', () async {
      final (repo, http) = _repo(200, {
        'message': 'success',
        'data': {
          'session_id': 's1',
          'class_id': 'c1',
          'class_name': 'Python cơ bản',
          'session_number': 9,
          'session_date': '2026-12-06',
          'start_time': '18:00',
          'end_time': '19:30',
          'absence_stats': _stats,
        },
      });
      final result = await repo.preview('s1');
      final req = http.requests.single;
      expect(req.method, 'GET');
      expect(req.path, '/api/student/absence-requests/preview');
      expect(req.queryParameters, {'session_id': 's1'});
      final preview = result.valueOrNull!;
      expect(preview.sessionNumber, 9);
      expect(preview.stats.monthNumber, 12);
      expect(preview.stats.classAbsences, 2);
      expect(preview.stats.warnings.map((w) => w.code), [
        AbsenceWarningCode.monthly,
        AbsenceWarningCode.classRate,
      ]);
    });

    test('createRequest should always send confirm_warnings', () async {
      for (final confirm in [true, false]) {
        final (repo, http) = _repo(201, {
          'message': 'success',
          'data': _item(),
        });
        final result = await repo.createRequest(
          sessionId: 's1',
          reason: '  Em bị sốt  ',
          confirmWarnings: confirm,
        );
        final req = http.requests.single;
        expect(req.method, 'POST');
        expect(req.path, '/api/student/absence-requests');
        expect(req.data, {
          'session_id': 's1',
          'reason': 'Em bị sốt',
          'confirm_warnings': confirm,
        });
        expect(result.valueOrNull?.id, 'r1');
        expect(result.valueOrNull?.isFiledByStudent, isTrue);
      }
    });

    test('createRequest should parse absence_stats from 409', () async {
      final (repo, _) = _repo(409, {
        'code': 'ERR_ABSENCE_CONFIRM_REQUIRED',
        'message': 'Học sinh đã nghỉ nhiều.',
        'absence_stats': _stats,
      });
      final result = await repo.createRequest(
        sessionId: 's1',
        reason: 'x',
        confirmWarnings: false,
      );
      final error = result.errorOrNull!;
      expect(error.failure, isA<ServerFailure>());
      expect(error.failure.code, kErrAbsenceConfirmRequired);
      expect(error.stats?.monthAbsences, 3);
      expect(error.confirmStats?.warnings, hasLength(2));
    });

    test('createRequest should keep 422 code without stats', () async {
      final (repo, _) = _repo(422, {
        'code': 'ERR_SESSION_ALREADY_STARTED',
        'message': 'Buổi học đã bắt đầu',
      });
      final result = await repo.createRequest(
        sessionId: 's1',
        reason: 'x',
        confirmWarnings: false,
      );
      final error = result.errorOrNull!;
      expect(error.failure.code, kErrSessionAlreadyStarted);
      expect((error.failure as ServerFailure).statusCode, 422);
      expect(error.stats, isNull);
      expect(error.confirmStats, isNull);
    });

    test(
      'getRequests should parse requester_role and server page_size',
      () async {
        final (repo, http) = _repo(200, {
          'message': 'success',
          'data': {
            'items': [
              _item(),
              _item(id: 'r2', role: 'PARENT', status: 'approved'),
            ],
            'total': 75,
            'page': 2,
            'page_size': 50,
          },
        });
        final result = await repo.getRequests(
          page: 2,
          pageSize: 100,
          status: AbsenceRequestStatus.pending,
        );
        final req = http.requests.single;
        expect(req.path, '/api/student/absence-requests');
        expect(req.queryParameters, {
          'page': 2,
          'page_size': 100,
          'status': 'pending',
        });
        final page = result.valueOrNull!;
        expect(page.items.map((r) => r.requesterRole), [
          AbsenceRequesterRole.student,
          AbsenceRequesterRole.parent,
        ]);
        expect(page.items[0].canStudentCancel, isTrue);
        expect(page.items[0].absenceStats?.classSessions, 8);
        expect(page.items[1].canStudentCancel, isFalse);
        expect(page.items[1].parentName, 'Nguyễn Văn Hùng');
        expect(page.items[1].absenceStats, isNull);
        // 2 * 50 >= 75 → hết trang
        expect(page.pageSize, 50);
        expect(page.hasMore, isFalse);
      },
    );

    test('cancelRequest should post to cancel route', () async {
      final (repo, http) = _repo(200, {
        'message': 'success',
        'data': _item(status: 'cancelled'),
      });
      final result = await repo.cancelRequest('r1');
      expect(http.requests.single.method, 'POST');
      expect(
        http.requests.single.path,
        '/api/student/absence-requests/r1/cancel',
      );
      expect(result.valueOrNull?.status, AbsenceRequestStatus.cancelled);
    });
  });

  group('ChildAbsenceRepositoryImpl confirm_warnings', () {
    (ChildAbsenceRepositoryImpl, _Adapter) parentRepo(int status, Object body) {
      final adapter = _Adapter(status, body);
      final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
        ..httpClientAdapter = adapter;
      return (ChildAbsenceRepositoryImpl(ParentAbsenceApiClient(dio)), adapter);
    }

    test('should omit confirm_warnings when null, send it when set', () async {
      final (omit, omitHttp) = parentRepo(201, {
        'message': 'success',
        'data': _item(role: 'PARENT'),
      });
      await omit.createRequest('k1', sessionId: 's1', reason: 'Ốm');
      expect(
        (omitHttp.requests.single.data as Map).containsKey('confirm_warnings'),
        isFalse,
      );
      final (send, sendHttp) = parentRepo(201, {
        'message': 'success',
        'data': _item(role: 'PARENT'),
      });
      await send.createRequest(
        'k1',
        sessionId: 's1',
        reason: 'Ốm',
        confirmWarnings: true,
      );
      expect(sendHttp.requests.single.data, {
        'session_id': 's1',
        'reason': 'Ốm',
        'confirm_warnings': true,
      });
    });

    test('preview should call parent route', () async {
      final (repo, http) = parentRepo(200, {
        'message': 'success',
        'data': {'session_id': 's1', 'absence_stats': _stats},
      });
      final result = await repo.preview('k1', 's1');
      expect(
        http.requests.single.path,
        '/api/parent/children/k1/absence-requests/preview',
      );
      expect(http.requests.single.queryParameters, {'session_id': 's1'});
      expect(result.valueOrNull?.stats.hasWarnings, isTrue);
    });
  });
}
