import 'dart:convert';

import 'package:equatable/equatable.dart';

// Parse helpers: decimal của backend có thể là number hoặc string
String? _text(Object? v) =>
    v is String && v.trim().isNotEmpty ? v.trim() : null;

double _money(Object? v) => switch (v) {
  final num n => n.toDouble(),
  final String s => double.tryParse(s) ?? 0,
  _ => 0,
};

int _int(Object? v) => switch (v) {
  final int n => n,
  final num n => n.toInt(),
  final String s => int.tryParse(s) ?? 0,
  _ => 0,
};

DateTime? _date(Object? v) =>
    v is String ? DateTime.tryParse(v)?.toLocal() : null;

/// Trạng thái đơn theo `model/order_status.go`
enum StudentOrderStatus {
  pending,
  processing,
  completed,
  failed,
  refunded,
  cancelled,
  expired,
  unknown;

  static StudentOrderStatus parse(Object? raw) => switch (raw) {
    'pending' => pending,
    'processing' => processing,
    'completed' => completed,
    'failed' => failed,
    'refunded' => refunded,
    'cancelled' => cancelled,
    'expired' => expired,
    _ => unknown,
  };

  /// Còn chờ trả tiền (chưa / đã mở phiên thanh toán)
  bool get isAwaitingPayment => this == pending || this == processing;
}

class StudentOrderItem extends Equatable {
  const StudentOrderItem({
    required this.courseId,
    required this.courseName,
    required this.price,
    required this.finalPrice,
    this.className,
  });

  final String courseId;
  final String courseName;
  final double price;
  final double finalPrice;
  final String? className;

  static StudentOrderItem? tryParse(Object? raw) {
    if (raw is! Map<String, dynamic>) return null;
    final courseId = _text(raw['course_id']);
    if (courseId == null) return null;
    return StudentOrderItem(
      courseId: courseId,
      courseName: _text(raw['course_name']) ?? '',
      price: _money(raw['price']),
      finalPrice: _money(raw['final_price']),
      className: _text(raw['class_name']),
    );
  }

  @override
  List<Object?> get props => [
    courseId,
    courseName,
    price,
    finalPrice,
    className,
  ];
}

/// `dto.OrderResponse`
class StudentOrder extends Equatable {
  const StudentOrder({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.subtotal,
    required this.discountAmount,
    required this.taxAmount,
    required this.totalAmount,
    required this.items,
    required this.createdAt,
    this.paymentMethod,
    this.paidAt,
    this.expiresAt,
    this.refundedAt,
    this.refundNeeded = false,
    this.purchasedByParent = false,
  });

  final String id;
  final String orderNumber;
  final StudentOrderStatus status;
  final double subtotal;
  final double discountAmount;
  final double taxAmount;
  final double totalAmount;
  final List<StudentOrderItem> items;
  final DateTime createdAt;
  final String? paymentMethod;
  final DateTime? paidAt;
  final DateTime? expiresAt;
  final DateTime? refundedAt;
  final bool refundNeeded;
  final bool purchasedByParent;

  static StudentOrder? tryParse(Object? raw) {
    if (raw is! Map<String, dynamic>) return null;
    final id = _text(raw['id']);
    final createdAt = _date(raw['created_at']);
    if (id == null || createdAt == null) return null;
    final items = raw['items'];
    return StudentOrder(
      id: id,
      orderNumber: _text(raw['order_number']) ?? '',
      status: StudentOrderStatus.parse(raw['status']),
      subtotal: _money(raw['subtotal']),
      discountAmount: _money(raw['discount_amount']),
      taxAmount: _money(raw['tax_amount']),
      totalAmount: _money(raw['total_amount']),
      items: List.unmodifiable(
        (items is List ? items : const <Object?>[])
            .map(StudentOrderItem.tryParse)
            .whereType<StudentOrderItem>(),
      ),
      createdAt: createdAt,
      paymentMethod: _text(raw['payment_method']),
      paidAt: _date(raw['paid_at']),
      expiresAt: _date(raw['expires_at']),
      refundedAt: _date(raw['refunded_at']),
      refundNeeded: raw['refund_needed'] == true,
      purchasedByParent: raw['purchased_by_parent'] == true,
    );
  }

  @override
  List<Object?> get props => [
    id,
    orderNumber,
    status,
    subtotal,
    discountAmount,
    taxAmount,
    totalAmount,
    items,
    createdAt,
    paymentMethod,
    paidAt,
    expiresAt,
    refundedAt,
    refundNeeded,
    purchasedByParent,
  ];
}

class StudentOrderPage extends Equatable {
  const StudentOrderPage({
    required this.orders,
    required this.page,
    required this.totalPages,
  });

  final List<StudentOrder> orders;
  final int page;
  final int totalPages;

  bool get hasMore => page < totalPages;

