import 'package:dio/dio.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/di/di_container.dart';

import 'student_payment_models.dart';

/// Thanh toán đơn khoá học + ví xu của học viên
/// (backend `router/order_router.go`, `router/coin_routes.go`).
abstract interface class StudentPaymentRepository {
  /// Mặc định dùng Dio trong DI
  factory StudentPaymentRepository.fromDi() =>
      StudentPaymentRepositoryImpl(diContainer<Dio>());

  Future<ApiResult<StudentPaymentIntent>> createPaymentIntent(
    String orderId,
    String paymentMethod,
  );
  Future<ApiResult<StudentPaymentCheck>> paymentStatus(String orderId);
  Future<ApiResult<StudentPaymentCheck>> checkPayment(String orderId);
  Future<ApiResult<StudentOrderPage>> myOrders({int page = 1, String? status});
  Future<ApiResult<StudentOrder>> order(String orderId);
  Future<ApiResult<void>> cancelOrder(String orderId);

  Future<ApiResult<int>> coinBalance();
  Future<ApiResult<List<CoinPackage>>> coinPackages();
  Future<ApiResult<CoinPurchase>> createCoinPurchase(String packageId);
  Future<ApiResult<CoinPurchase>> verifyCoinPurchase(String purchaseId);
  Future<ApiResult<CoinPurchasePage>> coinPurchases({int page = 1});

  /// Trả số dư người gửi sau khi tặng
  Future<ApiResult<int>> sendCoinGift({
    required String receiverId,
    required int amount,
    String? message,
  });

  /// Ledger gần nhất có lượt tặng [amount] xu cho [receiverId] từ [since] không
  /// (đối chiếu khi gửi quà bị timeout — API tặng không idempotent)
  Future<ApiResult<bool>> hasRecentGift({
    required String receiverId,
    required int amount,
    required DateTime since,
  });
}

class StudentPaymentRepositoryImpl implements StudentPaymentRepository {
  StudentPaymentRepositoryImpl(this._dio);

  final Dio _dio;

  static String _order(String id) => '/api/orders/${Uri.encodeComponent(id)}';

  Future<ApiResult<T>> _guard<T>(Future<T> Function() work) async {
    try {
      return Result.success(await work());
    } on DioException catch (e) {
      return Result.failure(
        e.error is Failure ? e.error as Failure : DioErrorMapper.map(e),
      );
    } catch (_) {
      // FormatException / sai shape → lỗi chung, không lộ chi tiết ra UI
      return const Result.failure(UnknownFailure());
    }
  }

  T _require<T>(T? value) => value ?? (throw const FormatException());

  // Coin API bọc kết quả trong `data`
  Object? _data(Object? body) =>
      body is Map<String, dynamic> ? body['data'] : null;

  @override
  Future<ApiResult<StudentPaymentIntent>> createPaymentIntent(
    String orderId,
    String paymentMethod,
  ) => _guard(() async {
    final res = await _dio.post<Object?>(
      '${_order(orderId)}/payment-intent',
      data: {'payment_method': paymentMethod},
    );
    return _require(StudentPaymentIntent.tryParseOrder(res.data));
  });

  @override
  Future<ApiResult<StudentPaymentCheck>> paymentStatus(String orderId) =>
      _guard(() async {
        final res = await _dio.get<Object?>(
          '${_order(orderId)}/payment-status',
        );
        return _require(StudentPaymentCheck.tryParseOrder(res.data));
      });

  @override
  Future<ApiResult<StudentPaymentCheck>> checkPayment(String orderId) => _guard(
    () async {
      final res = await _dio.post<Object?>('${_order(orderId)}/check-payment');
      return _require(StudentPaymentCheck.tryParseOrder(res.data));
    },
  );

  @override
  Future<ApiResult<StudentOrderPage>> myOrders({
    int page = 1,
    String? status,
  }) => _guard(() async {
    final res = await _dio.get<Object?>(
      '/api/orders/me',
      queryParameters: {'page': page, 'limit': 20, 'status': ?status},
    );
    return _require(StudentOrderPage.tryParse(res.data));
  });

