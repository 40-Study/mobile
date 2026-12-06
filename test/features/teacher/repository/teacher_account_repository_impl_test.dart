import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/teacher/bloc/account/teacher_earnings_cubit.dart';
import 'package:study/features/teacher/data/models/teacher_withdrawal_input.dart';
import 'package:study/features/teacher/data/teacher_preview_api.dart';
import 'package:study/features/teacher/repository/teacher_account_repository_impl.dart';

import '_teacher_api_mock.dart';

const _previewWrite =
    'Dữ liệu mẫu chỉ dùng để xem giao diện, không lưu thay đổi.';

void main() {
  late MockTeacherApi api;
  late TeacherAccountRepositoryImpl repo;

  setUp(() {
    api = MockTeacherApi();
    repo = TeacherAccountRepositoryImpl(api);
  });

  group('TeacherAccountRepositoryImpl', () {
    test('requestWithdrawal should post the amount string', () async {
      api.whenPost('/wallet/teacher/withdrawals').thenAnswer((_) async => {});
      final result = await repo.requestWithdrawal(
        const TeacherWithdrawalInput(amount: '100000'),
      );
      expect(result.isSuccess, isTrue);
      verify(
        () =>
            api.post('/wallet/teacher/withdrawals', data: {'amount': '100000'}),
      ).called(1);
    });

    test('withdraw timeout should be uncertain, 4xx should not', () async {
      api
          .whenPost('/wallet/teacher/withdrawals')
          .thenThrow(teacherDioError(503, null));
      final down = await repo.requestWithdrawal(
        const TeacherWithdrawalInput(amount: '1'),
      );
      expect(teacherWithdrawalUncertain(down.errorOrNull!), isTrue);
      api
          .whenPost('/wallet/teacher/withdrawals')
          .thenThrow(teacherDioError(400, {'code': 'INSUFFICIENT'}));
      final rejected = await repo.requestWithdrawal(
        const TeacherWithdrawalInput(amount: '1'),
      );
      expect(teacherWithdrawalUncertain(rejected.errorOrNull!), isFalse);
    });

    test('updateBankInfo should put the three bank fields', () async {
      when(
        () => api.put(any(), data: any<dynamic>(named: 'data')),
      ).thenAnswer((_) async => {});
      await repo.updateBankInfo(
        bankName: 'VCB',
        accountNumber: '0123',
        accountName: 'AN',
      );
      verify(
        () => api.put(
          '/wallet/teacher/bank-info',
          data: {
            'bank_name': 'VCB',
            'bank_account_number': '0123',
            'bank_account_name': 'AN',
          },
        ),
      ).called(1);
    });

    test('walletPage should send type only for transactions', () async {
      api.whenGet().thenAnswer((_) async => {'data': <String, dynamic>{}});
      await repo.walletPage(withdrawals: false, page: 2, type: 'refund');
      await repo.walletPage(withdrawals: true, page: 1, type: 'refund');
      final calls = verify(
        () => api.get(captureAny(), query: captureAny(named: 'query')),
      ).captured;
      expect(calls[0], '/wallet/teacher/transactions');
      expect(calls[1], {'page': 2, 'limit': 20, 'type': 'refund'});
      expect(calls[2], '/wallet/teacher/withdrawals');
      expect(calls[3], {'page': 1, 'limit': 20});
    });

    test('application 404 should be an empty map', () async {
      api.whenGet('/teacher-profiles/me').thenThrow(teacherDioError(404, {}));
      final result = await repo.application();
      expect(result.valueOrNull, isEmpty);
    });

    test('saveApplication should POST new and PUT existing', () async {
      api.whenPost('/teacher-profiles').thenAnswer((_) async => {});
      when(
        () => api.put(any(), data: any<dynamic>(named: 'data')),
      ).thenAnswer((_) async => {});
      await repo.saveApplication(null, {'education': 'ĐH'});
      await repo.saveApplication('p1', {'education': 'ĐH'});
      verify(
        () => api.post('/teacher-profiles', data: {'education': 'ĐH'}),
      ).called(1);
      verify(
        () => api.put('/teacher-profiles/p1', data: {'education': 'ĐH'}),
      ).called(1);
    });

    test('reminderSettings should fill missing types with defaults', () async {
      api
          .whenGet('/reminders/settings')
          .thenAnswer(
            (_) async => {
              'data': [
                {'event_type': 'class', 'is_enabled': false},
              ],
            },
          );
      final rows = (await repo.reminderSettings()).valueOrNull!;
      expect(rows.keys, ['class', 'livestream', 'assignment', 'quiz']);
      expect(rows['class']!['is_enabled'], false);
      expect(rows['quiz']!['remind_before_minutes'], [15]);
    });

    test('preview should block every write with the preview text', () async {
      final preview = TeacherAccountRepositoryImpl(TeacherPreviewApi());
      final results = [
        await preview.requestWithdrawal(
          const TeacherWithdrawalInput(amount: '100000'),
        ),
        await preview.cancelWithdrawal('w1'),
        await preview.updateBankInfo(
          bankName: 'A',
          accountNumber: '1',
          accountName: 'B',
        ),
        await preview.saveApplication(null, const {}),
        await preview.resubmitApplication(),
        await preview.saveReminder(
          eventType: 'class',
          minutes: const [15],
          channels: const ['in_app'],
          enabled: true,
        ),
      ];
      for (final result in results) {
        expect(result.errorOrNull, const UnknownFailure(_previewWrite));
        // Không phải lỗi mạng → không khoá rút tiền
        expect(teacherWithdrawalUncertain(result.errorOrNull!), isFalse);
      }
    });
  });
}