  /// `dto.OrderListResponse`; null khi sai shape
  static StudentOrderPage? tryParse(Object? raw) {
    if (raw is! Map<String, dynamic> || raw['orders'] is! List) return null;
    return StudentOrderPage(
      orders: List.unmodifiable(
        (raw['orders'] as List)
            .map(StudentOrder.tryParse)
            .whereType<StudentOrder>(),
      ),
      page: _int(raw['page']),
      totalPages: _int(raw['total_pages']),
    );
  }

  @override
  List<Object?> get props => [orders, page, totalPages];
}

/// Thông tin chuyển khoản dùng chung cho đơn khoá học và mua xu
class StudentPaymentIntent extends Equatable {
  const StudentPaymentIntent({
    required this.paymentCode,
    required this.amount,
    this.expiresAt,
    this.bankName,
    this.accountNumber,
    this.accountName,
    this.transferContent,
    this.order,
  });

  final String paymentCode;
  final double amount;

  /// Đơn kèm theo (mã đơn, khoá) — null với mua xu / khi chưa tải được
  final StudentOrder? order;

  /// null với mua xu (mã nạp xu không hết hạn)
  final DateTime? expiresAt;
  final String? bankName;
  final String? accountNumber;
  final String? accountName;
  final String? transferContent;

  String get content => transferContent ?? paymentCode;

  StudentPaymentIntent withOrder(StudentOrder? order) => StudentPaymentIntent(
    paymentCode: paymentCode,
    amount: amount,
    expiresAt: expiresAt,
    bankName: bankName,
    accountNumber: accountNumber,
    accountName: accountName,
    transferContent: transferContent,
    order: order,
  );

  /// `dto.PaymentIntentResponse`: qr_transfer có `qr_content` (JSON),
  /// bank_transfer có `bank_transfer_info`
  static StudentPaymentIntent? tryParseOrder(Object? raw) {
    if (raw is! Map<String, dynamic>) return null;
    final code = _text(raw['payment_code']);
    final expiresAt = _date(raw['expired_at']);
    final amount = _money(raw['amount']);
    // Thiếu số tiền → lỗi dữ liệu, không dựng QR 0đ
    if (code == null || expiresAt == null || amount <= 0) return null;
    var info = raw['bank_transfer_info'];
    if (info is! Map<String, dynamic>) {
      info = _qrContent(raw['qr_content']);
    }
    final map = info is Map<String, dynamic> ? info : const <String, dynamic>{};
    return StudentPaymentIntent(
      paymentCode: code,
      amount: amount,
      expiresAt: expiresAt,
      bankName: _text(map['bank_name'] ?? map['bank']),
      accountNumber: _text(map['account_number'] ?? map['account']),
      accountName: _text(map['account_name']),
      transferContent: _text(map['content']),
    );
  }

  static Map<String, dynamic>? _qrContent(Object? raw) {
    if (raw is! String || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      return null;
    }
  }

  @override
  List<Object?> get props => [
    paymentCode,
    amount,
    expiresAt,
    bankName,
    accountNumber,
    accountName,
    transferContent,
    order,
  ];
}

/// Kết quả một lần kiểm tra thanh toán
enum StudentPaymentOutcome { paid, waiting, expired, cancelled, failed }

class StudentPaymentCheck extends Equatable {
  const StudentPaymentCheck({
    required this.outcome,
    this.reconciling = false,
    this.bankUnavailable = false,
    this.latePaymentReceived = false,
  });

  final StudentPaymentOutcome outcome;
  final bool reconciling;
  final bool bankUnavailable;
  final bool latePaymentReceived;

  /// `dto.PaymentStatusResponse` (payment-status / check-payment)
  static StudentPaymentCheck? tryParseOrder(Object? raw) {
    if (raw is! Map<String, dynamic>) return null;
    final status = StudentOrderStatus.parse(raw['status']);
    final outcome = switch (status) {
      StudentOrderStatus.completed => StudentPaymentOutcome.paid,
      StudentOrderStatus.pending ||
      StudentOrderStatus.processing => StudentPaymentOutcome.waiting,
      StudentOrderStatus.expired => StudentPaymentOutcome.expired,
      StudentOrderStatus.cancelled => StudentPaymentOutcome.cancelled,
      StudentOrderStatus.failed ||
      StudentOrderStatus.refunded => StudentPaymentOutcome.failed,
      StudentOrderStatus.unknown => null,
    };
    if (outcome == null) return null;
    return StudentPaymentCheck(
      outcome: outcome,
      reconciling: raw['reconciling'] == true,
      bankUnavailable: raw['bank_unavailable'] == true,
      latePaymentReceived: raw['late_payment_received'] == true,
    );
  }

  @override
  List<Object?> get props => [
    outcome,
    reconciling,
    bankUnavailable,
    latePaymentReceived,
  ];
}

/// `dto.CoinPackageResponse`
class CoinPackage extends Equatable {
  const CoinPackage({
    required this.id,
    required this.name,
    required this.coinAmount,
    required this.bonusAmount,
    required this.price,
    this.discountPercent = 0,
    this.isFeatured = false,
  });

