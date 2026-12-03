import 'package:equatable/equatable.dart';

// Parse chặt: sai shape thì ném FormatException để repository trả failure
Map<String, dynamic> commerceMap(Object? value) =>
    value is Map<String, dynamic> ? value : throw const FormatException();

String commerceId(Object? value) =>
    value is String && value.isNotEmpty ? value : throw const FormatException();

String? _str(Object? value) =>
    value is String && value.trim().isNotEmpty ? value : null;

// decimal backend ra số (MarshalJSONWithoutQuotes), vẫn nhận chuỗi số cho chắc
num? commerceNum(Object? value) {
  final n = value is num
      ? value
      : (value is String ? num.tryParse(value) : null);
  return n != null && n.isFinite ? n : null;
}

int? _int(Object? value) => value is int ? value : null;

DateTime? _date(Object? value) =>
    value is String ? DateTime.tryParse(value) : null;

/// Tóm tắt khoá trong giỏ (`CartCourseInfoDTO`).
class CartCourse extends Equatable {
  const CartCourse({
    required this.id,
    required this.title,
    required this.price,
    this.discountPrice,
    this.thumbnailUrl,
    this.deliveryMode,
    this.instructorName,
  });

  final String id;
  final String title;
  final num price;
  final num? discountPrice;
  final String? thumbnailUrl;
  final String? deliveryMode;
  final String? instructorName;

  bool get isCohort => deliveryMode == 'cohort';

  /// Cùng luật `Course.EffectivePrice` của backend
  num get effectivePrice => effectiveCoursePrice(price, discountPrice);

  static CartCourse parse(Object? value) {
    final j = commerceMap(value);
    final price = commerceNum(j['price']);
    if (price == null || price < 0) throw const FormatException();
    return CartCourse(
      id: commerceId(j['id']),
      title: commerceId(j['title']),
      price: price,
      discountPrice: commerceNum(j['discount_price']),
      thumbnailUrl: _str(j['thumbnail_url']),
      deliveryMode: _str(j['delivery_mode']),
      instructorName: _str(j['instructor_name']),
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    price,
    discountPrice,
    thumbnailUrl,
    deliveryMode,
    instructorName,
  ];
}

/// Giá hiệu lực: discount chỉ tính khi > 0 và nhỏ hơn giá gốc.
num effectiveCoursePrice(num price, num? discount) =>
    discount != null && discount > 0 && discount < price ? discount : price;

class CartItem extends Equatable {
  const CartItem({
    required this.courseId,
    required this.course,
    this.classId,
    this.className,
  });

  final String courseId;
  final CartCourse course;
  final String? classId;
  final String? className;

  /// Khoá theo lớp mà chưa chọn lớp → chặn thanh toán
  bool get needsClass => course.isCohort && classId == null;

  CartItem withClass(String? id, String? name) => CartItem(
    courseId: courseId,
    course: course,
    classId: id,
    className: id == null ? null : name,
  );

  static CartItem? tryParse(Object? value) {
    try {
      final j = commerceMap(value);
      return CartItem(
        courseId: commerceId(j['course_id']),
        course: CartCourse.parse(j['course']),
        classId: _str(j['class_id']),
        className: _str(j['class_name']),
      );
    } catch (_) {
      return null;
    }
  }

  @override
  List<Object?> get props => [courseId, course, classId, className];
}

class Cart extends Equatable {
  Cart(List<CartItem> items, this.total) : items = List.unmodifiable(items);

  final List<CartItem> items;

  /// Tổng server tính theo giá hiệu lực (VND)
  final num total;

  int get count => items.length;

  /// `{items, total, total_item}`; items null khi giỏ trống (Go nil slice)
  static Cart parse(Object? value) {
    final j = commerceMap(value);
    final raw = j['items'];
    if (raw != null && raw is! List) throw const FormatException();
    final total = commerceNum(j['total']);
    if (total == null || total < 0) throw const FormatException();
    final items = (raw as List? ?? const [])
        .map(CartItem.tryParse)
        .whereType<CartItem>()
        .toList();
    return Cart(items, total);
  }

  @override
  List<Object?> get props => [items, total];
}

class OpenClassSchedule extends Equatable {
  const OpenClassSchedule(this.dayOfWeek, this.startTime, this.endTime);

