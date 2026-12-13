import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/network/certificate_pinning.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_error_mapper.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/l10n/app_localizations.dart';

DioException _dio(int status, Object? body) {
  final options = RequestOptions(path: '/x');
  return DioException(
    requestOptions: options,
    response: Response(requestOptions: options, statusCode: status, data: body),
  );
}

DioException _bare(DioExceptionType type) => DioException(
  requestOptions: RequestOptions(path: '/x'),
  type: type,
);

// Mọi case của teacher_error_message_test.dart + các nhánh còn lại
final _cases = <String, Object>{
  'human message over raw error': _dio(400, {
    'message': 'Lớp đã đủ sĩ số',
    'error': 'pq: duplicate',
  }),
  'known code sent as message': _dio(409, {
    'message': 'LIVESTREAM_STATE_CONFLICT',
    'error': 'livestream state conflict: buổi học đã bắt đầu',
  }),
  'known code in code': _dio(403, {
    'code': 'PLATFORM_FEE_EXPIRED',
    'message': 'x',
  }),
  'validator dump': _dio(400, {
    'error':
        "Key: 'CreateExerciseDTO.MemoryLimit' Error:Field validation "
        "for 'MemoryLimit' failed on the 'min' tag",
  }),
  'lowercase Go error': _dio(400, {'error': 'invalid character x'}),
  'StateError text': StateError('Lớp chỉ đọc'),
  'known code in error': _dio(409, {
    'message': 'Lớp đã lưu trữ',
    'error': 'CLASS_ARCHIVED',
  }),
  'unknown code 409': _dio(409, {'message': 'already recorded'}),
  'errors list vi message': _dio(422, {
    'errors': [
      {'field': 'name', 'message': 'Tên không được trống'},
    ],
  }),
  'errors list field only': _dio(422, {
    'errors': [
      {'field': 'name', 'message': 'required'},
    ],
  }),
  'errors list no field': _dio(400, {
    'errors': [
      {'message': 'bad'},
    ],
  }),
  'errors list not map': _dio(400, {
    'errors': ['x'],
    'message': 'Sai dữ liệu',
  }),
  'English human message': _dio(400, {'message': 'Class is full'}),
  'generic message': _dio(404, {'message': 'not found'}),
  '500 hides human message': _dio(500, {'message': 'Lớp đã đủ sĩ số'}),
  '500 known code': _dio(500, {'code': 'RATE_LIMITED'}),
  'live start unreachable 503': _dio(503, {
    'code': 'ERR_LIVE_UNAVAILABLE',
    'reason': 'LIVEKIT_UNREACHABLE',
  }),
  'live room failed 502': _dio(502, {'code': 'ERR_LIVE_ROOM_FAILED'}),
  '401': _dio(401, null),
  '403': _dio(403, 'forbidden'),
  '404': _dio(404, {}),
  '413': _dio(413, null),
  '418': _dio(418, null),
  '502': _dio(502, null),
  'connection timeout': _bare(DioExceptionType.connectionTimeout),
  'send timeout': _bare(DioExceptionType.sendTimeout),
  'receive timeout': _bare(DioExceptionType.receiveTimeout),
  'connection error': _bare(DioExceptionType.connectionError),
  'bad certificate': _bare(DioExceptionType.badCertificate),
  'cancel': _bare(DioExceptionType.cancel),
  'unknown dio': _bare(DioExceptionType.unknown),
  'timeout with response body': DioException(
    requestOptions: RequestOptions(path: '/x'),
    type: DioExceptionType.receiveTimeout,
    response: Response(
      requestOptions: RequestOptions(path: '/x'),
      statusCode: 400,
      data: {'error': 'oops'},
    ),
  ),
  for (final code in TeacherErrorCode.values)
    'TeacherFormatException ${code.name}': TeacherFormatException(code),
  'FormatException': const FormatException('Dữ liệu sai'),
  'FormatException empty': const FormatException(''),
  'StateError empty': StateError(''),
  'other error': Exception('boom'),
  'string error': 'boom',
};