  @override
  Future<ApiResult<StudentOrder>> order(String orderId) => _guard(() async {
    final res = await _dio.get<Object?>(_order(orderId));
    return _require(StudentOrder.tryParse(res.data));
  });

  @override
  Future<ApiResult<void>> cancelOrder(String orderId) => _guard(() async {
    await _dio.post<Object?>('${_order(orderId)}/cancel', data: const {});
  });

  @override
  Future<ApiResult<int>> coinBalance() => _guard(() async {
    final res = await _dio.get<Object?>('/api/coins/wallet');
    final data = _data(res.data);
    final balance = data is Map<String, dynamic> ? data['balance'] : null;
    if (balance is! int || balance < 0) throw const FormatException();
    return balance;
  });

  @override
  Future<ApiResult<List<CoinPackage>>> coinPackages() => _guard(() async {
    final res = await _dio.get<Object?>('/api/coins/packages');
    final list = _data(res.data);
    if (list is! List) throw const FormatException();
    return List.unmodifiable(
      list.map(CoinPackage.tryParse).whereType<CoinPackage>(),
    );
  });

  @override
  Future<ApiResult<CoinPurchase>> createCoinPurchase(String packageId) =>
      _guard(() async {
        // Backend chỉ nhận bank_transfer cho mua xu
        final res = await _dio.post<Object?>(
          '/api/coins/purchases',
          data: {'package_id': packageId, 'payment_method': 'bank_transfer'},
        );
        return _require(CoinPurchase.tryParse(_data(res.data)));
      });

  @override
  Future<ApiResult<CoinPurchase>> verifyCoinPurchase(String purchaseId) =>
      _guard(() async {
        final res = await _dio.post<Object?>(
          '/api/coins/purchases/${Uri.encodeComponent(purchaseId)}/verify',
        );
        return _require(CoinPurchase.tryParse(_data(res.data)));
      });

  @override
  Future<ApiResult<CoinPurchasePage>> coinPurchases({int page = 1}) =>
      _guard(() async {
        final res = await _dio.get<Object?>(
          '/api/coins/purchases',
          queryParameters: {'page': page, 'limit': 20},
        );
        return _require(CoinPurchasePage.tryParse(_data(res.data)));
      });

  @override
  Future<ApiResult<int>> sendCoinGift({
    required String receiverId,
    required int amount,
    String? message,
  }) => _guard(() async {
    final res = await _dio.post<Object?>(
      '/api/coins/gift',
      data: {
        'receiver_id': receiverId,
        'amount': amount,
        if (message != null && message.trim().isNotEmpty)
          'message': message.trim(),
      },
    );
    final data = _data(res.data);
    final balance = data is Map<String, dynamic>
        ? data['sender_balance']
        : null;
    if (balance is! int) throw const FormatException();
    return balance;
  });

  @override
  Future<ApiResult<bool>> hasRecentGift({
    required String receiverId,
    required int amount,
    required DateTime since,
  }) => _guard(() async {
    final res = await _dio.get<Object?>(
      '/api/coins/wallet/transactions',
      queryParameters: {'page': 1, 'limit': 20},
    );
    final data = _data(res.data);
    final list = data is Map<String, dynamic> ? data['transactions'] : null;
    if (list is! List) throw const FormatException();
    // Ledger người gửi: type SPEND_GIFT, reference_id = người nhận
    return list.whereType<Map<String, dynamic>>().any((tx) {
      final value = tx['amount'];
      final at = tx['created_at'] is String
          ? DateTime.tryParse(tx['created_at'] as String)
          : null;
      return tx['type'] == 'SPEND_GIFT' &&
          tx['reference_id'] == receiverId &&
          value is int &&
          value.abs() == amount &&
          at != null &&
          !at.isBefore(since);
    });
  });
}
