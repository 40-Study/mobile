import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:study/config/preview_flags.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/logger/app_logger.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/features/auth/data/models/user_model.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/data/models/parent_open_class.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';
import 'package:study/theme/achievement_colors.dart';

class ParentPaymentRepositoryImpl implements ParentPaymentRepository {
  ParentPaymentRepositoryImpl({
    ParentHomeApiClient? apiClient,
    Dio? dio,
    this.enablePreviewFallback = kPreviewDataEnabled,
    DateTime Function()? clock,
  }) : _apiClient = apiClient,
       _dio = dio,
       _clock = clock ?? DateTime.now;

  final ParentHomeApiClient? _apiClient;
  final Dio? _dio;
  final DateTime Function() _clock;

  /// Chỉ bản dev mới được dùng dữ liệu mẫu
  final bool enablePreviewFallback;

  static const Duration _timeout = Duration(seconds: 15);

  static const String studentMinhId = 'a055e1b3-bbfe-46b1-8e01-df7aac8c2732';
  static const String studentLanId = 'a0f88b81-94ca-4328-b46a-b61a1a53a9ad';

  // true khi danh sách con đang là con mẫu (dev, chưa liên kết con thật)
  bool _usingDemoChildren = false;

  bool _isDemoChild(String childId) =>
      enablePreviewFallback &&
      _usingDemoChildren &&
      (childId == studentMinhId || childId == studentLanId);

  @override
  bool get isDemoMode => enablePreviewFallback && _usingDemoChildren;

  String _ordersPath(String childId) =>
      '/api/parent/children/${Uri.encodeComponent(childId)}/orders';

  @override
  Future<ApiResult<List<FamilyScopeChild>>> getChildren() async {
    try {
      final real = await _fetchRealChildren();
      _usingDemoChildren = enablePreviewFallback && real.isEmpty;
      return Result.success(
        _usingDemoChildren ? _demoChildren : List.unmodifiable(real),
      );
    } catch (e, st) {
      AppLogger.w('ParentPayment: fetch children failed', e);
      AppLogger.d('ParentPayment children stackTrace', st);
      // Dev: API lỗi vẫn cho xem demo; QA/prod trả lỗi thật
      if (enablePreviewFallback) {
        _usingDemoChildren = true;
        return const Result.success(_demoChildren);
      }
      return Result.failure(_failure(e));
    }
  }

  Future<List<FamilyScopeChild>> _fetchRealChildren() async {
    final api = _apiClient;
    if (api == null) return const [];
    final response = await api.getChildren().timeout(_timeout);
    final data = _unwrap(response.data);
    final list = data is List
        ? data
        : data is Map<String, dynamic>
        ? (data['children'] ?? data['items'])
        : null;
    if (list is! List) return const [];
    final children = <FamilyScopeChild>[];
    for (final raw in list) {
      if (raw is! Map<String, dynamic>) continue;
      children.add(
        FamilyScopeChild.fromUserModel(
          UserModel.fromJson(raw),
          index: children.length,
        ),
      );
    }
    return children;
  }

  @override
  Future<ApiResult<ParentOrderPage>> getChildOrders(
    String childId, {
    String? childName,
    ParentOrderStatus? status,
    int page = 1,
    int limit = 50,
  }) async {
    if (_isDemoChild(childId)) {
      final orders = _demoOrders(
        childId,
      ).where((o) => status == null || o.status == status).toList();
      return Result.success(
        ParentOrderPage(orders: orders, totalCount: orders.length),
      );
    }
    final dio = _dio;
    if (dio == null) return const Result.failure(UnknownFailure());
    try {
      final response = await dio
          .get<dynamic>(
            _ordersPath(childId),
            queryParameters: {
              'page': page,
              'limit': limit,
              if (status?.queryValue != null) 'status': status!.queryValue,
            },
          )
          .timeout(_timeout);
      final data = _unwrap(response.data);
      if (data is! Map<String, dynamic> || data['orders'] is! List) {
        return const Result.failure(UnknownFailure('Invalid orders response'));
      }
      final orders = (data['orders'] as List)
          .map(
            (raw) => ParentChildOrder.tryParse(
              raw,
              childId: childId,
              childName: childName,
            ),
          )
          .whereType<ParentChildOrder>()
          .toList();
      return Result.success(
        ParentOrderPage(
          orders: List.unmodifiable(orders),
          totalCount: _int(data['total_count']) ?? orders.length,
          page: _int(data['page']) ?? page,
          totalPages: _int(data['total_pages']) ?? 1,
        ),
      );
    } catch (e) {
      return Result.failure(_failure(e));
    }
  }

