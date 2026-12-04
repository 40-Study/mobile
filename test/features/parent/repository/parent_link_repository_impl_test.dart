import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:retrofit/retrofit.dart' hide Headers;
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/bloc/parent_link/parent_link_state.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';
import 'package:study/features/parent/presentation/children/parent_link_messages.dart';
import 'package:study/features/parent/repository/parent_link_repository_impl.dart';
import 'package:study/features/student/data/family_link_errors.dart';
import 'package:study/l10n/app_localizations.dart';

class _Api extends Mock implements ParentHomeApiClient {}

/// Fake HTTP ghi lại request để kiểm method/path thật của Retrofit client.
class _RecordingAdapter implements HttpClientAdapter {
  _RecordingAdapter(this.status, this.body);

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

HttpResponse<dynamic> _ok(Object? body, {int status = 200}) =>
    HttpResponse<dynamic>(
      body,
      Response<dynamic>(
        requestOptions: RequestOptions(),
        data: body,
        statusCode: status,
      ),
    );

DioException _http(int status, Object body) => DioException(
  requestOptions: RequestOptions(path: '/api/family/link-requests'),
  type: DioExceptionType.badResponse,
  response: Response<dynamic>(
    requestOptions: RequestOptions(),
    statusCode: status,
    data: body,
  ),
);

void main() {
  group('ParentLinkRepositoryImpl', () {
    late _Api api;
    late ParentLinkRepositoryImpl repo;

    setUp(() {
      api = _Api();
      repo = ParentLinkRepositoryImpl(apiClient: api);
    });

    test(
      'createRequest should send trimmed DTO body without empty message',
      () async {
        when(() => api.createLinkRequest(any())).thenAnswer(
          (_) async => _ok({
            'message': 'ok',
            'data': {
              'id': 'r1',
              'status': 'pending',
              'student_email': 'a@b.vn',
            },
          }, status: 201),
        );

        final result = await repo.createRequest(
          studentEmail: '  a@b.vn ',
          relationship: 'guardian',
          studentDateOfBirth: '2011-05-20',
          message: '   ',
        );

        expect(result.valueOrNull?.id, 'r1');
        verify(
          () => api.createLinkRequest({
            'student_email': 'a@b.vn',
            'relationship': 'guardian',
            'student_date_of_birth': '2011-05-20',
          }),
        ).called(1);
      },
    );

    test(
      'createRequest should keep backend status and code on 409 duplicate',
      () async {
        when(() => api.createLinkRequest(any())).thenThrow(
          _http(409, {
            'message':
                'Bạn đã gửi yêu cầu tới email này, vui lòng chờ con xác nhận.',
            'code': 'LINK_REQUEST_PENDING',
          }),
        );

        final result = await repo.createRequest(
          studentEmail: 'a@b.vn',
          relationship: 'parent',
          studentDateOfBirth: '2011-05-20',
        );

        final failure = result.errorOrNull! as ServerFailure;
        expect(failure.statusCode, 409);
        expect(failure.code, FamilyLinkErrorCode.pendingExists);
      },
    );

    test('getSentRequests should parse envelope data list', () async {
      when(() => api.getSentLinkRequests()).thenAnswer(
        (_) async => _ok({
          'message': 'success',
          'data': [
            {'id': 'r1', 'status': 'pending', 'student_email': 'a@b.vn'},
            {
              'id': 'r2',
              'status': 'accepted',
              'student_email': 'c@d.vn',
              'student': {'id': 's2', 'username': 'cd', 'email': 'c@d.vn'},
            },
          ],
        }),
      );

      final result = await repo.getSentRequests();

      final list = result.valueOrNull!;
      expect(list.map((r) => r.id), ['r1', 'r2']);
      expect(list.first.student, isNull);
      expect(list.last.student?.id, 's2');
    });

    test(
      'getSentRequests should return empty list when data is null',
      () async {
        when(
          () => api.getSentLinkRequests(),
        ).thenAnswer((_) async => _ok({'message': 'success', 'data': null}));

        final result = await repo.getSentRequests();

        expect(result.valueOrNull, isEmpty);
      },
    );

    test('cancelRequest should map 409 not pending failure', () async {
      when(() => api.cancelLinkRequest('r1')).thenThrow(
        _http(409, {'message': 'x', 'code': 'LINK_REQUEST_NOT_PENDING'}),
      );

      final result = await repo.cancelRequest('r1');

      expect(
        (result.errorOrNull! as ServerFailure).code,
        FamilyLinkErrorCode.requestNotPending,
      );
    });

    test('unlinkChild should send DELETE to child path', () async {
      final adapter = _RecordingAdapter(200, {'message': 'Đã huỷ liên kết.'});
      final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
        ..httpClientAdapter = adapter;
      final realRepo = ParentLinkRepositoryImpl(
        apiClient: ParentHomeApiClient(dio, baseUrl: 'https://api.test'),
      );

      final result = await realRepo.unlinkChild('c1');

      expect(result.errorOrNull, isNull);
      expect(adapter.requests, hasLength(1));
      final request = adapter.requests.single;
      expect(request.method, 'DELETE');
      expect(request.uri.path, '/api/family/children/c1');
      expect(request.data, isNull);
    });

    test('unlinkChild should map real 404 LINK_NOT_FOUND response', () async {
      final adapter = _RecordingAdapter(404, {
        'message': 'Không tìm thấy liên kết đang hoạt động.',
        'code': 'LINK_NOT_FOUND',
      });
      final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
        ..httpClientAdapter = adapter;
      final realRepo = ParentLinkRepositoryImpl(
        apiClient: ParentHomeApiClient(dio, baseUrl: 'https://api.test'),
      );

      final result = await realRepo.unlinkChild('c1');
      final failure = result.errorOrNull! as ServerFailure;

      expect(failure.code, FamilyLinkErrorCode.linkNotFound);
      expect(failure.statusCode, 404);
    });

    test('unlinkChild should keep LINK_NOT_FOUND code from 404', () async {
      when(() => api.unlinkChild('c1')).thenThrow(
        _http(404, {
          'message': 'Không tìm thấy liên kết đang hoạt động.',
          'code': 'LINK_NOT_FOUND',
        }),
      );

      final result = await repo.unlinkChild('c1');
      final failure = result.errorOrNull! as ServerFailure;

      expect(failure.code, FamilyLinkErrorCode.linkNotFound);
      expect(failure.statusCode, 404);
    });
  });

  group('parentLinkSubmitErrorMessage', () {
    final vi = lookupAppLocalizations(const Locale('vi'));
    final en = lookupAppLocalizations(const Locale('en'));
    String msg(
      int status,
      Map<String, dynamic> body, {
      AppLocalizations? l10n,
    }) => (l10n ?? vi).parentLinkSubmitErrorMessage(
      ParentLinkState(
        submitFailure: familyLinkFailureFrom(_http(status, body)),
      ),
    )!;

    test('should map STUDENT_NOT_FOUND code to l10n on vi', () {
      expect(
        msg(404, {
          'message': 'Không tìm thấy tài khoản học sinh với email này.',
          'code': 'STUDENT_NOT_FOUND',
        }),
        vi.studentFamilyErrorStudentNotFound,
      );
    });

    test('should use code default when 409 body has no message', () {
      expect(
        msg(409, {'code': 'LINK_ALREADY_ACTIVE'}),
        'Bạn đã liên kết với học sinh này.',
      );
    });

    test('should show English code message even if backend sent Vietnamese', () {
      expect(
        msg(429, {
          'message': 'Bạn đã gửi tối đa 10 yêu cầu liên kết trong 24 giờ.',
          'code': 'LINK_REQUEST_DAILY_LIMIT',
        }, l10n: en),
        "You've reached the maximum number of link requests in 24 hours. Please try again later.",
      );
    });

    test('should show English send rate limit for 429 without code', () {
      expect(
        msg(429, {'error': 'Too many', 'retry_after': 3000}, l10n: en),
        "You've sent too many link requests. Please try again later.",
      );
      expect(
        msg(429, {'error': 'Too many'}),
        'Bạn đã gửi quá nhiều yêu cầu liên kết. Vui lòng thử lại sau.',
      );
    });

    test('should show English session expired for 401', () {
      expect(
        msg(401, {'error': 'unauthorized'}, l10n: en),
        'Your session has expired, please sign in again.',
      );
    });

    test('should show l10n for 403 PARENT_ROLE_REQUIRED', () {
      expect(
        msg(403, {'code': 'PARENT_ROLE_REQUIRED'}),
        'Chỉ tài khoản phụ huynh mới gửi được yêu cầu liên kết.',
      );
      expect(
        msg(403, {'code': 'PARENT_ROLE_REQUIRED'}, l10n: en),
        'Only parent accounts can send link requests.',
      );
    });

    test('should hide server detail on 500', () {
      expect(
        msg(500, {'message': 'pq: duplicate', 'code': 'INTERNAL_ERROR'}),
        vi.parentLinkSendFailed,
      );
    });
  });
}