  /// 0 = Chủ nhật … 6 = Thứ bảy
  final int dayOfWeek;
  final String startTime;
  final String endTime;

  @override
  List<Object?> get props => [dayOfWeek, startTime, endTime];
}

/// Lớp đang mở của khoá (`OpenClassDTO`).
class OpenClass extends Equatable {
  OpenClass({
    required this.id,
    required this.name,
    this.startDate,
    this.seatsLeft,
    this.isFull = false,
    this.isMember = false,
    List<String> teachers = const [],
    List<OpenClassSchedule> schedules = const [],
  }) : teachers = List.unmodifiable(teachers),
       schedules = List.unmodifiable(schedules);

  final String id;
  final String name;
  final DateTime? startDate;

  /// null = không giới hạn chỗ
  final int? seatsLeft;
  final bool isFull;
  final bool isMember;
  final List<String> teachers;
  final List<OpenClassSchedule> schedules;

  bool get selectable => !isFull && !isMember;

  static OpenClass? tryParse(Object? value) {
    try {
      final j = commerceMap(value);
      final teachers = <String>[
        for (final t in j['teachers'] as List? ?? const [])
          if (t is Map && _str(t['full_name']) != null)
            t['full_name'] as String,
      ];
      final schedules = <OpenClassSchedule>[
        for (final s in j['schedules'] as List? ?? const [])
          if (s is Map &&
              s['day_of_week'] is int &&
              _str(s['start_time']) != null &&
              _str(s['end_time']) != null)
            OpenClassSchedule(
              s['day_of_week'] as int,
              s['start_time'] as String,
              s['end_time'] as String,
            ),
      ];
      return OpenClass(
        id: commerceId(j['id']),
        name: commerceId(j['name']),
        startDate: _date(j['start_date']),
        seatsLeft: _int(j['seats_left']),
        isFull: j['is_full'] == true,
        isMember: j['is_member'] == true,
        teachers: teachers,
        schedules: schedules,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  List<Object?> get props => [
    id,
    name,
    startDate,
    seatsLeft,
    isFull,
    isMember,
    teachers,
    schedules,
  ];
}

/// Lý do chưa áp được mã, khớp thứ tự `voucherBlockingError` của backend.
enum VoucherBlock {
  inactive,
  notStarted,
  expired,
  pointUnit,
  minPurchase,
  usedUp,
}

/// Voucher (`model.Voucher`).
class Voucher extends Equatable {
  const Voucher({
    required this.id,
    required this.code,
    this.name = '',
    this.isPercent = false,
    this.isMoney = true,
    this.percent,
    this.amountMoney,
    this.amountPoints = 0,
    this.maxDiscountMoney,
    this.minPurchaseMoney,
    this.startDate,
    this.endDate,
    this.isActive = true,
    this.usageLimit = 0,
    this.usedCount = 0,
    this.firstOrderOnly = false,
  });

  final String id;
  final String code;
  final String name;
  final bool isPercent;

  /// `discount_unit == MONEY`; POINT không dùng được khi mua khoá
  final bool isMoney;
  final num? percent;
  final num? amountMoney;
  final int amountPoints;
  final num? maxDiscountMoney;
  final num? minPurchaseMoney;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool isActive;

  /// 0 = không giới hạn
  final int usageLimit;
  final int usedCount;
  final bool firstOrderOnly;

  int? get remaining => usageLimit > 0 ? usageLimit - usedCount : null;

  /// [subtotal] null = chưa có giỏ, bỏ qua luật mức tối thiểu
  VoucherBlock? blockAt(DateTime now, {num? subtotal}) {
    if (!isActive) return VoucherBlock.inactive;
    if (startDate != null && now.isBefore(startDate!)) {
      return VoucherBlock.notStarted;
    }
    if (endDate != null && now.isAfter(endDate!)) return VoucherBlock.expired;
    if (!isMoney) return VoucherBlock.pointUnit;
    final min = minPurchaseMoney;
    if (subtotal != null && min != null && subtotal < min) {
      return VoucherBlock.minPurchase;
    }
    if (usageLimit > 0 && usedCount >= usageLimit) return VoucherBlock.usedUp;
    return null;
  }

  /// Ước tính như `calculateVoucherDiscountDecimal`; server chốt khi tạo đơn
  int discountFor(num subtotal) {
    if (!isMoney || subtotal <= 0) return 0;
    num discount = 0;
    if (isPercent) {
      discount = subtotal * (percent ?? 0) / 100;
      final cap = maxDiscountMoney;
      if (cap != null && cap > 0 && discount > cap) discount = cap;
    } else {
      discount = amountMoney ?? 0;
    }
    final floored = discount.floor();
    if (floored > subtotal) return subtotal.floor();
    return floored < 0 ? 0 : floored;
  }

  static Voucher parse(Object? value) {
    final j = commerceMap(value);
    return Voucher(
      id: commerceId(j['id']),
      code: commerceId(j['code']),
      name: _str(j['name']) ?? '',
      isPercent: j['discount_method'] == 'PERCENT',
      isMoney: j['discount_unit'] != 'POINT',
      percent: commerceNum(j['discount_percent']),
      amountMoney: commerceNum(j['discount_amount_money']),
      amountPoints: _int(j['discount_amount_points']) ?? 0,
      maxDiscountMoney: commerceNum(j['max_discount_money']),
      minPurchaseMoney: commerceNum(j['min_purchase_money']),
      startDate: _date(j['start_date']),
      endDate: _date(j['end_date']),
      isActive: j['is_active'] != false,
      usageLimit: _int(j['usage_limit']) ?? 0,
      usedCount: _int(j['used_count']) ?? 0,
      firstOrderOnly: j['first_order_only'] == true,
    );
  }

  static Voucher? tryParse(Object? value) {
    try {
      return parse(value);
    } catch (_) {
      return null;
    }
  }

  @override
  List<Object?> get props => [
    id,
    code,
    name,
    isPercent,
    isMoney,
    percent,
    amountMoney,
    amountPoints,
    maxDiscountMoney,
    minPurchaseMoney,
    startDate,
    endDate,
    isActive,
    usageLimit,
    usedCount,
    firstOrderOnly,
  ];
}

/// Một dòng ví voucher (`UserVoucherView`).
class SavedVoucher extends Equatable {
  const SavedVoucher({
    required this.id,
    required this.voucherId,
    this.voucher,
    this.eligible = false,
    this.ineligibleReason,
  });

  final String id;
  final String voucherId;

  /// null khi voucher gốc đã bị xoá
  final Voucher? voucher;
  final bool eligible;

  /// Câu tiếng Việt của server khi chưa dùng được
  final String? ineligibleReason;

  static SavedVoucher? tryParse(Object? value) {
    try {
      final j = commerceMap(value);
      return SavedVoucher(
        id: commerceId(j['id']),
        voucherId: commerceId(j['voucher_id']),
        voucher: j['voucher'] == null ? null : Voucher.tryParse(j['voucher']),
        eligible: j['eligible'] == true,
        ineligibleReason: _str(j['ineligible_reason'])?.trim(),
      );
    } catch (_) {
      return null;
    }
  }

  @override
  List<Object?> get props => [
    id,
    voucherId,
    voucher,
    eligible,
    ineligibleReason,
  ];
}

class VoucherPage<T> extends Equatable {
  VoucherPage(List<T> items, this.total) : items = List.unmodifiable(items);

  final List<T> items;
  final int total;

  @override
  List<Object?> get props => [items, total];
}

/// Nguồn tạo đơn (`CreateOrderRequest.source`).
enum OrderSource {
  cart('cart'),
  buyNow('buy_now');

  const OrderSource(this.apiValue);
  final String apiValue;
}

/// Đơn vừa tạo, chỉ giữ phần cần để mở màn thanh toán.
class CreatedOrder extends Equatable {
  const CreatedOrder(this.id, this.orderNumber, this.totalAmount);

  final String id;
  final String orderNumber;
  final num totalAmount;

  static CreatedOrder parse(Object? value) {
    final j = commerceMap(value);
    final total = commerceNum(j['total_amount']);
    if (total == null || total < 0) throw const FormatException();
    return CreatedOrder(
      commerceId(j['id']),
      _str(j['order_number']) ?? '',
      total,
    );
  }

  @override
  List<Object?> get props => [id, orderNumber, totalAmount];
}
