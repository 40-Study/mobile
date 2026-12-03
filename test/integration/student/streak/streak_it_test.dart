import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/bloc/streak/streak_cubit.dart';
import 'package:study/features/student/data/models/student_stats_model.dart';
import 'package:study/features/student/data/streak/streak_repository.dart';
import 'package:study/features/student/data/wallet/wallet_repository.dart';
import 'package:study/features/student/presentation/home/widgets/home_week_strip.dart';
import 'package:study/features/student/presentation/streak/streak_sheet.dart';

import '../support/student_it_harness.dart';

const _me = '/api/gamification/streak/me';
const _buy = '/api/gamification/streak/freeze/purchase';
const _wallet = '/api/coins/wallet';

// JSON đúng dto.StreakMeResponse (backend live_game_dto.go)
Map<String, Object?> _streak({int freezes = 2, int price = 75}) => {
  'current_streak': 12,
  'longest_streak': 30,
  'freeze_count': freezes,
  'freeze_price_coins': price,
};

FakeBackend _backend({int balance = 1250, int price = 75}) => FakeBackend()
  ..reply('GET', _me, 200, ok(_streak(price: price)))
  ..reply('GET', _wallet, 200, ok({'balance': balance}));

StreakCubit _cubit(FakeBackend backend, [StreakPurchaseKeyStore? keys]) {
  final dio = fakeDio(backend);
  addTearDown(dio.close);
  final cubit = StreakCubit(
    StreakRepository(dio),
    WalletRepository(WalletApi(dio)),
    keys: keys ?? StreakPurchaseKeyStore(),
  );
  addTearDown(cubit.close);
  return cubit;
}

Future<void> _pump(WidgetTester tester, StreakCubit cubit) async {
  await tester.runAsync(cubit.load);
  await tester.pumpWidget(
    studentApp(
      Scaffold(
        body: BlocProvider.value(value: cubit, child: const StreakSheet()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('StreakSheet', () {
    testWidgets('should show backend price and buy with Idempotency-Key', (
      tester,
    ) async {
      final backend = _backend()
        ..reply(
          'POST',
          _buy,
          200,
          ok({'freeze_count': 3, 'coin_balance': 1175}),
        );
      final cubit = _cubit(backend);
      await _pump(tester, cubit);
      expect(find.text('Mua 1 lượt · 75 xu'), findsOneWidget);
      expect(find.text('Chuỗi hiện tại · dài nhất 30 ngày'), findsOneWidget);

      await tester.tap(find.text('Mua 1 lượt · 75 xu'));
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();

      final post = backend.callsTo('POST', _buy).single;
      expect(post.headers['Idempotency-Key'], isA<String>());
      expect((post.headers['Idempotency-Key'] as String).length, 48);
      expect(find.text('Đã mua 1 lượt đóng băng'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('1.175 xu'), findsOneWidget);
    });

    testWidgets('should lock buy button when balance is below price', (
      tester,
    ) async {
      final backend = _backend(balance: 50);
      final cubit = _cubit(backend);
      await _pump(tester, cubit);
      expect(find.text('Không đủ xu'), findsOneWidget);
      await tester.tap(find.text('Không đủ xu'));
      await tester.pumpAndSettle();
      expect(backend.callsTo('POST', _buy), isEmpty);
    });

    testWidgets('should not overflow at 320px with text scale 1.3', (
      tester,
    ) async {
      setViewport(tester, const Size(320, 568), textScale: 1.3);
      await _pump(tester, _cubit(_backend()));
      expectNoRenderErrors(tester);
    });
  });

  group('StreakCubit', () {
    test('should reuse key after network error and renew after 409', () async {
      final backend = _backend();
      final keys = <String>[];
      var step = 0;
      backend.on('POST', _buy, (r) {
        keys.add(r.headers['Idempotency-Key'] as String);
        step++;
        if (step == 1) {
          throw DioException(
            requestOptions: r,
            type: DioExceptionType.connectionError,
          );
        }
        if (step == 2) return (409, err('INSUFFICIENT_COINS'));
        return (200, ok({'freeze_count': 3, 'coin_balance': 10}));
      });
      final cubit = _cubit(backend);
      await cubit.load();
      await cubit.purchaseFreeze();
      expect(cubit.state.purchaseFailure, isNotNull);
      await cubit.purchaseFreeze();
      expect(cubit.state.purchaseFailure?.code, 'INSUFFICIENT_COINS');
      await cubit.purchaseFreeze();
      expect(keys[0], keys[1]);
      expect(keys[2], isNot(keys[1]));
      expect(cubit.state.info?.freezeCount, 3);
      expect(cubit.state.balance, 10);
      expect(cubit.state.receipt, 1);
    });

    test('should reuse pending key after sheet is reopened', () async {
      final backend = _backend();
      final keys = <String>[];
      var fail = true;
      backend.on('POST', _buy, (r) {
        keys.add(r.headers['Idempotency-Key'] as String);
        if (fail) {
          throw DioException(
            requestOptions: r,
            type: DioExceptionType.receiveTimeout,
          );
        }
        return (200, ok({'freeze_count': 3, 'coin_balance': 10}));
      });
      final store = StreakPurchaseKeyStore();
      final first = _cubit(backend, store);
      await first.load();
      await first.purchaseFreeze();
      // Lỗi mạng → tải lại streak + số dư
      expect(backend.callsTo('GET', _me), hasLength(2));
      expect(backend.callsTo('GET', _wallet), hasLength(2));
      await first.close();

      fail = false;
      final second = _cubit(backend, store);
      await second.load();
      await second.purchaseFreeze();
      expect(keys, hasLength(2));
      expect(keys[1], keys[0]);
      expect(store.pending, isNull);
    });

    test(
      'should clear key on success even if sheet closed meanwhile',
      () async {
        final backend = _backend();
        final store = StreakPurchaseKeyStore();
        late StreakCubit cubit;
        backend.on('POST', _buy, (r) async {
          await cubit.close();
          return (200, ok({'freeze_count': 3, 'coin_balance': 10}));
        });
        cubit = _cubit(backend, store);
        await cubit.load();
        await cubit.purchaseFreeze();
        expect(store.pending, isNull);
      },
    );

    test('should fail load when streak payload is malformed', () async {
      final backend = FakeBackend()
        ..reply('GET', _me, 200, ok({'current_streak': 'x'}))
        ..reply('GET', _wallet, 200, ok({'balance': 1}));
      final cubit = _cubit(backend);
      await cubit.load();
      expect(cubit.state.status, StreakStatus.failure);
    });
  });

  group('HomeWeekStrip', () {
    testWidgets('should open streak only when tapping streak item', (
      tester,
    ) async {
      var strip = 0;
      var streak = 0;
      await tester.pumpWidget(
        studentApp(
          Scaffold(
            body: HomeWeekStrip(
              stats: const StudentStatsModel(streakDays: 12),
              earnedBadgeCount: 2,
              onTap: () => strip++,
              onStreakTap: () => streak++,
            ),
          ),
        ),
      );
      await tester.tap(find.text('Chuỗi học 12 ngày'));
      await tester.pump();
      expect((streak, strip), (1, 0));
      await tester.tap(find.byIcon(Icons.chevron_right_rounded));
      await tester.pump();
      expect((streak, strip), (1, 1));
      expect(
        tester.getSize(find.bySemanticsLabel(RegExp('Mở chuỗi'))).height,
        greaterThanOrEqualTo(48),
      );
    });
  });
}
