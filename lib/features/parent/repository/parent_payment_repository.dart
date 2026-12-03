import 'dart:typed_data';

import 'package:study/core/error/result.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/data/models/parent_open_class.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';

/// Mã 403 khi con chưa bật quyền "Thanh toán" cho phụ huynh.
const String kChildPaymentPermissionDeniedCode = 'ERR_CHILD_PERMISSION_DENIED';

/// Học phí phụ huynh: xem và trả hộ đơn con đã tạo (VietQR trong app).
abstract class ParentPaymentRepository {
  /// true = dữ liệu mẫu (chỉ bản dev), UI phải gắn nhãn demo
  bool get isDemoMode;

  Future<ApiResult<List<FamilyScopeChild>>> getChildren();

  /// `GET /api/parent/children/:id/orders`
  Future<ApiResult<ParentOrderPage>> getChildOrders(
    String childId, {
    String? childName,
    ParentOrderStatus? status,
    int page = 1,
    int limit = 50,
  });

  /// `GET /api/parent/children/:id/orders/:orderId`
  Future<ApiResult<ParentChildOrder>> getChildOrder(
    String childId,
    String orderId, {
    String? childName,
  });

  /// `GET …/orders/:orderId/payment-status` (chỉ đọc)
  Future<ApiResult<ParentOrderPaymentStatus>> getPaymentStatus(
    String childId,
    String orderId,
  );

  /// `POST …/orders/:orderId/payment-intent` — [idempotencyKey] gửi qua header
  /// `Idempotency-Key`; retry cùng phiên phải dùng lại cùng key
  Future<ApiResult<ParentPaymentIntent>> createPaymentIntent(
    String childId,
    String orderId, {
    required String idempotencyKey,
  });

  /// `POST …/orders/:orderId/check-payment` ("Tôi đã chuyển khoản")
  Future<ApiResult<ParentOrderPaymentStatus>> checkPayment(
    String childId,
    String orderId,
  );

  /// `GET …/orders/:orderId/receipt` — bytes PDF
  Future<ApiResult<Uint8List>> getReceipt(String childId, String orderId);

  /// `POST /parent/children/:id/orders` — mua ngay cho con (tối đa 10 khoá).
  /// [classSelections]: courseId → classId cho khoá học theo lớp.
  /// [idempotencyKey] (header Idempotency-Key) giữ nguyên khi thử lại.
  Future<ApiResult<ParentChildOrder>> createChildOrder(
    String childId, {
    required List<String> courseIds,
    Map<String, String> classSelections = const {},
    String? couponCode,
    String? note,
    required String idempotencyKey,
    String? childName,
  });

  /// `POST …/orders/:orderId/cancel` — chỉ huỷ được đơn chính mình mua cho con.
  Future<ApiResult<void>> cancelChildOrder(String childId, String orderId);

  /// `GET /courses/:id/open-classes` — lớp đang mở để chọn lớp cho con.
  Future<ApiResult<List<ParentOpenClass>>> getOpenClasses(String courseId);
}
