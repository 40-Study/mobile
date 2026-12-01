import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:study/features/student/bloc/wallet/wallet_cubit.dart';
import 'package:study/features/student/data/wallet/wallet_repository.dart';

@module
abstract class WalletModule {
  @lazySingleton
  WalletApi walletApi(Dio dio) => WalletApi(dio);
  @lazySingleton
  WalletRepository walletRepository(WalletApi api) => WalletRepository(api);
  @factoryMethod
  WalletCubit walletCubit(
    WalletRepository repository,
    @factoryParam WalletMode mode,
  ) => WalletCubit(repository, mode);
}
