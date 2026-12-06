import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/notification/notification_badge_cubit.dart';
import 'package:study/features/student/repository/student_repository.dart';

class _StudentRepository extends Mock implements StudentRepository {}

void main() {
  group('NotificationBadgeCubit', () {
    late _StudentRepository repository;
    late StreamController<void> mutations;

    setUp(() {
      repository = _StudentRepository();
      mutations = StreamController<void>.broadcast();
      when(
        () => repository.notificationMutations,
      ).thenAnswer((_) => mutations.stream);
    });

    tearDown(() => mutations.close());

    test('initial state should be 0', () async {
      final cubit = NotificationBadgeCubit(repository);
      expect(cubit.state, 0);
      await cubit.close();
    });

    blocTest<NotificationBadgeCubit, int>(
      'should emit server unread_count on refresh',
      build: () {
        when(
          () => repository.getUnreadNotificationCount(),
        ).thenAnswer((_) async => const Result.success(4));
        return NotificationBadgeCubit(repository);
      },
      act: (cubit) => cubit.refresh(),
      expect: () => [4],
    );

    blocTest<NotificationBadgeCubit, int>(
      'should keep previous count when refresh fails with 401',
      build: () {
        when(
          () => repository.getUnreadNotificationCount(),
        ).thenAnswer((_) async => const Result.failure(UnauthorizedFailure()));
        return NotificationBadgeCubit(repository);
      },
      seed: () => 3,
      act: (cubit) => cubit.refresh(),
      expect: () => <int>[],
    );

    test('should drop stale refresh response that completes last', () async {
      final older = Completer<ApiResult<int>>();
      final newer = Completer<ApiResult<int>>();
      final answers = [older, newer];
      when(
        () => repository.getUnreadNotificationCount(),
      ).thenAnswer((_) => answers.removeAt(0).future);
      final cubit = NotificationBadgeCubit(repository);

      final first = cubit.refresh();
      final second = cubit.refresh();
      newer.complete(const Result.success(0));
      await second;
      older.complete(const Result.success(5));
      await first;

      expect(cubit.state, 0);
      await cubit.close();
    });

    test(
      'should resync after a server-confirmed mutation even with no screen open',
      () async {
        var serverCount = 1;
        when(
          () => repository.getUnreadNotificationCount(),
        ).thenAnswer((_) async => Result.success(serverCount));
        final cubit = NotificationBadgeCubit(repository);
        await cubit.refresh();
        expect(cubit.state, 1);

        // DELETE vừa được server xác nhận sau khi user rời màn
        serverCount = 0;
        mutations.add(null);
        await pumpEventQueue();

        expect(cubit.state, 0);
        await cubit.close();
      },
    );

    test('should stop listening to mutations after close', () async {
      when(
        () => repository.getUnreadNotificationCount(),
      ).thenAnswer((_) async => const Result.success(2));
      final cubit = NotificationBadgeCubit(repository);
      await cubit.close();

      expect(mutations.hasListener, isFalse);
    });

    test('should debounce external signals (push foreground)', () async {
      const debounce = Duration(milliseconds: 200);
      final signals = StreamController<Object?>.broadcast();
      var calls = 0;
      when(() => repository.getUnreadNotificationCount()).thenAnswer((_) async {
        calls++;
        return const Result.success(3);
      });
      final cubit = NotificationBadgeCubit(
        repository,
        refreshSignals: signals.stream,
        signalDebounce: debounce,
      );

      // 3 push liền nhau trong cửa sổ gom → chưa gọi API
      signals
        ..add('p1')
        ..add('p2');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      signals.add('p3');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(calls, 0);

      // Hết cửa sổ gom sau push cuối → đúng 1 lần
      await Future<void>.delayed(debounce * 2);
      expect(calls, 1);
      expect(cubit.state, 3);

      // Timer đang chờ lúc close bị huỷ, không gọi API nữa
      signals.add('p4');
      await cubit.close();
      expect(signals.hasListener, isFalse);
      await Future<void>.delayed(debounce * 2);
      expect(calls, 1);
      await signals.close();
    });
  });
}