  @override
  Future<ApiResult<ParentChildOrder>> getChildOrder(
    String childId,
    String orderId, {
    String? childName,
  }) async {
    if (_isDemoChild(childId)) {
      final match = _demoOrders(childId).where((o) => o.id == orderId);
      return match.isEmpty
          ? const Result.failure(ServerFailure(statusCode: 404))
          : Result.success(match.first);
    }
    final dio = _dio;
    if (dio == null) return const Result.failure(UnknownFailure());
    try {
      final response = await dio
          .get<dynamic>(
            '${_ordersPath(childId)}/${Uri.encodeComponent(orderId)}',
          )
          .timeout(_timeout);
      final order = ParentChildOrder.tryParse(
        _unwrap(response.data),
        childId: childId,
        childName: childName,
      );
      return order == null
          ? const Result.failure(UnknownFailure('Invalid order response'))
          : Result.success(order);
    } catch (e) {
      return Result.failure(_failure(e));
    }
  }

  @override
  Future<ApiResult<ParentOrderPaymentStatus>> getPaymentStatus(
    String childId,
    String orderId,
  ) async {
    if (_isDemoChild(childId)) {
      final match = _demoOrders(childId).where((o) => o.id == orderId);
      if (match.isEmpty) {
        return const Result.failure(ServerFailure(statusCode: 404));
      }
      final o = match.first;
      return Result.success(
        ParentOrderPaymentStatus(
          status: o.status,
          paymentState: o.paymentState,
          paidAt: o.paidAt,
          amount: o.totalAmount,
        ),
      );
    }
    final dio = _dio;
    if (dio == null) return const Result.failure(UnknownFailure());
    try {
      final response = await dio
          .get<dynamic>(
            '${_ordersPath(childId)}/${Uri.encodeComponent(orderId)}'
            '/payment-status',
          )
          .timeout(_timeout);
      final status = ParentOrderPaymentStatus.tryParse(_unwrap(response.data));
      return status == null
          ? const Result.failure(UnknownFailure('Invalid status response'))
          : Result.success(status);
    } catch (e) {
      return Result.failure(_failure(e));
    }
  }

  String _orderPath(String childId, String orderId) =>
      '${_ordersPath(childId)}/${Uri.encodeComponent(orderId)}';

  @override
  Future<ApiResult<ParentPaymentIntent>> createPaymentIntent(
    String childId,
    String orderId, {
    required String idempotencyKey,
  }) async {
    if (_isDemoChild(childId)) {
      return Result.success(
        ParentPaymentIntent(
          orderId: orderId,
          paymentCode: 'PAYDEMO0001',
          amount: _demoOrders(childId)
              .where((o) => o.id == orderId)
              .fold<double>(0, (_, o) => o.totalAmount),
          expiresAt: _clock().add(const Duration(minutes: 15)),
          bankName: 'MB Bank',
          accountNumber: '0000000000',
          accountName: 'DEMO',
          transferContent: '40STUDY PAYDEMO0001',
        ),
      );
    }
    final dio = _dio;
    if (dio == null) return const Result.failure(UnknownFailure());
    try {
      // bank_transfer: backend trả bank_transfer_info để tự dựng VietQR
      // (qr_transfer chỉ trả JSON nội bộ, không quét được)
      final response = await dio
          .post<dynamic>(
            '${_orderPath(childId, orderId)}/payment-intent',
            data: const {'payment_method': 'bank_transfer'},
            options: Options(headers: {'Idempotency-Key': idempotencyKey}),
          )
          .timeout(_timeout);
      final intent = ParentPaymentIntent.tryParse(_unwrap(response.data));
      return intent == null
          ? const Result.failure(UnknownFailure('Invalid intent response'))
          : Result.success(intent);
    } catch (e) {
      return Result.failure(_failure(e));
    }
  }

