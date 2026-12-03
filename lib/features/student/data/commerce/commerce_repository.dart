import 'dart:async';

import 'package:dio/dio.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/di/di_container.dart';

import 'commerce_api_client.dart';
import 'commerce_models.dart';

/// Mục chọn lớp gửi kèm POST /orders.
typedef ClassSelection = ({String courseId, String classId});

class CommerceRepository {
  CommerceRepository(this._api);

  final CommerceApiClient _api;

  /// Backend cho limit tối đa 100
  static const voucherPageSize = 50;

  // Badge giỏ hàng ở nhiều màn cùng nghe một nguồn
  final _cartCount = StreamController<int>.broadcast();
  int? _lastCount;

  Stream<int> get cartCountChanges => _cartCount.stream;
  int? get lastCartCount => _lastCount;

  /// Logout / đổi tài khoản: quên số cũ, badge đang mở về 0
  void resetSession() => _setCount(0, remember: false);

  void _setCount(int count, {bool remember = true}) {
    _lastCount = remember ? count : null;
    if (!_cartCount.isClosed) _cartCount.add(count);
  }

  Future<ApiResult<T>> _guard<T>(Future<T> Function() work) async {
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

  Future<ApiResult<Cart>> getCart() => _guard(() async {
    final res = await _api.getCart();
    final cart = Cart.parse(commerceMap(res.data)['data']);
    _setCount(cart.count);
    return cart;
  });

  /// 409 "đã có trong giỏ" coi như thành công
  Future<ApiResult<void>> addToCart(String courseId, {String? classId}) async {
    final result = await _guard(() async {
      await _api.addToCart({'course_id': courseId, 'class_id': ?classId});
    });
    final failure = result.errorOrNull;
    if (failure != null && !isAlreadyInCart(failure)) return result;
    await getCart();
    return const Result.success(null);
  }

  Future<ApiResult<void>> removeFromCart(String courseId) => _guard(() async {
    await _api.removeFromCart({
      'course_ids': [courseId],
    });
    if (_lastCount case final n? when n > 0) _setCount(n - 1);
  });

  Future<ApiResult<void>> clearCart() => _guard(() async {
    await _api.clearCart();
    _setCount(0);
  });

  /// Trả lại tên lớp server xác nhận (null khi bỏ chọn / khoá tự học)
  Future<ApiResult<String?>> setCartClass(String courseId, String? classId) =>
      _guard(() async {
        final res = await _api.setCartClass(courseId, {'class_id': classId});
        final item = CartItem.tryParse(commerceMap(res.data)['data']);
        if (item == null) throw const FormatException();
        return item.className;
      });

  Future<ApiResult<List<OpenClass>>> openClasses(
    String courseId,
  ) => _guard(() async {
    final raw = commerceMap((await _api.openClasses(courseId)).data)['data'];
    if (raw != null && raw is! List) throw const FormatException();
    return List<OpenClass>.unmodifiable(
      (raw as List? ?? const []).map(OpenClass.tryParse).whereType<OpenClass>(),
    );
  });

  Future<ApiResult<VoucherPage<Voucher>>> publicVouchers({int offset = 0}) =>
      _guard(() async {
        final j = commerceMap(
          (await _api.publicVouchers(
            limit: voucherPageSize,
            offset: offset,
          )).data,
        );
        return _page(j, Voucher.tryParse);
      });

  Future<ApiResult<VoucherPage<SavedVoucher>>> myVouchers({int offset = 0}) =>
      _guard(() async {
        final j = commerceMap(
          (await _api.myVouchers(limit: voucherPageSize, offset: offset)).data,
        );
        return _page(j, SavedVoucher.tryParse);
      });

  /// Mọi voucher_id đã lưu: `/vouchers/public` không có cờ theo user nên
  /// phải gom từ `/vouchers/me` (limit 100, tối đa [maxPages] trang)
  Future<ApiResult<Set<String>>> savedVoucherIds({int maxPages = 10}) =>
      _guard(() async {
        final ids = <String>{};
        var offset = 0;
        for (var page = 0; page < maxPages; page++) {
          final j = commerceMap(
            (await _api.myVouchers(limit: 100, offset: offset)).data,
          );
          final batch = _page(j, SavedVoucher.tryParse);
          ids.addAll(batch.items.map((v) => v.voucherId));
          final raw = j['vouchers'] as List? ?? const [];
          offset += raw.length;
          if (raw.isEmpty || offset >= batch.total) break;
        }
        return ids;
      });

  Future<ApiResult<Voucher>> voucherByCode(String code) =>
      _guard(() async => Voucher.parse((await _api.voucherByCode(code)).data));

  Future<ApiResult<void>> saveVoucher(String voucherId) => _guard(() async {
    await _api.saveVoucher(voucherId, {'source': 'manual'});
  });

  Future<ApiResult<void>> unsaveVoucher(String voucherId) => _guard(() async {
    await _api.unsaveVoucher(voucherId);
  });

  /// [idempotencyKey] giữ nguyên khi bấm lại cùng một đơn để không tạo trùng
  Future<ApiResult<CreatedOrder>> createOrder({
    required OrderSource source,
    required List<String> courseIds,
    required List<ClassSelection> classSelections,
    required String idempotencyKey,
    String? couponCode,
    String? note,
  }) => _guard(() async {
    final res = await _api.createOrder({
      'source': source.apiValue,
      'course_ids': courseIds,
      if (classSelections.isNotEmpty)
        'class_selections': [
          for (final s in classSelections)
            {'course_id': s.courseId, 'class_id': s.classId},
        ],
      if (couponCode != null && couponCode.isNotEmpty)
        'coupon_code': couponCode,
      if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
      'idempotency_key': idempotencyKey,
    });
    final order = CreatedOrder.parse(res.data);
    // Đơn từ giỏ: server không xoá giỏ tới khi thanh toán, nên đọc lại số lượng
    if (source == OrderSource.cart) unawaited(getCart());
    return order;
  });

  VoucherPage<T> _page<T>(Map<String, dynamic> j, T? Function(Object?) parse) {
    final raw = j['vouchers'];
    final total = j['total_count'];
    if ((raw != null && raw is! List) || total is! int || total < 0) {
      throw const FormatException();
    }
    return VoucherPage(
      (raw as List? ?? const []).map(parse).whereType<T>().toList(),
      total,
    );
  }

  void dispose() => _cartCount.close();
}

/// 409 ERR_CONFLICT + `error` "course already in cart" (cart_service.go)
bool isAlreadyInCart(Failure f) =>
    f is ServerFailure &&
    f.statusCode == 409 &&
    (f.code == null || f.code == _genericConflictCode) &&
    _legacyText(f).contains('already in cart');

/// 409 + câu `error` "already enrolled" (`cart_service.go`)
bool isAlreadyEnrolled(Failure f) =>
    f is ServerFailure &&
    f.statusCode == 409 &&
    _legacyText(f).contains('enrolled');

// Mã middleware tự gắn cho 409 không có mã riêng
const _genericConflictCode = 'ERR_CONFLICT';

// Câu tiếng Anh cũ nằm ở `error`; backend cũ chỉ có `message`
String _legacyText(ServerFailure f) =>
    '${f.detail ?? ''} ${f.message ?? ''}'.toLowerCase();

/// Gọi trong clearSession: reset repo singleton nếu đã đăng ký
Future<void> clearCommerceSession() async {
  if (diContainer.isRegistered<CommerceRepository>()) {
    diContainer<CommerceRepository>().resetSession();
  }
}