void main() {
  for (final locale in const [Locale('vi'), Locale('en')]) {
    final l10n = lookupAppLocalizations(locale);
    group('teacherFailureMessage parity (${locale.languageCode})', () {
      _cases.forEach((name, error) {
        test('should match teacherErrorMessage: $name', () {
          expect(
            teacherFailureMessage(teacherFailureOf(error), l10n: l10n),
            teacherErrorMessage(error, l10n: l10n),
          );
        });
      });
    });
  }

  group('live start errors', () {
    final l10n = lookupAppLocalizations(const Locale('vi'));

    test('should explain LiveKit unreachable on 503', () {
      final error = _dio(503, {
        'code': 'ERR_LIVE_UNAVAILABLE',
        'reason': 'LIVEKIT_UNREACHABLE',
      });
      expect(
        teacherFailureMessage(teacherFailureOf(error), l10n: l10n),
        l10n.teacherErrorLiveUnavailable,
      );
    });

    test('should explain room creation failure on 502', () {
      final error = _dio(502, {'code': 'ERR_LIVE_ROOM_FAILED'});
      expect(
        teacherFailureMessage(teacherFailureOf(error), l10n: l10n),
        l10n.teacherErrorLiveRoomFailed,
      );
    });
  });

  group('teacherFailureOf', () {
    test('should map certificate pin mismatch to badCertificate', () {
      final failure = teacherFailureOf(
        DioException(
          requestOptions: RequestOptions(path: '/classes'),
          error: const CertificatePinningException('api.example.com'),
        ),
      );
      expect(failure, isA<NetworkFailure>());
      expect(
        (failure as NetworkFailure).kind,
        NetworkFailureKind.badCertificate,
      );
    });

    test('should map dio response to ServerFailure with backend code', () {
      final failure = teacherFailureOf(
        _dio(409, {'code': 'CLASS_ARCHIVED', 'error': 'archived'}),
      );
      expect(failure, isA<ServerFailure>());
      failure as ServerFailure;
      expect(failure.code, 'CLASS_ARCHIVED');
      expect(failure.statusCode, 409);
      expect(failure.detail, 'archived');
    });

    test('should keep validation hint in errors', () {
      final failure =
          teacherFailureOf(
                _dio(422, {
                  'errors': [
                    {'field': 'name', 'message': 'required'},
                  ],
                }),
              )
              as ServerFailure;
      expect(failure.errors, const [
        ValidationError(field: 'name', message: 'required'),
      ]);
    });

    test('should map timeout and connection errors to NetworkFailure', () {
      final timeout = teacherFailureOf(_bare(DioExceptionType.receiveTimeout));
      expect(timeout, isA<NetworkFailure>());
      expect((timeout as NetworkFailure).kind, NetworkFailureKind.timeout);
      final offline = teacherFailureOf(_bare(DioExceptionType.connectionError));
      expect((offline as NetworkFailure).kind, NetworkFailureKind.connection);
    });

    test('should map TeacherFormatException to teacher.<name> code', () {
      final failure = teacherFailureOf(
        TeacherFormatException(TeacherErrorCode.noNewSession),
      );
      expect(failure, const ServerFailure(code: 'teacher.noNewSession'));
    });

    test('should map other errors to UnknownFailure', () {
      expect(teacherFailureOf(Exception('x')), const UnknownFailure());
    });
  });

  group('teacherGuard', () {
    test('should wrap value in success', () async {
      final result = await teacherGuard(() async => 42);
      expect(result.valueOrNull, 42);
    });

    test('should wrap thrown error in failure', () async {
      final result = await teacherGuard<int>(() async => throw _dio(404, {}));
      expect(result.isFailure, isTrue);
      expect(
        result.errorOrNull,
        isA<ServerFailure>().having((f) => f.statusCode, 'status', 404),
      );
      expect(result, isA<FailureResult<int, Failure>>());
    });
  });
}
