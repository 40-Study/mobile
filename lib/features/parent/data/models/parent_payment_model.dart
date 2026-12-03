import 'package:equatable/equatable.dart';

/// `status` của đơn — cùng tập với /orders (backend orderDTO).
enum ParentOrderStatus {
  pending,
  processing,
  completed,
  failed,
  cancelled,
  refunded,
  expired,
  unknown;

  static ParentOrderStatus parse(Object? raw) {
    final value = raw is String ? raw.trim().toLowerCase() : '';
    return ParentOrderStatus.values.firstWhere(
      (s) => s.name == value && s != ParentOrderStatus.unknown,
      orElse: () => ParentOrderStatus.unknown,
    );
  }

  /// Query `?status=` gửi backend (unknown = không lọc)
  String? get queryValue => this == ParentOrderStatus.unknown ? null : name;
}

/// `payment_state` rút gọn backend tính riêng cho phụ huynh.
enum ParentPaymentState {
  pending,
  success,
  failed,
  unknown;

  static ParentPaymentState parse(Object? raw) {
    final value = raw is String ? raw.trim().toLowerCase() : '';
    return ParentPaymentState.values.firstWhere(
      (s) => s.name == value,
      orElse: () => ParentPaymentState.unknown,
    );
  }
}

// Go decimal serialize thành chuỗi ("150000") — nhận cả số lẫn chuỗi
double _money(Object? raw) {
  if (raw is num) return raw.toDouble();
  if (raw is String) return double.tryParse(raw.trim()) ?? 0;
  return 0;
}

DateTime? _date(Object? raw) =>
    raw is String && raw.isNotEmpty ? DateTime.tryParse(raw)?.toLocal() : null;

String? _text(Object? raw) {
  if (raw is! String) return null;
  final value = raw.trim();
  return value.isEmpty ? null : value;
}

/// Một khoá học trong đơn.
class ParentOrderItem extends Equatable {
  const ParentOrderItem({
    required this.id,
    required this.courseName,
    required this.finalPrice,
    this.price = 0,
    this.discountAmount = 0,
    this.className,
    this.courseId,
  });

  static ParentOrderItem? tryParse(Object? raw) {
    if (raw is! Map<String, dynamic>) return null;
    final name = _text(raw['course_name']);
    if (name == null) return null;
    return ParentOrderItem(
      id: _text(raw['id']) ?? name,
      courseName: name,
      price: _money(raw['price']),
      discountAmount: _money(raw['discount_amount']),
      finalPrice: _money(raw['final_price']),
      className: _text(raw['class_name']),
      courseId: _text(raw['course_id']),
    );
  }

  final String id;

  /// Khớp đơn chờ với khoá đang xem (thay cho so tên).
  final String? courseId;
  final String courseName;
  final double price;
  final double discountAmount;
  final double finalPrice;
  final String? className;

  @override
  List<Object?> get props => [
    id,
    courseName,
    price,
    discountAmount,
    finalPrice,
    className,
    courseId,
  ];
}

/// Đơn khoá học con đã tạo (góc nhìn phụ huynh, chỉ xem).
class ParentChildOrder extends Equatable {
  const ParentChildOrder({
    required this.id,
    required this.orderNumber,
    required this.childId,
    required this.status,
    required this.paymentState,
    required this.totalAmount,
    required this.createdAt,
    this.childName,
    this.items = const [],
    this.subtotal = 0,
    this.discountAmount = 0,
    this.taxAmount = 0,
    this.currency = 'VND',
    this.paidAt,
    this.expiresAt,
    this.purchasedByParent = false,
    this.purchaserId,
  });

  /// null khi thiếu id/order_number — bỏ dòng hỏng thay vì vỡ cả list
  static ParentChildOrder? tryParse(
    Object? raw, {
    required String childId,
    String? childName,
  }) {
    if (raw is! Map<String, dynamic>) return null;
    final id = _text(raw['id']);
    final number = _text(raw['order_number']);
    final createdAt = _date(raw['created_at']);
    if (id == null || number == null || createdAt == null) return null;
    final items = raw['items'] is List
        ? (raw['items'] as List)
              .map(ParentOrderItem.tryParse)
              .whereType<ParentOrderItem>()
              .toList()
        : const <ParentOrderItem>[];
    return ParentChildOrder(
      id: id,
      orderNumber: number,
      childId: childId,
      childName: childName,
      status: ParentOrderStatus.parse(raw['status']),
      paymentState: ParentPaymentState.parse(raw['payment_state']),
      items: List.unmodifiable(items),
      subtotal: _money(raw['subtotal']),
      discountAmount: _money(raw['discount_amount']),
      taxAmount: _money(raw['tax_amount']),
      totalAmount: _money(raw['total_amount']),
      currency: _text(raw['currency']) ?? 'VND',
      createdAt: createdAt,
      paidAt: _date(raw['paid_at']),
      expiresAt: _date(raw['expires_at']),
      purchasedByParent: raw['purchased_by_parent'] == true,
      purchaserId: _text(raw['purchaser_id']),
    );
  }

