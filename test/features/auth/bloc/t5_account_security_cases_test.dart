@Timeout(Duration(seconds: 60))
library;

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/features/auth/bloc/account/account_cubit.dart';
import 'package:study/features/auth/bloc/account/account_state.dart';
import 'package:study/features/auth/bloc/auth_error_reason.dart';
import 'package:study/features/auth/bloc/security/security_cubit.dart';
import 'package:study/features/auth/bloc/security/security_state.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/repository/auth_repository.dart';

class _Auth extends Mock implements AuthRepository {}

void main() {
  const user = UserModel(id: 'student', fullName: 'Tên ban đầu');
  const device = DeviceModel(deviceId: 'device', deviceName: 'QA phone');
  const info = DeviceInfoModel(deviceId: 'qa', deviceName: 'QA', os: 'Android');
  late _Auth auth;
  setUp(() => auth = _Auth());
  group('AccountCubit', () {
    test('should ignore account updates before loading a user', () async {
      final cubit = AccountCubit(authRepository: auth);
      addTearDown(cubit.close);
      await cubit.updateAccount(fullName: 'Tên mới');
      expect(cubit.state, isA<AccountInitial>());
      verifyNever(() => auth.updateMe(fullName: any(named: 'fullName')));
    });
    test(
      'should preserve user and allow retry after failed account update',
      () async {
        when(auth.getMe).thenAnswer((_) async => user);
        when(
          () => auth.updateMe(fullName: 'Tên mới'),
        ).thenThrow(Exception('network'));
        final cubit = AccountCubit(authRepository: auth);
        addTearDown(cubit.close);
        await cubit.loadAccount();
        await cubit.updateAccount(fullName: 'Tên mới');
        expect((cubit.state as AccountFailure).user, user);
        when(
          () => auth.updateMe(fullName: 'Tên mới'),
        ).thenAnswer((_) async => user.copyWith(fullName: 'Tên mới'));
        await cubit.updateAccount(fullName: 'Tên mới');
        expect((cubit.state as AccountUpdateSuccess).user.fullName, 'Tên mới');
        verify(() => auth.updateMe(fullName: 'Tên mới')).called(2);
      },
    );
    test(
      'should reject an empty uploaded URL before updating the account',
      () async {
        when(auth.getMe).thenAnswer((_) async => user);
        when(
          () => auth.uploadFile('/qa/avatar.png'),
        ).thenAnswer((_) async => '');
        final cubit = AccountCubit(authRepository: auth);
        addTearDown(cubit.close);
        await cubit.loadAccount();
        await cubit.updateAccount(avatarPath: '/qa/avatar.png');
        expect((cubit.state as AccountFailure).user, user);
        verifyNever(() => auth.updateMe(avatarUrl: any(named: 'avatarUrl')));
      },
    );
    test('should upload avatar and save it with profile fields', () async {
      when(auth.getMe).thenAnswer((_) async => user);
      when(
        () => auth.uploadFile('/qa/avatar.png'),
      ).thenAnswer((_) async => 'https://cdn/avatar.png');
      when(
        () => auth.updateMe(
          fullName: 'Tên mới',
          avatarUrl: 'https://cdn/avatar.png',
        ),
      ).thenAnswer((_) async => user.copyWith(fullName: 'Tên mới'));
      final cubit = AccountCubit(authRepository: auth);
      addTearDown(cubit.close);
      await cubit.loadAccount();
      await cubit.updateAccount(
        fullName: 'Tên mới',
        avatarPath: '/qa/avatar.png',
      );
      expect(cubit.state, isA<AccountUpdateSuccess>());
      verify(
        () => auth.updateMe(
          fullName: 'Tên mới',
          avatarUrl: 'https://cdn/avatar.png',
        ),
      ).called(1);
    });
    test(
      'should block duplicate account writes while the first is pending',
      () async {
        final pending = Completer<UserModel>();
        when(auth.getMe).thenAnswer((_) async => user);
        when(
          () => auth.updateMe(fullName: 'Tên mới'),
        ).thenAnswer((_) => pending.future);
        final cubit = AccountCubit(authRepository: auth);
        addTearDown(cubit.close);
        await cubit.loadAccount();
        final first = cubit.updateAccount(fullName: 'Tên mới');
        await cubit.updateAccount(fullName: 'Tên mới');
        verify(() => auth.updateMe(fullName: 'Tên mới')).called(1);
        pending.complete(user.copyWith(fullName: 'Tên mới'));
        await first;
      },
    );
    test('should discard a stale account load after a newer load', () async {
      final old = Completer<UserModel>();
      var calls = 0;
      when(auth.getMe).thenAnswer(
        (_) =>
            ++calls == 1 ? old.future : Future.value(user.copyWith(id: 'new')),
      );
      final cubit = AccountCubit(authRepository: auth);
      addTearDown(cubit.close);
      final first = cubit.loadAccount();
      await cubit.loadAccount();
      old.complete(user);
      await first;
      expect((cubit.state as AccountLoaded).user.id, 'new');
    });
  });
  group('SecurityCubit', () {
    void stubLists() {
      when(auth.getDevices).thenAnswer((_) async => [device]);
      when(auth.getLinkedAccounts).thenAnswer((_) async => []);
    }

    test('should preserve devices after a failed password change', () async {
      stubLists();
      when(
        () => auth.changePassword(
          oldPassword: 'Old-QA-123',
          newPassword: 'New-QA-123',
          confirmPassword: 'New-QA-123',
          deviceInfo: info,
          revokeOthers: true,
        ),
      ).thenThrow(Exception('400'));
      final cubit = SecurityCubit(authRepository: auth);
      addTearDown(cubit.close);
      await cubit.loadDevices();
      await cubit.changePassword(
        oldPassword: 'Old-QA-123',
        newPassword: 'New-QA-123',
        confirmPassword: 'New-QA-123',
        deviceInfo: info,
        revokeOthers: true,
      );
      expect((cubit.state as SecurityFailure).devices, [device]);
      expect(
        (cubit.state as SecurityFailure).reason,
        AuthErrorReason.wrongOldPassword,
      );
      verify(
        () => auth.changePassword(
          oldPassword: 'Old-QA-123',
          newPassword: 'New-QA-123',
          confirmPassword: 'New-QA-123',
          deviceInfo: info,
          revokeOthers: true,
        ),
      ).called(1);
    });
    test('should preserve devices after logout-all fails', () async {
      stubLists();
      when(auth.logoutAll).thenThrow(Exception('network'));
      final cubit = SecurityCubit(authRepository: auth);
      addTearDown(cubit.close);
      await cubit.loadDevices();
      await cubit.logoutAllDevices();
      expect((cubit.state as SecurityFailure).devices, [device]);
      verify(auth.logoutAll).called(1);
    });
    for (final fail in [false, true]) {
      test('should not emit after close when password change '
          '${fail ? 'fails' : 'succeeds'} late', () async {
        final pending = Completer<void>();
        when(
          () => auth.changePassword(
            oldPassword: 'Old-QA-123',
            newPassword: 'New-QA-123',
            confirmPassword: 'New-QA-123',
            deviceInfo: info,
          ),
        ).thenAnswer((_) => pending.future);
        final cubit = SecurityCubit(authRepository: auth);
        final call = cubit.changePassword(
          oldPassword: 'Old-QA-123',
          newPassword: 'New-QA-123',
          confirmPassword: 'New-QA-123',
          deviceInfo: info,
        );
        // Back khỏi màn khi request còn chờ
        await cubit.close();
        fail ? pending.completeError(Exception('400')) : pending.complete();
        await expectLater(call, completes);
      });
    }
    test('should block concurrent password changes', () async {
      final pending = Completer<void>();
      var calls = 0;
      when(
        () => auth.changePassword(
          oldPassword: 'Old-QA-123',
          newPassword: 'New-QA-123',
          confirmPassword: 'New-QA-123',
          deviceInfo: info,
        ),
      ).thenAnswer((_) {
        calls++;
        return pending.future;
      });
      final cubit = SecurityCubit(authRepository: auth);
      addTearDown(cubit.close);
      final first = cubit.changePassword(
        oldPassword: 'Old-QA-123',
        newPassword: 'New-QA-123',
        confirmPassword: 'New-QA-123',
        deviceInfo: info,
      );
      final second = cubit.changePassword(
        oldPassword: 'Old-QA-123',
        newPassword: 'New-QA-123',
        confirmPassword: 'New-QA-123',
        deviceInfo: info,
      );
      pending.complete();
      await Future.wait([first, second]);
      expect(calls, 1);
    });
  });
}
