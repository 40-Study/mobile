@Timeout(Duration(seconds: 60))
library;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/bloc/wallet/wallet_cubit.dart';
import 'package:study/features/student/data/wallet/wallet_repository.dart';
import 'package:study/features/student/presentation/wallet/coins_screen.dart';
import 'package:study/features/student/presentation/wallet/my_vouchers_screen.dart';
import 'package:study/l10n/app_localizations.dart';

import '../support/pump_until.dart';
import '../support/student_it_harness.dart';

void main() {
  _layoutCases();
  group('CoinsScreen', () {
    testWidgets(
      'should confirm HTTP redemption once and display server balance',
      (tester) async {
        final backend = FakeBackend()
          ..reply('GET', '/api/coins/wallet', 200, ok({'balance': 500}))
          ..reply(
            'GET',
            '/api/coins/rewards',
            200,
            ok([
              {'id': 'r1', 'title': 'QA Reward', 'coin_cost': 100, 'stock': 1},
            ]),
          )
          ..reply(
            'GET',
            '/api/coins/wallet/transactions',
            200,
            ok({'transactions': <Object?>[], 'limit': 20, 'total_count': 0}),
          )
          ..reply(
            'POST',
            '/api/coins/rewards/r1/redeem',
            200,
            ok({'coin_balance': 400}),
          );
        final dio = fakeDio(backend);
        addTearDown(dio.close);
        final cubit = WalletCubit(
          WalletRepository(WalletApi(dio)),
          WalletMode.coins,
        );
        addTearDown(cubit.close);
        await pumpUntilDone(tester, cubit.load());
        await tester.pumpWidget(
          studentApp(
            BlocProvider.value(value: cubit, child: const CoinsScreen()),
          ),
        );
        await tester.pumpAndSettle();
        final l10n = AppLocalizations.of(
          tester.element(find.byType(CoinsScreen)),
        )!;
        expect(find.text(l10n.studentCoinsBalance('500')), findsOneWidget);
        await tester.tap(find.text(l10n.studentCoinsRedeem));
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);
        expect(
          backend.callsTo('POST', '/api/coins/rewards/r1/redeem'),
          isEmpty,
        );
        final done = cubit.stream.firstWhere(
          (s) => s.receipt == 1 && !s.redeeming,
        );
        await tester.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(FilledButton),
          ),
        );
        // Chờ request trong fake zone bằng pump (await trong runAsync sẽ treo)
        await pumpUntilDone(tester, done);
        await tester.pumpAndSettle();
        expect(find.text(l10n.studentCoinsBalance('400')), findsOneWidget);
        expect(find.text(l10n.studentCoinsSuccess), findsOneWidget);
        final call = backend
            .callsTo('POST', '/api/coins/rewards/r1/redeem')
            .single;
        expect(
          call.headers['Idempotency-Key'],
          matches(RegExp(r'^[0-9a-f]{48}$')),
        );
        expect(call.data, isNull);
        expect(
          backend
              .callsTo('GET', '/api/coins/wallet/transactions')
              .last
              .queryParameters,
          {'page': 1, 'limit': 20},
        );
      },
    );
    for (final status in [400, 401, 403, 404, 409, 422, 500]) {
      testWidgets(
        'should show wallet HTTP $status failure with no invented balance',
        (tester) async {
          final backend = FakeBackend()
            ..reply('GET', '/api/coins/wallet', status, err('QA_ERROR'))
            ..reply('GET', '/api/coins/rewards', 200, ok([]))
            ..reply(
              'GET',
              '/api/coins/wallet/transactions',
              200,
              ok({'transactions': <Object?>[], 'limit': 20, 'total_count': 0}),
            );
          final dio = fakeDio(backend);
          addTearDown(dio.close);
          final cubit = WalletCubit(
            WalletRepository(WalletApi(dio)),
            WalletMode.coins,
          );
          addTearDown(cubit.close);
          await pumpUntilDone(tester, cubit.load());
          await tester.pumpWidget(
            studentApp(
              BlocProvider.value(value: cubit, child: const CoinsScreen()),
            ),
          );
          await tester.pumpAndSettle();
          final l10n = AppLocalizations.of(
            tester.element(find.byType(CoinsScreen)),
          )!;
          expect(cubit.state.balance, isNull);
          expect(find.text(l10n.tryAgainButton), findsOneWidget);
          expect(backend.callsTo('GET', '/api/coins/wallet'), hasLength(1));
        },
      );
    }
  });
  group('MyVouchersScreen', () {
    for (final count in [0, 1, 20, 1001]) {
      testWidgets('should render HTTP vouchers with $count rows', (
        tester,
      ) async {
        final backend = FakeBackend()
          ..reply('GET', '/api/vouchers/me', 200, {
            'vouchers': List.generate(
              count,
              (i) => {
                'id': '$i',
                'eligible': true,
                'voucher': {
                  'code': 'QA-$i',
                  'discount_method': 'PERCENT',
                  'discount_percent': 10,
                  'is_active': true,
                },
              },
            ),
            'limit': 20,
            'total_count': count,
          });
        final dio = fakeDio(backend);
        addTearDown(dio.close);
        final cubit = WalletCubit(
          WalletRepository(WalletApi(dio)),
          WalletMode.vouchers,
        );
        addTearDown(cubit.close);
        await pumpUntilDone(tester, cubit.load());
        await tester.pumpWidget(
          studentApp(
            BlocProvider.value(value: cubit, child: const MyVouchersScreen()),
          ),
        );
        await tester.pumpAndSettle();
        final l10n = AppLocalizations.of(
          tester.element(find.byType(MyVouchersScreen)),
        )!;
        expect(cubit.state.vouchers, hasLength(count));
        expect(
          find.text(count == 0 ? l10n.studentVoucherEmpty : 'QA-0'),
          findsOneWidget,
        );
        expect(
          backend.callsTo('GET', '/api/vouchers/me').single.queryParameters,
          {'offset': 0, 'limit': 20},
        );
      });
    }
    testWidgets('should append HTTP voucher page after tapping load more', (
      tester,
    ) async {
      final backend = FakeBackend();
      backend.on('GET', '/api/vouchers/me', (r) {
        final offset = r.queryParameters['offset'] as int;
        return (
          200,
          {
            'vouchers': [
              {
                'id': '$offset',
                'eligible': false,
                'ineligible_reason': 'QA removed',
                'voucher': null,
              },
            ],
            'limit': 20,
            'total_count': 21,
          },
        );
      });
      final dio = fakeDio(backend);
      addTearDown(dio.close);
      final cubit = WalletCubit(
        WalletRepository(WalletApi(dio)),
        WalletMode.vouchers,
      );
      addTearDown(cubit.close);
      await pumpUntilDone(tester, cubit.load());
      await tester.pumpWidget(
        studentApp(
          BlocProvider.value(value: cubit, child: const MyVouchersScreen()),
        ),
      );
      await tester.pumpAndSettle();
      final l10n = AppLocalizations.of(
        tester.element(find.byType(MyVouchersScreen)),
      )!;
      final done = cubit.stream.firstWhere(
        (s) => s.vouchers.length == 2 && !s.loadingMore,
      );
      await tester.tap(find.text(l10n.studentCoinsMore));
      await pumpUntilDone(tester, done);
      await tester.pumpAndSettle();
      expect(find.text('QA removed'), findsNWidgets(2));
      expect(find.text(l10n.studentCoinsMore), findsNothing);
      expect(
        backend
            .callsTo('GET', '/api/vouchers/me')
            .map((r) => r.queryParameters['offset']),
        [0, 20],
      );
    });
  });
}