  final String id;
  final String orderNumber;
  final String childId;
  final String? childName;
  final ParentOrderStatus status;
  final ParentPaymentState paymentState;
  final List<ParentOrderItem> items;
  final double subtotal;
  final double discountAmount;
  final double taxAmount;
  final double totalAmount;
  final String currency;
  final DateTime createdAt;
  final DateTime? paidAt;
  final DateTime? expiresAt;

  /// Người đặt khác con (phụ huynh mua cho con).
  final bool purchasedByParent;

  /// `purchaser_id` = người đặt đơn; chỉ người này huỷ được đơn mua hộ.
  final String? purchaserId;

  /// Phụ huynh [viewerId] được huỷ: đơn do chính mình đặt và còn chờ trả.
  bool canBeCancelledBy(String? viewerId, DateTime now) =>
      purchasedByParent &&
      isPayable(now) &&
      (viewerId == null || purchaserId == null || purchaserId == viewerId);

  bool get isPaid => paymentState == ParentPaymentState.success;

  /// Đơn còn mở để trả (giống `canPay` của web, trừ phần trả hộ)
  bool isPayable(DateTime now) =>
      paymentState == ParentPaymentState.pending &&
      (status == ParentOrderStatus.pending ||
          status == ParentOrderStatus.processing) &&
      (expiresAt == null || expiresAt!.isAfter(now));

  /// Quá hạn = còn chờ trả nhưng đã qua hạn giữ chỗ; đơn `expired` coi như huỷ
  bool isOverdue(DateTime now) =>
      paymentState == ParentPaymentState.pending &&
      expiresAt != null &&
      !expiresAt!.isAfter(now);

  /// Đang đối soát với ngân hàng — vẫn tính là chờ thanh toán
  bool get isReconciling => paymentState == ParentPaymentState.unknown;

  /// Tên hiển thị: các khoá trong đơn, fallback mã đơn
  String? get courseTitle {
    final names = items.map((i) => i.courseName).toList();
    return names.isEmpty ? null : names.join(', ');
  }

  String? get className {
    final names = items
        .map((i) => i.className)
        .whereType<String>()
        .toSet()
        .toList();
    return names.isEmpty ? null : names.join(', ');
  }

  ParentChildOrder copyWith({
    ParentOrderStatus? status,
    ParentPaymentState? paymentState,
    DateTime? paidAt,
  }) => ParentChildOrder(
    id: id,
    orderNumber: orderNumber,
    childId: childId,
    childName: childName,
    status: status ?? this.status,
    paymentState: paymentState ?? this.paymentState,
    items: items,
    subtotal: subtotal,
    discountAmount: discountAmount,
    taxAmount: taxAmount,
    totalAmount: totalAmount,
    currency: currency,
    createdAt: createdAt,
    paidAt: paidAt ?? this.paidAt,
    expiresAt: expiresAt,
    purchasedByParent: purchasedByParent,
    purchaserId: purchaserId,
  );

  @override
  List<Object?> get props => [
    id,
    orderNumber,
    childId,
    childName,
    status,
    paymentState,
    items,
    subtotal,
    discountAmount,
    taxAmount,
    totalAmount,
    currency,
    createdAt,
    paidAt,
    expiresAt,
    purchasedByParent,
    purchaserId,
  ];
}

/// Một trang đơn (envelope phân trang của backend).
class ParentOrderPage extends Equatable {
  const ParentOrderPage({
    required this.orders,
    this.totalCount = 0,
    this.page = 1,
    this.totalPages = 1,
  });

  final List<ParentChildOrder> orders;
  final int totalCount;
  final int page;
  final int totalPages;

  bool get hasMore => page < totalPages;

  @override
  List<Object?> get props => [orders, totalCount, page, totalPages];
}

/// Kết quả `GET …/payment-status` (chỉ đọc, không tạo attempt).
class ParentOrderPaymentStatus extends Equatable {
  const ParentOrderPaymentStatus({
    required this.status,
    required this.paymentState,
    this.paidAt,
    this.amount = 0,
    this.reconciling = false,
    this.latePaymentReceived = false,
    this.bankUnavailable = false,
  });

  static ParentOrderPaymentStatus? tryParse(Object? raw) {
    if (raw is! Map<String, dynamic>) return null;
    // Thiếu status/payment_state → không dùng để ghi đè đơn
    if (raw['status'] is! String || raw['payment_state'] is! String) {
      return null;
    }
    return ParentOrderPaymentStatus(
      status: ParentOrderStatus.parse(raw['status']),
      paymentState: ParentPaymentState.parse(raw['payment_state']),
      paidAt: _date(raw['paid_at']),
      amount: _money(raw['amount']),
      reconciling: raw['reconciling'] == true,
      latePaymentReceived: raw['late_payment_received'] == true,
      bankUnavailable: raw['bank_unavailable'] == true,
    );
  }

