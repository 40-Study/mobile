import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/earnings/teacher_wallet_detail_screen.dart';
import 'package:study/l10n/app_localizations.dart';

DioException _dio(int status, Object? body) {
  final options = RequestOptions(path: '/x');
  return DioException(
    requestOptions: options,
    response: Response(requestOptions: options, statusCode: status, data: body),
  );
}

void main() {
  final vi = lookupAppLocalizations(const Locale('vi'));

  group('teacherErrorMessage', () {
    test('should prefer human message over raw error', () {
      expect(
        teacherErrorMessage(
          _dio(400, {'message': 'Lớp đã đủ sĩ số', 'error': 'pq: duplicate'}),
          l10n: vi,
        ),
        'Lớp đã đủ sĩ số',
      );
    });

    test('should map known codes even when sent as message', () {
      expect(
        teacherErrorMessage(
          _dio(409, {
            'message': 'LIVESTREAM_STATE_CONFLICT',
            'error': 'livestream state conflict: buổi học đã bắt đầu',
          }),
          l10n: vi,
        ),
        vi.teacherErrorLiveStateConflict,
      );
      expect(
        teacherErrorMessage(
          _dio(403, {'code': 'PLATFORM_FEE_EXPIRED', 'message': 'x'}),
          l10n: vi,
        ),
        vi.teacherErrorPlatformFeeExpired,
      );
    });

    test('should hide validator dumps behind a field hint', () {
      final text = teacherErrorMessage(
        _dio(400, {
          'error':
              "Key: 'CreateExerciseDTO.MemoryLimit' Error:Field validation "
              "for 'MemoryLimit' failed on the 'min' tag",
        }),
        l10n: vi,
      );
      expect(text, vi.teacherErrorValidationField('MemoryLimit'));
      expect(text, isNot(contains('Key:')));
    });

    test('should not leak lowercase Go errors', () {
      expect(
        teacherErrorMessage(
          _dio(400, {'error': 'invalid character x'}),
          l10n: vi,
        ),
        vi.teacherErrorValidation,
      );
    });

    test('should surface StateError text', () {
      expect(
        teacherErrorMessage(StateError('Lớp chỉ đọc'), l10n: vi),
        'Lớp chỉ đọc',
      );
    });
  });

  group('teacherErrorCode', () {
    test('should read code from code, error or message', () {
      expect(
        teacherErrorCode(_dio(409, {'code': 'CLASS_ARCHIVED'})),
        'CLASS_ARCHIVED',
      );
      expect(
        teacherErrorCode(
          _dio(409, {'message': 'Lớp đã lưu trữ', 'error': 'CLASS_ARCHIVED'}),
        ),
        'CLASS_ARCHIVED',
      );
      expect(
        teacherErrorCode(_dio(409, {'message': 'already recorded'})),
        isNull,
      );
    });
  });

  group('teacherTxKind', () {
    test('should treat expense as refund and only completed as income', () {
      expect(
        teacherTxKind({'type': 'expense', 'status': 'refunded'}),
        TeacherTxKind.refund,
      );
      expect(
        teacherTxKind({'type': 'income', 'status': 'completed'}),
        TeacherTxKind.income,
      );
      expect(
        teacherTxKind({'type': 'income', 'status': 'pending'}),
        TeacherTxKind.pending,
      );
      expect(
        teacherTxKind({'type': 'income', 'status': 'cancelled'}),
        TeacherTxKind.pending,
      );
    });
  });
}
