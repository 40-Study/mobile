import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/bloc/commerce/voucher_hub_cubit.dart';
import 'package:study/features/student/data/commerce/commerce_repository.dart';
import 'package:study/features/student/presentation/commerce/vouchers/voucher_hub_screen.dart';

/// Lối vào cũ "Voucher của tôi": nay là kho voucher, mở sẵn tab Đã lưu.
class MyVouchersScreen extends StatelessWidget {
  const MyVouchersScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => VoucherHubCubit(diContainer<CommerceRepository>())..load(),
    child: const VoucherHubScreen(initialTab: 1),
  );
}
