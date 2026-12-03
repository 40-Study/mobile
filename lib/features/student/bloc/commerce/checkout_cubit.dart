import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:freezed_annotation/freezed_annotation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/commerce/commerce_models.dart';
import 'package:study/features/student/data/commerce/commerce_repository.dart';
import 'package:uuid/uuid.dart';

/// Một khoá trong đơn sắp tạo.
@immutable
class CheckoutLine extends Equatable {
  const CheckoutLine({
    required this.courseId,
    required this.title,
    required this.price,
    this.thumbnailUrl,
    this.classId,
    this.className,
    this.oldPrice,
  });

  factory CheckoutLine.fromCart(CartItem item) => CheckoutLine(
    courseId: item.courseId,
    title: item.course.title,
    price: item.course.effectivePrice,
    oldPrice: item.course.effectivePrice < item.course.price
        ? item.course.price
        : null,
    thumbnailUrl: item.course.thumbnailUrl,
    classId: item.classId,
    className: item.className,
  );

  final String courseId;
  final String title;

  /// Giá hiệu lực
  final num price;
  final num? oldPrice;
  final String? thumbnailUrl;
  final String? classId;
  final String? className;

  @override
  List<Object?> get props => [
    courseId,
    title,
    price,
    oldPrice,
    thumbnailUrl,
    classId,
    className,
  ];
}

enum CheckoutPayMethod { qr, bank }

enum VoucherCheck { idle, checking, applied, invalid }

@immutable
class CheckoutState extends Equatable {
  CheckoutState({
    required List<CheckoutLine> lines,
    this.method = CheckoutPayMethod.qr,
    this.voucherCheck = VoucherCheck.idle,
    this.voucher,
    this.voucherBlock,
    this.voucherFailure,
    this.submitting = false,
    this.submitFailure,
    this.order,
    this.revision = 0,
  }) : lines = List.unmodifiable(lines);

  final List<CheckoutLine> lines;
  final CheckoutPayMethod method;
  final VoucherCheck voucherCheck;

  /// Voucher vừa tra; chỉ tính giảm khi [voucherCheck] == applied
  final Voucher? voucher;

  /// Lý do mã không dùng được (kiểm phía client)
  final VoucherBlock? voucherBlock;

  /// Lỗi server khi tra mã (404, first order...)
  final Failure? voucherFailure;
  final bool submitting;

  /// One-shot theo [revision]
  final Failure? submitFailure;
  final CreatedOrder? order;
  final int revision;

  num get subtotal => lines.fold<num>(0, (s, l) => s + l.price);
  int get discount => voucherCheck == VoucherCheck.applied
      ? voucher?.discountFor(subtotal) ?? 0
      : 0;
  num get total => subtotal - discount;

  CheckoutState copyWith({
    CheckoutPayMethod? method,
    VoucherCheck? voucherCheck,
    Voucher? voucher,
    VoucherBlock? voucherBlock,
    Failure? voucherFailure,
    bool clearVoucher = false,
    bool? submitting,
    Failure? submitFailure,
    CreatedOrder? order,
    int? revision,
  }) => CheckoutState(
    lines: lines,
    method: method ?? this.method,
    voucherCheck: voucherCheck ?? this.voucherCheck,
    voucher: clearVoucher ? null : voucher ?? this.voucher,
    voucherBlock: clearVoucher ? null : voucherBlock ?? this.voucherBlock,
    voucherFailure: clearVoucher ? null : voucherFailure ?? this.voucherFailure,
    submitting: submitting ?? this.submitting,
    submitFailure: submitFailure,
    order: order,
    revision: revision ?? this.revision,
  );

  @override
  List<Object?> get props => [
    lines,
    method,
    voucherCheck,
    voucher,
    voucherBlock,
    voucherFailure,
    submitting,
    submitFailure,
    order,
    revision,
  ];
}

class CheckoutCubit extends Cubit<CheckoutState> {
  CheckoutCubit(
    this._repository, {
    required List<CheckoutLine> lines,
    required this.source,
    String Function()? newKey,
    DateTime Function()? now,
  }) : _newKey = newKey ?? (() => const Uuid().v4()),
       _now = now ?? DateTime.now,
       super(CheckoutState(lines: lines));

  final CommerceRepository _repository;
  final OrderSource source;
  final String Function() _newKey;
  final DateTime Function() _now;
  int _voucherRequest = 0;

  // Cùng payload → cùng key để server trả lại đúng đơn đã tạo
  String? _key;
  String? _keyPayload;

  void selectMethod(CheckoutPayMethod method) {
    if (state.submitting) return;
    emit(state.copyWith(method: method));
  }

  Future<void> applyVoucher(String raw) async {
    final code = raw.trim();
    if (code.isEmpty || state.submitting) return;
    final request = ++_voucherRequest;
    emit(
      state.copyWith(clearVoucher: true, voucherCheck: VoucherCheck.checking),
    );
    final result = await _repository.voucherByCode(code);
    if (isClosed || request != _voucherRequest) return;
    result.when(
      success: (voucher) {
        final block = voucher.blockAt(_now(), subtotal: state.subtotal);
        emit(
          block == null
              ? state.copyWith(
                  voucherCheck: VoucherCheck.applied,
                  voucher: voucher,
                )
              : state.copyWith(
                  voucherCheck: VoucherCheck.invalid,
                  voucher: voucher,
                  voucherBlock: block,
                ),
        );
      },
      failure: (f) => emit(
        state.copyWith(voucherCheck: VoucherCheck.invalid, voucherFailure: f),
      ),
    );
  }

  void removeVoucher() {
    if (state.submitting) return;
    _voucherRequest++;
    emit(state.copyWith(clearVoucher: true, voucherCheck: VoucherCheck.idle));
  }

  Future<void> submit({String? note}) async {
    if (state.submitting || state.lines.isEmpty) return;
    if (state.voucherCheck == VoucherCheck.checking) return;
    final coupon = state.voucherCheck == VoucherCheck.applied
        ? state.voucher?.code
        : null;
    final selections = [
      for (final l in state.lines)
        if (l.classId case final classId?)
          (courseId: l.courseId, classId: classId),
    ];
    // Cùng field backend hash (createOrderRequestHash): không có note
    final payload = [
      source.apiValue,
      for (final l in state.lines) '${l.courseId}:${l.classId}',
      coupon,
    ].join('|');
    if (payload != _keyPayload) {
      _keyPayload = payload;
      _key = _newKey();
    }
    emit(state.copyWith(submitting: true));
    final result = await _repository.createOrder(
      source: source,
      courseIds: [for (final l in state.lines) l.courseId],
      classSelections: selections,
      idempotencyKey: _key!,
      couponCode: coupon,
      note: note,
    );
    if (isClosed) return;
    result.when(
      success: (order) => emit(
        state.copyWith(
          submitting: false,
          order: order,
          revision: state.revision + 1,
        ),
      ),
      failure: (f) => emit(
        state.copyWith(
          submitting: false,
          submitFailure: f,
          revision: state.revision + 1,
        ),
      ),
    );
  }
}
