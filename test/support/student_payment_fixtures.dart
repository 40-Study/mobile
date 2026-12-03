import 'package:flutter/widgets.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/data/friends/friend_models.dart';
import 'package:study/features/student/data/friends/friends_repository.dart';
import 'package:study/features/student/data/payments/student_payment_models.dart';
import 'package:study/features/student/presentation/commerce/orders/student_order_detail_screen.dart';
import 'package:study/features/student/presentation/commerce/orders/student_orders_screen.dart';
import 'package:study/features/student/presentation/commerce/payment/open_student_payment.dart';
import 'package:study/features/student/presentation/commerce/payment/student_payment_qr_screen.dart';
import 'package:study/features/student/presentation/commerce/payment/student_payment_result_screen.dart';
import 'package:study/features/student/presentation/wallet/coins/coin_gift_screen.dart';
import 'package:study/features/student/presentation/wallet/coins/coin_purchase_history_screen.dart';
import 'package:study/features/student/presentation/wallet/coins/coin_purchase_screen.dart';

import 'student_payment_fake.dart';

export 'student_payment_fake.dart';

/// Bạn bè rỗng cho sheet chọn người nhận
class _NoFriends implements FriendsRepository {
  @override
  Future<ApiResult<FriendPage<FriendItem>>> listFriends({
    int page = 1,
    String? keyword,
  }) async => const Result.success(FriendPage(items: [], total: 0, page: 1));

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      Future.value(const Result<Object?, Failure>.failure(UnknownFailure()));
}

List<Widget> createStudentPaymentFixtures() {
  final repo = FakeStudentPaymentRepository()
    ..pages = {
      null: Result.success(
        StudentOrderPage(orders: [testPaymentOrder], page: 1, totalPages: 1),
      ),
    };
  return [
    StudentPaymentQrScreen(
      orderId: 'order-1',
      method: StudentPaymentMethod.qrTransfer,
      repository: repo,
    ),
    StudentPaymentResultScreen(
      outcome: StudentPaymentResultOutcome.success,
      orderId: 'order-1',
      order: testPaymentOrder,
      repository: repo,
    ),
    StudentOrdersScreen(repository: repo),
    StudentOrderDetailScreen(orderId: 'order-1', repository: repo),
    CoinPurchaseScreen(repository: repo),
    CoinPurchaseHistoryScreen(repository: repo),
    CoinGiftScreen(
      receiver: const CoinGiftReceiver(id: 'u2', name: 'Lê Mai'),
      repository: repo,
      friendsRepository: _NoFriends(),
    ),
  ];
}