  final ParentOrderStatus status;
  final ParentPaymentState paymentState;
  final DateTime? paidAt;
  final double amount;
  final bool reconciling;
  final bool latePaymentReceived;
  final bool bankUnavailable;

  @override
  List<Object?> get props => [
    status,
    paymentState,
    paidAt,
    amount,
    reconciling,
    latePaymentReceived,
    bankUnavailable,
  ];
}

/// Tổng quan học phí tính từ đơn thật.
class ParentTuitionSummary extends Equatable {
  const ParentTuitionSummary({
    this.paidAmount = 0,
    this.paidCount = 0,
    this.pendingAmount = 0,
    this.pendingCount = 0,
    this.overdueAmount = 0,
    this.overdueCount = 0,
    this.reconcilingCount = 0,
  });

  factory ParentTuitionSummary.fromOrders(
    Iterable<ParentChildOrder> orders,
    DateTime now,
  ) {
    var paidAmount = 0.0, pendingAmount = 0.0, overdueAmount = 0.0;
    var paidCount = 0, pendingCount = 0, overdueCount = 0;
    var reconcilingCount = 0;
    for (final o in orders) {
      if (o.isPaid) {
        // Đơn đã hoàn tiền không tính vào "đã thanh toán"
        if (o.status == ParentOrderStatus.refunded) continue;
        paidAmount += o.totalAmount;
        paidCount++;
      } else if (o.isOverdue(now)) {
        overdueAmount += o.totalAmount;
        overdueCount++;
      } else if (o.isPayable(now) || o.isReconciling) {
        pendingAmount += o.totalAmount;
        pendingCount++;
        if (o.isReconciling) reconcilingCount++;
      }
    }
    return ParentTuitionSummary(
      paidAmount: paidAmount,
      paidCount: paidCount,
      pendingAmount: pendingAmount,
      pendingCount: pendingCount,
      overdueAmount: overdueAmount,
      overdueCount: overdueCount,
      reconcilingCount: reconcilingCount,
    );
  }

  final double paidAmount;
  final int paidCount;
  final double pendingAmount;
  final int pendingCount;
  final double overdueAmount;
  final int overdueCount;

  /// Số đơn chờ đang đối soát (nằm trong pendingCount)
  final int reconcilingCount;

  bool get isEmpty => paidCount == 0 && pendingCount == 0 && overdueCount == 0;

  @override
  List<Object?> get props => [
    paidAmount,
    paidCount,
    pendingAmount,
    pendingCount,
    overdueAmount,
    overdueCount,
    reconcilingCount,
  ];
}

/// Kết quả `POST …/payment-intent` (payment_method = bank_transfer).
class ParentPaymentIntent extends Equatable {
  const ParentPaymentIntent({
    required this.orderId,
    required this.paymentCode,
    required this.amount,
    required this.expiresAt,
    this.currency = 'VND',
    this.bankName,
    this.accountNumber,
    this.accountName,
    this.transferContent,
  });

  /// null khi thiếu mã thanh toán / hạn mã — không dựng được QR an toàn
  static ParentPaymentIntent? tryParse(Object? raw) {
    if (raw is! Map<String, dynamic>) return null;
    final code = _text(raw['payment_code']);
    final expiresAt = _date(raw['expired_at']);
    if (code == null || expiresAt == null) return null;
    final bank = raw['bank_transfer_info'];
    final info = bank is Map<String, dynamic>
        ? bank
        : const <String, dynamic>{};
    return ParentPaymentIntent(
      orderId: _text(raw['order_id']) ?? '',
      paymentCode: code,
      amount: _money(raw['amount']),
      currency: _text(raw['currency']) ?? 'VND',
      expiresAt: expiresAt,
      bankName: _text(info['bank_name']),
      accountNumber: _text(info['account_number']),
      accountName: _text(info['account_name']),
      transferContent: _text(info['content']),
    );
  }

  final String orderId;
  final String paymentCode;
  final double amount;
  final String currency;
  final DateTime expiresAt;
  final String? bankName;
  final String? accountNumber;
  final String? accountName;

  /// Nội dung chuyển khoản đầy đủ ("40STUDY PAY…")
  final String? transferContent;

  /// Nội dung để sao chép: fallback về mã thanh toán
  String get content => transferContent ?? paymentCode;

  @override
  List<Object?> get props => [
    orderId,
    paymentCode,
    amount,
    currency,
    expiresAt,
    bankName,
    accountNumber,
    accountName,
    transferContent,
  ];
}
