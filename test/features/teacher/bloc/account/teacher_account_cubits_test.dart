import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/account/teacher_applicant_cubit.dart';
import 'package:study/features/teacher/bloc/account/teacher_earnings_cubit.dart';
import 'package:study/features/teacher/bloc/account/teacher_professional_profile_cubit.dart';
import 'package:study/features/teacher/bloc/account/teacher_reminders_cubit.dart';
import 'package:study/features/teacher/bloc/account/teacher_wallet_detail_cubit.dart';
import 'package:study/features/teacher/data/account_api.dart';
import 'package:study/features/teacher/data/models/teacher_withdrawal_input.dart';
import 'package:study/features/teacher/repository/teacher_account_repository.dart';

class _Account extends Mock implements TeacherAccountRepository {}

const _input = TeacherWithdrawalInput(amount: '100000');
const _forbidden = ServerFailure(statusCode: 403, code: 'ERR_FORBIDDEN');
const _preview = UnknownFailure(
  'Dữ liệu mẫu chỉ dùng để xem giao diện, không lưu thay đổi.',
);

TeacherEarningsData _earnings({bool open = false}) => TeacherEarningsData(
  wallet: {'has_open_withdrawal': open, 'available_balance': '350000'},
  recent: const [],
);

void main() {
  late _Account account;

  setUpAll(() => registerFallbackValue(_input));

  setUp(() {
    account = _Account();
    when(
      () => account.earnings(),
    ).thenAnswer((_) async => Result.success(_earnings()));
  });

  group('TeacherEarningsCubit', () {
    test('timeout should lock, reload without open request unlocks', () async {
      when(
        () => account.requestWithdrawal(any()),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure.timeout()));
      final cubit = TeacherEarningsCubit(account: account);
      await cubit.load();
      final result = await cubit.withdraw(_input);
      expect(teacherWithdrawalUncertain(result!.errorOrNull!), isTrue);
      expect(cubit.state.uncertainNotice, isTrue);
      // Tải lại (tự chạy sau khi gửi) không thấy yêu cầu mở → mở khoá
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.uncertain, isFalse);
      expect(cubit.state.uncertainNotice, isTrue);
      expect(cubit.state.sending, isFalse);
      await cubit.close();
    });

    test(
      'uncertain stays locked while the wallet reports an open request',
      () async {
        when(() => account.requestWithdrawal(any())).thenAnswer(
          (_) async => const Result.failure(ServerFailure(statusCode: 502)),
        );
        when(
          () => account.earnings(),
        ).thenAnswer((_) async => Result.success(_earnings(open: true)));
        final cubit = TeacherEarningsCubit(account: account);
        await cubit.withdraw(_input);
        await Future<void>.delayed(Duration.zero);
        expect(cubit.state.uncertain, isTrue);
        // Đang khoá → không gửi thêm
        expect(await cubit.withdraw(_input), isNull);
        verify(() => account.requestWithdrawal(any())).called(1);
        await cubit.close();
      },
    );

    test('preview write should fail with preview text and not lock', () async {
      when(
        () => account.requestWithdrawal(any()),
      ).thenAnswer((_) async => const Result.failure(_preview));
      final cubit = TeacherEarningsCubit(account: account);
      final result = await cubit.withdraw(_input);
      expect(result!.errorOrNull, _preview);
      expect(cubit.state.uncertain, isFalse);
      expect(cubit.state.uncertainNotice, isFalse);
      await cubit.close();
    });
  });

  group('TeacherWalletDetailCubit', () {
    test('cancel should end in success or failure', () async {
      when(
        () => account.cancelWithdrawal('w1'),
      ).thenAnswer((_) async => const Result.success(null));
      final cubit = TeacherWalletDetailCubit(
        account: account,
        withdrawalId: 'w1',
      );
      await cubit.cancel();
      expect(cubit.state.isSuccess, isTrue);
      when(
        () => account.cancelWithdrawal('w1'),
      ).thenAnswer((_) async => const Result.failure(_forbidden));
      await cubit.cancel();
      expect(cubit.state.failure, _forbidden);
      await cubit.close();
    });
  });

  group('TeacherProfessionalProfileCubit', () {
    test('save should use the loaded id', () async {
      when(
        () => account.saveApplication(any(), any()),
      ).thenAnswer((_) async => const Result.success(null));
      final cubit = TeacherProfessionalProfileCubit(
        account: account,
        application: const {'id': 'p1'},
      );
      expect(cubit.state.application.hasData, isTrue);
      await cubit.save(const {'education': 'ĐH'});
      expect(cubit.state.submit.isSuccess, isTrue);
      verify(
        () => account.saveApplication('p1', const {'education': 'ĐH'}),
      ).called(1);
      await cubit.close();
    });

    test('preview save should keep the preview failure', () async {
      when(
        () => account.application(),
      ).thenAnswer((_) async => const Result.success({}));
      when(
        () => account.saveApplication(any(), any()),
      ).thenAnswer((_) async => const Result.failure(_preview));
      final cubit = TeacherProfessionalProfileCubit(account: account);
      await cubit.load();
      await cubit.save(const {});
      expect(cubit.state.submit.failure, _preview);
      expect(cubit.state.saving, isFalse);
      verify(() => account.saveApplication(null, const {})).called(1);
      await cubit.close();
    });
  });

  group('TeacherApplicantCubit', () {
    test('resubmit success reloads, failure is recorded', () async {
      when(
        () => account.application(),
      ).thenAnswer((_) async => const Result.success({'id': 'p1'}));
      when(
        () => account.resubmitApplication(),
      ).thenAnswer((_) async => const Result.success(null));
      final cubit = TeacherApplicantCubit(account: account);
      await cubit.load();
      await cubit.resubmit();
      verify(() => account.application()).called(2);
      when(
        () => account.resubmitApplication(),
      ).thenAnswer((_) async => const Result.failure(_forbidden));
      await cubit.resubmit();
      expect(cubit.state.error, _forbidden);
      expect(cubit.state.busy, isFalse);
      await cubit.close();
    });

    test('runExternal should record thrown errors', () async {
      final cubit = TeacherApplicantCubit(account: account);
      await cubit.runExternal(() async => throw const FormatException('x'));
      expect(cubit.state.error, isA<FormatException>());
      await cubit.close();
    });
  });

  group('TeacherRemindersCubit', () {
    setUp(() {
      when(() => account.reminderSettings()).thenAnswer(
        (_) async => const Result.success({
          'class': {
            'event_type': 'class',
            'remind_before_minutes': [15, 2000, 15],
            'is_enabled': true,
          },
        }),
      );
    });

    test('save should send valid minutes and keep local row', () async {
      when(
        () => account.saveReminder(
          eventType: any(named: 'eventType'),
          minutes: any(named: 'minutes'),
          channels: any(named: 'channels'),
          enabled: any(named: 'enabled'),
        ),
      ).thenAnswer((_) async => const Result.success(null));
      final cubit = TeacherRemindersCubit(account: account);
      await cubit.load();
      final row = cubit.state.rowOf('class')!;
      expect(await cubit.save(row, enabled: false), isTrue);
      verify(
        () => account.saveReminder(
          eventType: 'class',
          minutes: [15],
          channels: ['in_app'],
          enabled: false,
        ),
      ).called(1);
      expect(cubit.state.rowOf('class')!['is_enabled'], false);
      await cubit.close();
    });

    test('failed save (eg preview) should roll back', () async {
      when(
        () => account.saveReminder(
          eventType: any(named: 'eventType'),
          minutes: any(named: 'minutes'),
          channels: any(named: 'channels'),
          enabled: any(named: 'enabled'),
        ),
      ).thenAnswer((_) async => const Result.failure(_preview));
      final cubit = TeacherRemindersCubit(account: account);
      await cubit.load();
      final row = cubit.state.rowOf('class')!;
      expect(await cubit.save(row, enabled: false), isFalse);
      expect(cubit.state.local, isEmpty);
      expect(cubit.state.rowOf('class')!['is_enabled'], true);
      await cubit.close();
    });
  });
}
