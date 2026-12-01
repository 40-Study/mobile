import 'package:study/core/error/result.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';

/// Mã 403 khi con chưa bật quyền "Thanh toán" cho phụ huynh.
const String kChildPaymentPermissionDeniedCode = 'ERR_CHILD_PERMISSION_DENIED';

/// Học phí phụ huynh — CHỈ XEM đơn của con (không thanh toán trên mobile).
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
}