  @override
  Future<ApiResult<ParentOrderPaymentStatus>> checkPayment(
    String childId,
    String orderId,
  ) async {
    if (_isDemoChild(childId)) return getPaymentStatus(childId, orderId);
    final dio = _dio;
    if (dio == null) return const Result.failure(UnknownFailure());
    try {
      final response = await dio
          .post<dynamic>(
            '${_orderPath(childId, orderId)}/check-payment',
            data: const <String, dynamic>{},
          )
          .timeout(_timeout);
      final status = ParentOrderPaymentStatus.tryParse(_unwrap(response.data));
      return status == null
          ? const Result.failure(UnknownFailure('Invalid status response'))
          : Result.success(status);
    } catch (e) {
      return Result.failure(_failure(e));
    }
  }

  @override
  Future<ApiResult<Uint8List>> getReceipt(
    String childId,
    String orderId,
  ) async {
    if (_isDemoChild(childId)) {
      return const Result.failure(ServerFailure(statusCode: 404));
    }
    final dio = _dio;
    if (dio == null) return const Result.failure(UnknownFailure());
    try {
      final response = await dio
          .get<List<int>>(
            '${_orderPath(childId, orderId)}/receipt',
            options: Options(responseType: ResponseType.bytes),
          )
          .timeout(_timeout);
      final bytes = response.data;
      return bytes == null || bytes.isEmpty
          ? const Result.failure(UnknownFailure('Empty receipt'))
          : Result.success(Uint8List.fromList(bytes));
    } catch (e) {
      return Result.failure(_receiptFailure(e) ?? _failure(e));
    }
  }

