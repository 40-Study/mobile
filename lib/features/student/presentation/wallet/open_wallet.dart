import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/bloc/wallet/wallet_cubit.dart';
import 'coins_screen.dart';
import 'my_vouchers_screen.dart';

Future<void> openCoins(BuildContext context) =>
    _open(context, WalletMode.coins);
Future<void> openMyVouchers(BuildContext context) =>
    _open(context, WalletMode.vouchers);

Future<void> _open(BuildContext context, WalletMode mode) =>
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) => diContainer<WalletCubit>(param1: mode)..load(),
          child: mode == WalletMode.coins
              ? const CoinsScreen()
              : const MyVouchersScreen(),
        ),
      ),
    );
