import 'package:dio/dio.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'wallet_models.dart';

class WalletApi {
  WalletApi(this._dio);
  final Dio _dio;
  Future<Object?> get(String path, [Map<String, dynamic>? query]) async =>
      (await _dio.get<Object?>(path, queryParameters: query)).data;
  Future<Object?> redeem(String id, String key) async =>
      (await _dio.post<Object?>(
        '/api/coins/rewards/${Uri.encodeComponent(id)}/redeem',
        options: Options(headers: {'Idempotency-Key': key}),
      )).data;
}

class WalletRepository {
  WalletRepository(this._api);
  final WalletApi _api;
  Future<ApiResult<T>> _read<T>(Future<T> Function() work) async {
    try {
      return Result.success(await work());
    } on DioException catch (e) {
      return Result.failure(
        e.error is Failure ? e.error as Failure : DioErrorMapper.map(e),
      );
    } catch (_) {
      return const Result.failure(UnknownFailure());
    }
  }

  Future<ApiResult<int>> balance() => _read(() async {
    final balance = walletInt(
      walletMap(
        walletMap(await _api.get('/api/coins/wallet'))['data'],
      )['balance'],
    );
    if (balance < 0) throw const FormatException();
    return balance;
  });
  Future<ApiResult<WalletPage<CoinTransaction>>> transactions(int page) =>
      _read(() async {
        final j = walletMap(
          walletMap(
            await _api.get('/api/coins/wallet/transactions', {
              'page': page,
              'limit': 20,
            }),
          )['data'],
        );
        return _page(j, 'transactions', CoinTransaction.tryParse);
      });
  Future<ApiResult<List<CoinReward>>> rewards() => _read(() async {
    final list = walletMap(await _api.get('/api/coins/rewards'))['data'];
    if (list is! List) throw const FormatException();
    return List.unmodifiable(
      list.map(CoinReward.tryParse).whereType<CoinReward>(),
    );
  });
  Future<ApiResult<WalletPage<MyVoucher>>> vouchers(int offset) => _read(
    () async => _page(
      walletMap(
        await _api.get('/api/vouchers/me', {'offset': offset, 'limit': 20}),
      ),
      'vouchers',
      MyVoucher.tryParse,
    ),
  );
  Future<ApiResult<int>> redeem(String id, String key) => _read(() async {
    final balance = walletInt(
      walletMap(walletMap(await _api.redeem(id, key))['data'])['coin_balance'],
    );
    if (balance < 0) throw const FormatException();
    return balance;
  });
  WalletPage<T> _page<T>(
    Map<String, dynamic> j,
    String key,
    T? Function(Object?) parse,
  ) {
    final list = j[key];
    final size = walletInt(j['limit']);
    final total = walletInt(j['total_count']);
    if (list is! List || size < 1 || size > 100 || total < 0) {
      throw const FormatException();
    }
    return WalletPage(list.map(parse).whereType<T>().toList(), total, size);
  }
}