  // responseType bytes → body lỗi là byte JSON, mapper chung không đọc được
  // `code` (vd ERR_RECEIPT_NOT_AVAILABLE)
  Failure? _receiptFailure(Object e) {
    if (e is! DioException) return null;
    final response = e.response;
    final data = response?.data;
    if (data is! List<int>) return null;
    try {
      final body = jsonDecode(utf8.decode(data));
      if (body is! Map<String, dynamic>) return null;
      return DioErrorMapper.map(
        e.copyWith(
          response: Response<dynamic>(
            requestOptions: response!.requestOptions,
            statusCode: response.statusCode,
            data: body,
          ),
        ),
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<ApiResult<ParentChildOrder>> createChildOrder(
    String childId, {
    required List<String> courseIds,
    Map<String, String> classSelections = const {},
    String? couponCode,
    String? note,
    required String idempotencyKey,
    String? childName,
  }) async {
    // Con mẫu (dev) không tạo đơn thật
    if (_isDemoChild(childId)) return const Result.failure(UnknownFailure());
    final dio = _dio;
    if (dio == null) return const Result.failure(UnknownFailure());
    final coupon = couponCode?.trim();
    final text = note?.trim();
    try {
      final response = await dio
          .post<dynamic>(
            _ordersPath(childId),
            data: {
              'course_ids': courseIds,
              if (classSelections.isNotEmpty)
                'class_selections': [
                  for (final e in classSelections.entries)
                    {'course_id': e.key, 'class_id': e.value},
                ],
              if (coupon != null && coupon.isNotEmpty) 'coupon_code': coupon,
              if (text != null && text.isNotEmpty) 'note': text,
            },
            options: Options(headers: {'Idempotency-Key': idempotencyKey}),
          )
          .timeout(_timeout);
      final order = ParentChildOrder.tryParse(
        _unwrap(response.data),
        childId: childId,
        childName: childName,
      );
      return order == null
          ? const Result.failure(UnknownFailure('Invalid order response'))
          : Result.success(order);
    } catch (e) {
      return Result.failure(_failure(e));
    }
  }

  @override
  Future<ApiResult<void>> cancelChildOrder(
    String childId,
    String orderId,
  ) async {
    if (_isDemoChild(childId)) return const Result.failure(UnknownFailure());
    final dio = _dio;
    if (dio == null) return const Result.failure(UnknownFailure());
    try {
      await dio
          .post<dynamic>(
            '${_orderPath(childId, orderId)}/cancel',
            data: const <String, dynamic>{},
          )
          .timeout(_timeout);
      return const Result.success(null);
    } catch (e) {
      return Result.failure(_failure(e));
    }
  }

  @override
  Future<ApiResult<List<ParentOpenClass>>> getOpenClasses(
    String courseId,
  ) async {
    final dio = _dio;
    if (dio == null) return const Result.failure(UnknownFailure());
    try {
      final response = await dio
          .get<dynamic>(
            '/api/courses/${Uri.encodeComponent(courseId)}/open-classes',
          )
          .timeout(_timeout);
      final data = _unwrap(response.data);
      // `data: null` = khoá không có lớp mở
      if (data == null) return const Result.success([]);
      if (data is! List) {
        return const Result.failure(UnknownFailure('Invalid classes response'));
      }
      return Result.success(
        List.unmodifiable([for (final e in data) ?ParentOpenClass.tryParse(e)]),
      );
    } catch (e) {
      return Result.failure(_failure(e));
    }
  }

  dynamic _unwrap(dynamic body) =>
      body is Map<String, dynamic> && body.containsKey('data')
      ? body['data']
      : body;

  int? _int(Object? raw) => raw is num ? raw.toInt() : null;

  Failure _failure(Object e) {
    if (e is DioException) {
      final inner = e.error;
      return inner is Failure ? inner : DioErrorMapper.map(e);
    }
    if (e is TimeoutException) return const NetworkFailure.timeout();
    return UnknownFailure(e.runtimeType.toString());
  }

  // ---- Dữ liệu mẫu (chỉ bản dev, gắn nhãn DEMO trên UI) ----

  static const List<FamilyScopeChild> _demoChildren = [
    FamilyScopeChild(
      id: studentMinhId,
      name: 'Minh',
      className: '10A1',
      initialLetter: 'M',
      badgeColor: AchievementColors.blue,
    ),
    FamilyScopeChild(
      id: studentLanId,
      name: 'Lan',
      className: '7B',
      initialLetter: 'L',
      badgeColor: AchievementColors.pink,
    ),
  ];

  List<ParentChildOrder> _demoOrders(String childId) {
    final now = _clock();
    if (childId == studentMinhId) {
      return [
        ParentChildOrder(
          id: 'demo-minh-1',
          orderNumber: 'DEMO-0001',
          childId: childId,
          childName: 'Minh',
          status: ParentOrderStatus.pending,
          paymentState: ParentPaymentState.pending,
          items: const [
            ParentOrderItem(
              id: 'demo-item-1',
              courseName: 'Toán nâng cao 10',
              className: '10A1',
              price: 1500000,
              discountAmount: 100000,
              finalPrice: 1400000,
            ),
          ],
          subtotal: 1500000,
          discountAmount: 100000,
          totalAmount: 1400000,
          createdAt: now.subtract(const Duration(hours: 3)),
          expiresAt: now.add(const Duration(hours: 21)),
        ),
        ParentChildOrder(
          id: 'demo-minh-2',
          orderNumber: 'DEMO-0002',
          childId: childId,
          childName: 'Minh',
          status: ParentOrderStatus.completed,
          paymentState: ParentPaymentState.success,
          items: const [
            ParentOrderItem(
              id: 'demo-item-2',
              courseName: 'Vật lý 10',
              className: '10A1',
              price: 1000000,
              finalPrice: 1000000,
            ),
          ],
          subtotal: 1000000,
          totalAmount: 1000000,
          createdAt: now.subtract(const Duration(days: 20)),
          paidAt: now.subtract(const Duration(days: 20)),
        ),
      ];
    }
    if (childId == studentLanId) {
      return [
        ParentChildOrder(
          id: 'demo-lan-1',
          orderNumber: 'DEMO-0003',
          childId: childId,
          childName: 'Lan',
          status: ParentOrderStatus.expired,
          paymentState: ParentPaymentState.failed,
          items: const [
            ParentOrderItem(
              id: 'demo-item-3',
              courseName: 'Tiếng Anh 7',
              price: 800000,
              finalPrice: 800000,
            ),
          ],
          subtotal: 800000,
          totalAmount: 800000,
          createdAt: now.subtract(const Duration(days: 5)),
          expiresAt: now.subtract(const Duration(days: 4)),
        ),
      ];
    }
    return const [];
  }
}
