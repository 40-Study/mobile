import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/wallet/wallet_cubit.dart';
import 'package:study/features/student/data/wallet/wallet_models.dart';
import 'package:study/features/student/presentation/wallet/coins_screen.dart';
import 'package:study/features/student/presentation/wallet/my_vouchers_screen.dart';
import 'package:study/l10n/app_localizations.dart';
import 'wallet_cubit_test.dart';
import 'wallet_repository_test.dart';

void main() {
  group('Wallet screens', () {
    late MockWalletRepository repository;
    late WalletCubit cubit;
    setUp(() {
      repository = MockWalletRepository();
    });
    tearDown(() async {
      await cubit.close();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });
    Future<void> show(
      WidgetTester tester,
      String locale,
      WalletMode mode,
    ) async {
      cubit = WalletCubit(repository, mode);
      await cubit.load();
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(locale),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider.value(
            value: cubit,
            child: mode == WalletMode.coins
                ? const CoinsScreen()
                : const MyVouchersScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    for (final locale in ['vi', 'en']) {
      testWidgets(
        'should show empty coins and retry network failure in $locale',
        (tester) async {
          when(
            () => repository.balance(),
          ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
          when(
            () => repository.rewards(),
          ).thenAnswer((_) async => const Result.success([]));
          when(() => repository.transactions(any())).thenAnswer(
            (_) async => Result.success(WalletPage<CoinTransaction>([], 0, 20)),
          );
          await show(tester, locale, WalletMode.coins);
          final l10n = AppLocalizations.of(
            tester.element(find.byType(CoinsScreen)),
          )!;
          expect(find.text(l10n.studentCoinsEmpty), findsOneWidget);
          expect(find.text(l10n.errorNetworkError), findsOneWidget);
          when(
            () => repository.balance(),
          ).thenAnswer((_) async => const Result.success(12));
          await tester.tap(find.text(l10n.tryAgainButton));
          await tester.pumpAndSettle();
          expect(find.text(l10n.errorNetworkError), findsNothing);
          expect(cubit.state.balance, 12);
        },
      );
      testWidgets('should show empty vouchers and retry error in $locale', (
        tester,
      ) async {
        when(
          () => repository.vouchers(any()),
        ).thenAnswer((_) async => const Result.failure(UnauthorizedFailure()));
        await show(tester, locale, WalletMode.vouchers);
        final l10n = AppLocalizations.of(
          tester.element(find.byType(MyVouchersScreen)),
        )!;
        expect(find.text(l10n.studentSessionExpired), findsOneWidget);
        expect(find.text(l10n.studentVoucherWeb), findsOneWidget);
        when(() => repository.vouchers(any())).thenAnswer(
          (_) async => Result.success(WalletPage<MyVoucher>([], 0, 20)),
        );
        await tester.tap(find.text(l10n.tryAgainButton));
        await tester.pumpAndSettle();
        expect(find.text(l10n.studentVoucherEmpty), findsOneWidget);
        expect(find.text(l10n.studentSessionExpired), findsNothing);
      });
      testWidgets(
        'should confirm redemption and localize insufficient coins in $locale',
        (tester) async {
          when(
            () => repository.balance(),
          ).thenAnswer((_) async => const Result.success(100));
          when(() => repository.rewards()).thenAnswer(
            (_) async =>
                const Result.success([CoinReward('r1', 'Gift', 50, null)]),
          );
          when(() => repository.transactions(any())).thenAnswer(
            (_) async => Result.success(WalletPage<CoinTransaction>([], 0, 20)),
          );
          when(() => repository.redeem(any(), any())).thenAnswer(
            (_) async => const Result.failure(
              ServerFailure(code: 'INSUFFICIENT_COINS', statusCode: 409),
            ),
          );
          await show(tester, locale, WalletMode.coins);
          final l10n = AppLocalizations.of(
            tester.element(find.byType(CoinsScreen)),
          )!;
          await tester.tap(find.text(l10n.studentCoinsRedeem));
          await tester.pumpAndSettle();
          verifyNever(() => repository.redeem(any(), any()));
          expect(find.byType(AlertDialog), findsOneWidget);
          await tester.tap(
            find.widgetWithText(FilledButton, l10n.studentCoinsRedeem).last,
          );
          await tester.pumpAndSettle();
          expect(find.text(l10n.studentCoinsInsufficient), findsOneWidget);
          verify(() => repository.redeem('r1', any())).called(1);
        },
      );
    }
    for (final fails in [false, true]) {
      testWidgets('should report clipboard ${fails ? 'failure' : 'success'} '
          'only after completion', (tester) async {
        final pending = Completer<Object?>();
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, (call) async {
              if (call.method == 'Clipboard.setData') {
                expect(call.arguments, {'text': 'SAVE10'});
                return pending.future;
              }
              return null;
            });
        when(() => repository.vouchers(any())).thenAnswer(
          (_) async => Result.success(
            WalletPage([MyVoucher.tryParse(voucherJson())!], 1, 20),
          ),
        );
        await show(tester, 'vi', WalletMode.vouchers);
        final l10n = AppLocalizations.of(
          tester.element(find.byType(MyVouchersScreen)),
        )!;
        expect(find.text('SAVE10'), findsOneWidget);
        await tester.tap(find.text(l10n.studentVoucherCopy));
        await tester.pump();
        expect(find.text(l10n.studentVoucherCopied), findsNothing);
        if (fails) {
          pending.completeError(PlatformException(code: 'unavailable'));
        } else {
          pending.complete(null);
        }
        await tester.pumpAndSettle();
        expect(
          find.text(
            fails ? l10n.studentVoucherCopyFailed : l10n.studentVoucherCopied,
          ),
          findsOneWidget,
        );
        if (fails) expect(find.text(l10n.studentVoucherCopied), findsNothing);
      });
    }
  });
}
