import 'package:equatable/equatable.dart';

Map<String, dynamic> walletMap(Object? value) =>
    value is Map<String, dynamic> ? value : throw const FormatException();
int walletInt(Object? value) =>
    value is int ? value : throw const FormatException();
String walletString(Object? value) =>
    value is String && value.isNotEmpty ? value : throw const FormatException();

class WalletPage<T> extends Equatable {
  WalletPage(List<T> items, this.total, this.size)
    : items = List.unmodifiable(items);
  final List<T> items;
  final int total;
  final int size;
  @override
  List<Object?> get props => [items, total, size];
}

class CoinTransaction extends Equatable {
  const CoinTransaction(this.id, this.amount, this.date, this.description);
  final String id;
  final int amount;
  final DateTime date;
  final String? description;
  static CoinTransaction? tryParse(Object? value) {
    try {
      final j = walletMap(value);
      return CoinTransaction(
        walletString(j['id']),
        walletInt(j['amount']),
        DateTime.parse(walletString(j['created_at'])),
        j['description'] as String?,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  List<Object?> get props => [id, amount, date, description];
}

class CoinReward extends Equatable {
  const CoinReward(this.id, this.title, this.cost, this.stock);
  final String id;
  final String title;
  final int cost;
  final int? stock;
  static CoinReward? tryParse(Object? value) {
    try {
      final j = walletMap(value);
      final cost = walletInt(j['coin_cost']);
      final stock = j['stock'] == null ? null : walletInt(j['stock']);
      if (cost <= 0 || (stock != null && stock < 0)) return null;
      return CoinReward(
        walletString(j['id']),
        walletString(j['title']),
        cost,
        stock,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  List<Object?> get props => [id, title, cost, stock];
}

enum MyVoucherStatus { active, inactive, expired, unavailable }

class MyVoucher extends Equatable {
  const MyVoucher(
    this.id,
    this.code,
    this.discount,
    this.percent,
    this.points,
    this.end,
    this.start,
    this.active,
    this.eligible, [
    this.ineligibleReason,
  ]);
  final String id;
  final String code;
  final num? discount;
  final bool percent;
  final bool points;
  final DateTime? end;
  final DateTime? start;
  final bool active;
  final bool? eligible;

  /// Lý do server trả khi chưa dùng được (vd mã đã bị xoá)
  final String? ineligibleReason;
  MyVoucherStatus statusAt(DateTime now) {
    if (end != null && end!.isBefore(now)) return MyVoucherStatus.expired;
    if (!active) return MyVoucherStatus.inactive;
    if (eligible == false || (start != null && start!.isAfter(now))) {
      return MyVoucherStatus.unavailable;
    }
    return eligible == true
        ? MyVoucherStatus.active
        : MyVoucherStatus.unavailable;
  }

  static MyVoucher? tryParse(Object? value) {
    try {
      final row = walletMap(value);
      final reason = row['ineligible_reason'] is String
          ? (row['ineligible_reason'] as String).trim()
          : '';
      // Voucher gốc đã bị xoá: server vẫn trả dòng → giữ lại, không ẩn im lặng
      if (row['voucher'] == null) {
        return MyVoucher(
          walletString(row['id']),
          '',
          null,
          false,
          false,
          null,
          null,
          true,
          false,
          reason.isEmpty ? null : reason,
        );
      }
      final j = walletMap(row['voucher']);
      final percent = j['discount_method'] == 'PERCENT';
      final points = j['discount_unit'] == 'POINT';
      final raw =
          j[percent
              ? 'discount_percent'
              : points
              ? 'discount_amount_points'
              : 'discount_amount_money'];
      final discount = raw is num ? raw : num.tryParse('$raw');
      return MyVoucher(
        walletString(row['id']),
        walletString(j['code']),
        discount != null && discount.isFinite && discount >= 0
            ? discount
            : null,
        percent,
        points,
        j['end_date'] == null ? null : DateTime.parse(j['end_date'] as String),
        j['start_date'] == null
            ? null
            : DateTime.parse(j['start_date'] as String),
        j['is_active'] as bool,
        row['eligible'] as bool?,
        reason.isEmpty ? null : reason,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  List<Object?> get props => [
    id,
    code,
    discount,
    percent,
    points,
    end,
    start,
    active,
    eligible,
    ineligibleReason,
  ];
}