void _layoutCases() {
  for (final mode in WalletMode.values) {
    final name = mode == WalletMode.coins ? 'CoinsScreen' : 'MyVouchersScreen';
    group(name, () {
      testWidgets(
        'should render $name across student viewports scales themes and locales',
        (tester) async {
          final backend = FakeBackend()
            ..reply(
              'GET',
              '/api/coins/wallet',
              200,
              ok({'balance': 1000000000}),
            )
            ..reply(
              'GET',
              '/api/coins/rewards',
              200,
              ok([
                {
                  'id': 'r',
                  'title': 'Phần thưởng 🏆 <script>',
                  'coin_cost': 100,
                  'stock': 1,
                },
              ]),
            )
            ..reply(
              'GET',
              '/api/coins/wallet/transactions',
              200,
              ok({'transactions': <Object?>[], 'limit': 20, 'total_count': 0}),
            )
            ..reply('GET', '/api/vouchers/me', 200, {
              'vouchers': [
                {
                  'id': 'v',
                  'eligible': true,
                  'voucher': {
                    'code': 'QA-ƯU-ĐÃI',
                    'discount_method': 'PERCENT',
                    'discount_percent': 10,
                    'is_active': true,
                  },
                },
              ],
              'limit': 20,
              'total_count': 1,
            });
          final dio = fakeDio(backend);
          addTearDown(dio.close);
          final cubit = WalletCubit(WalletRepository(WalletApi(dio)), mode);
          addTearDown(cubit.close);
          await pumpUntilDone(tester, cubit.load());
          for (final viewport in kStudentViewports.entries) {
            for (final scale in [1.0, 1.3, 2.0]) {
              for (final language in ['vi', 'en']) {
                for (final dark in [false, true]) {
                  setViewport(tester, viewport.value, textScale: scale);
                  await tester.pumpWidget(
                    KeyedSubtree(
                      key: UniqueKey(),
                      child: studentApp(
                        BlocProvider.value(
                          value: cubit,
                          child: mode == WalletMode.coins
                              ? const CoinsScreen()
                              : const MyVouchersScreen(),
                        ),
                        locale: Locale(language),
                        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
                      ),
                    ),
                  );
                  await tester.pumpAndSettle();
                  // Mã voucher là SelectableText; thẻ có thể nằm ngoài màn ở chữ lớn
                  expect(
                    find.text(
                      mode == WalletMode.coins
                          ? 'Phần thưởng 🏆 <script>'
                          : 'QA-ƯU-ĐÃI',
                      skipOffstage: false,
                    ),
                    findsOneWidget,
                  );
                  expect(
                    tester.takeException(),
                    isNull,
                    reason:
                        '$name ${viewport.key} scale=$scale locale=$language dark=$dark',
                  );
                }
              }
            }
          }
          final path = mode == WalletMode.coins
              ? '/api/coins/wallet'
              : '/api/vouchers/me';
          expect(backend.callsTo('GET', path), hasLength(1));
        },
      );
    });
  }
}