  final String id;
  final String name;
  final int coinAmount;
  final int bonusAmount;
  final double price;
  final int discountPercent;
  final bool isFeatured;

  int get totalCoins => coinAmount + bonusAmount;

  /// Giá gốc trước giảm; null khi không giảm
  double? get originalPrice => discountPercent > 0 && discountPercent < 100
      ? price * 100 / (100 - discountPercent)
      : null;

  static CoinPackage? tryParse(Object? raw) {
    if (raw is! Map<String, dynamic>) return null;
    final id = _text(raw['id']);
    final coins = _int(raw['coin_amount']);
    final price = _money(raw['price']);
    // Bỏ gói lỗi dữ liệu: không có id / xu / giá
    if (id == null || coins <= 0 || price <= 0) return null;
    return CoinPackage(
      id: id,
      name: _text(raw['name']) ?? '',
      coinAmount: coins,
      bonusAmount: _int(raw['bonus_amount']) < 0
          ? 0
          : _int(raw['bonus_amount']),
      price: price,
      discountPercent: _int(raw['discount_percent']).clamp(0, 100),
      isFeatured: raw['is_featured'] == true,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    coinAmount,
    bonusAmount,
    price,
    discountPercent,
    isFeatured,
  ];
}

enum CoinPurchaseStatus {
  pending,
  completed,
  failed,
  refunded,
  unknown;

  static CoinPurchaseStatus parse(Object? raw) => switch (raw) {
    'PENDING' => pending,
    'COMPLETED' => completed,
    'FAILED' => failed,
    'REFUNDED' => refunded,
    _ => unknown,
  };
}

/// `dto.CoinPurchaseResponse`
class CoinPurchase extends Equatable {
  const CoinPurchase({
    required this.id,
    required this.coinAmount,
    required this.bonusAmount,
    required this.price,
    required this.status,
    required this.createdAt,
    this.paymentReference,
    this.bankName,
    this.accountNumber,
    this.accountName,
    this.transferContent,
  });

  final String id;
  final int coinAmount;
  final int bonusAmount;
  final double price;
  final CoinPurchaseStatus status;
  final DateTime createdAt;
  final String? paymentReference;
  final String? bankName;
  final String? accountNumber;
  final String? accountName;
  final String? transferContent;

  int get totalCoins => coinAmount + bonusAmount;

  /// Phiên chuyển khoản; null khi thiếu mã thanh toán / giá
  StudentPaymentIntent? get intent {
    final code = paymentReference;
    if (code == null || price <= 0) return null;
    return StudentPaymentIntent(
      paymentCode: code,
      amount: price,
      bankName: bankName,
      accountNumber: accountNumber,
      accountName: accountName,
      transferContent: transferContent,
    );
  }

  static CoinPurchase? tryParse(Object? raw) {
    if (raw is! Map<String, dynamic>) return null;
    final id = _text(raw['id']);
    final createdAt = _date(raw['created_at']);
    if (id == null || createdAt == null) return null;
    final info = raw['bank_transfer_info'];
    final bank = info is Map<String, dynamic>
        ? info
        : const <String, dynamic>{};
    return CoinPurchase(
      id: id,
      coinAmount: _int(raw['coin_amount']),
      bonusAmount: _int(raw['bonus_amount']),
      price: _money(raw['price']),
      status: CoinPurchaseStatus.parse(raw['status']),
      createdAt: createdAt,
      paymentReference: _text(raw['payment_reference']),
      bankName: _text(bank['bank_name']),
      accountNumber: _text(bank['account_number']),
      accountName: _text(bank['account_name']),
      transferContent: _text(bank['content']),
    );
  }

  @override
  List<Object?> get props => [
    id,
    coinAmount,
    bonusAmount,
    price,
    status,
    createdAt,
    paymentReference,
    bankName,
    accountNumber,
    accountName,
    transferContent,
  ];
}

class CoinPurchasePage extends Equatable {
  const CoinPurchasePage({
    required this.purchases,
    required this.page,
    required this.totalCount,
    required this.limit,
  });

  final List<CoinPurchase> purchases;
  final int page;
  final int totalCount;
  final int limit;

  bool get hasMore => page * limit < totalCount;

  /// `dto.CoinPurchaseListResponse`
  static CoinPurchasePage? tryParse(Object? raw) {
    if (raw is! Map<String, dynamic> || raw['purchases'] is! List) return null;
    return CoinPurchasePage(
      purchases: List.unmodifiable(
        (raw['purchases'] as List)
            .map(CoinPurchase.tryParse)
            .whereType<CoinPurchase>(),
      ),
      page: _int(raw['page']),
      totalCount: _int(raw['total_count']),
      limit: _int(raw['limit']),
    );
  }

  @override
  List<Object?> get props => [purchases, page, totalCount, limit];
}
