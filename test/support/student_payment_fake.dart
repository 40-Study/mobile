import 'package:study/core/error/result.dart';
import 'package:study/features/student/data/payments/student_payment_models.dart';
import 'package:study/features/student/data/payments/student_payment_repository.dart';

final testPaymentOrder = StudentOrder(
  id: 'order-1',
  orderNumber: 'DH24120017',
  status: StudentOrderStatus.processing,
  subtotal: 2090000,
  discountAmount: 300000,
  taxAmount: 0,
  totalAmount: 1790000,
  items: const [
    StudentOrderItem(
      courseId: 'course-1',
      courseName: 'Lập trình Python cơ bản',
      price: 1200000,
      finalPrice: 1200000,
      className: 'PY-12',
    ),
    StudentOrderItem(
      courseId: 'course-2',
      courseName: 'Toán 9 nâng cao',
      price: 890000,
      finalPrice: 590000,
    ),
  ],
  createdAt: DateTime(2026, 12, 2, 19, 2),
  paymentMethod: 'qr_transfer',
  expiresAt: DateTime(2099, 12, 2, 19, 18),
);

final testCoinPurchase = CoinPurchase(
  id: 'purchase-1',
  coinAmount: 500,
  bonusAmount: 50,
  price: 45000,
  status: CoinPurchaseStatus.pending,
  createdAt: DateTime(2026, 12, 2),
  paymentReference: 'COINABC123',
  bankName: 'MB Bank',
  accountNumber: '080123456789',
  accountName: 'CTCP Giao duc 40Study',
  transferContent: '40STUDY COINABC123',
);

/// Repo giả cho fixture + test: mỗi API trả field tương ứng
class FakeStudentPaymentRepository implements StudentPaymentRepository {
  ApiResult<StudentPaymentIntent> intent = Result.success(
    StudentPaymentIntent(
      paymentCode: 'PAYABC',
      amount: 1790000,
      expiresAt: DateTime(2099),
      bankName: 'MB Bank',
      accountNumber: '080123456789',
      transferContent: '40STUDY PAYABC',
    ),
  );
  ApiResult<StudentPaymentCheck> check = const Result.success(
    StudentPaymentCheck(outcome: StudentPaymentOutcome.waiting),
  );
  ApiResult<StudentOrder> orderResult = Result.success(testPaymentOrder);
  ApiResult<void> cancelResult = const Result.success(null);
  Map<String?, ApiResult<StudentOrderPage>> pages = {};
  ApiResult<int> balance = const Result.success(1250);
  ApiResult<List<CoinPackage>> packages = const Result.success([
    CoinPackage(
      id: 'p1',
      name: '100',
      coinAmount: 100,
      bonusAmount: 0,
      price: 10000,
    ),
    CoinPackage(
      id: 'p2',
      name: '500',
      coinAmount: 500,
      bonusAmount: 50,
      price: 45000,
      discountPercent: 10,
      isFeatured: true,
    ),
  ]);
  ApiResult<CoinPurchase> purchase = Result.success(testCoinPurchase);
  ApiResult<CoinPurchasePage> purchases = Result.success(
    CoinPurchasePage(
      purchases: [testCoinPurchase],
      page: 1,
      totalCount: 1,
      limit: 20,
    ),
  );
  ApiResult<int> gift = const Result.success(1150);
  ApiResult<bool> recentGift = const Result.success(false);

  final calls = <String>[];

  @override
  Future<ApiResult<StudentPaymentIntent>> createPaymentIntent(
    String orderId,
    String paymentMethod,
  ) async {
    calls.add('intent:$paymentMethod');
    return intent;
  }

  @override
  Future<ApiResult<StudentPaymentCheck>> paymentStatus(String orderId) async {
    calls.add('status');
    return check;
  }

  @override
  Future<ApiResult<StudentPaymentCheck>> checkPayment(String orderId) async {
    calls.add('check');
    return check;
  }

  @override
  Future<ApiResult<StudentOrderPage>> myOrders({
    int page = 1,
    String? status,
  }) async {
    calls.add('orders:$status:$page');
    return pages[status] ??
        const Result.success(
          StudentOrderPage(orders: [], page: 1, totalPages: 1),
        );
  }

  @override
  Future<ApiResult<StudentOrder>> order(String orderId) async {
    calls.add('order');
    return orderResult;
  }

  @override
  Future<ApiResult<void>> cancelOrder(String orderId) async {
    calls.add('cancel');
    return cancelResult;
  }

  @override
  Future<ApiResult<int>> coinBalance() async => balance;

  @override
  Future<ApiResult<List<CoinPackage>>> coinPackages() async => packages;

  @override
  Future<ApiResult<CoinPurchase>> createCoinPurchase(String packageId) async {
    calls.add('purchase:$packageId');
    return purchase;
  }

  @override
  Future<ApiResult<CoinPurchase>> verifyCoinPurchase(String purchaseId) async {
    calls.add('verify');
    return purchase;
  }

  @override
  Future<ApiResult<CoinPurchasePage>> coinPurchases({int page = 1}) async =>
      purchases;

  @override
  Future<ApiResult<int>> sendCoinGift({
    required String receiverId,
    required int amount,
    String? message,
  }) async {
    calls.add('gift:$receiverId:$amount');
    return gift;
  }

  @override
  Future<ApiResult<bool>> hasRecentGift({
    required String receiverId,
    required int amount,
    required DateTime since,
  }) async {
    calls.add('recentGift:$receiverId:$amount');
    return recentGift;
  }
}
