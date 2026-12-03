import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/network/dio_error_mapper.dart';

void main() {
  group('DioErrorMapper', () {
    test('maps transport errors without a response', () {
      for (final type in [
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
      ]) {
        expect(
          DioErrorMapper.map(
            DioException(requestOptions: RequestOptions(), type: type),
          ),
          isA<NetworkFailure>(),
        );
      }
      expect(
        DioErrorMapper.map(
          DioException(
            requestOptions: RequestOptions(),
            type: DioExceptionType.connectionError,
          ),
        ),
        isA<NetworkFailure>(),
      );
      expect(
        DioErrorMapper.map(
          DioException(
            requestOptions: RequestOptions(),
            type: DioExceptionType.cancel,
          ),
        ),
        isA<UnknownFailure>(),
      );
    });

    test('maps auth and validation response edge cases', () {
      Failure mapResponse(int status, Object? body) => DioErrorMapper.map(
        DioException(
          requestOptions: RequestOptions(),
          type: DioExceptionType.badResponse,
          response: Response<dynamic>(
            requestOptions: RequestOptions(),
            statusCode: status,
            data: body,
          ),
        ),
      );

      expect(mapResponse(401, null), isA<UnauthorizedFailure>());
      final malformed = mapResponse(422, ['unexpected']) as ServerFailure;
      expect(malformed.statusCode, 422);
      expect(malformed.message, 'Dữ liệu không hợp lệ');
      expect(malformed.errors, isNull);

      final validation =
          mapResponse(422, {
                'message': 'Invalid input',
                'code': 'VALIDATION_ERROR',
                'errors': [
                  {'param': 'email', 'message': 'Required'},
                  'Malformed validation entry',
                ],
              })
              as ServerFailure;
      expect(validation.message, 'Invalid input');
      expect(validation.code, 'VALIDATION_ERROR');
      expect(validation.errors, const [
        ValidationError(field: 'email', message: 'Required'),
        ValidationError(field: '', message: 'Malformed validation entry'),
      ]);

      expect(mapResponse(503, null), isA<ServerFailure>());
      expect((mapResponse(503, null) as ServerFailure).statusCode, 503);
    });

    test('reads normalized {code, message} body and keeps legacy error', () {
      Failure mapResponse(int status, Object? body) => DioErrorMapper.map(
        DioException(
          requestOptions: RequestOptions(),
          type: DioExceptionType.badResponse,
          response: Response<dynamic>(
            requestOptions: RequestOptions(),
            statusCode: status,
            data: body,
          ),
        ),
      );

      // Shape middleware error_response_format.go: câu cũ dời sang `error`
      final conflict =
          mapResponse(409, {
                'code': 'ERR_CONFLICT',
                'message': _conflictMessage,
                'error': 'course already in cart',
              })
              as ServerFailure;
      expect(conflict.code, 'ERR_CONFLICT');
      expect(conflict.message, _conflictMessage);
      expect(conflict.detail, 'course already in cart');

      final validation =
          mapResponse(400, {
                'code': 'ERR_VALIDATION',
                'message': 'Email không hợp lệ.',
                'errors': [
                  {
                    'field': 'email',
                    'tag': 'email',
                    'message': 'Email không hợp lệ.',
                  },
                ],
              })
              as ServerFailure;
      expect(validation.errors, const [
        ValidationError(field: 'email', message: 'Email không hợp lệ.'),
      ]);
      expect(validation.detail, isNull);

      // 429 RateLimiter không có code/message → vẫn đọc `error`
      final limited =
          mapResponse(429, {'error': 'Too many requests', 'retry_after': 30})
              as ServerFailure;
      expect(limited.code, isNull);
      expect(limited.message, 'Too many requests');
    });
  });
}

const _conflictMessage =
    'Thao tác xung đột với dữ liệu hiện có. Hãy tải lại rồi thử lại.';
