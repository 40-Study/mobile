import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:freezed_annotation/freezed_annotation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/commerce/commerce_models.dart';
import 'package:study/features/student/data/commerce/commerce_repository.dart';

enum CartStatus { initial, loading, success, failure }

/// Kết quả thao tác một lần để UI hiện snackbar.
enum CartNotice { removed, cleared, classChanged }

@immutable
class CartState extends Equatable {
  CartState({
    this.status = CartStatus.initial,
    List<CartItem> items = const [],
    this.total = 0,
    this.failure,
    Set<String> busy = const {},
    this.clearing = false,
    this.actionFailure,
    this.notice,
    this.revision = 0,
  }) : items = List.unmodifiable(items),
       busy = Set.unmodifiable(busy);

  final CartStatus status;
  final List<CartItem> items;
  final num total;
  final Failure? failure;

  /// courseId đang xoá / đổi lớp, chặn bấm lặp
  final Set<String> busy;
  final bool clearing;

  /// One-shot, đổi [revision] mỗi lần phát
  final Failure? actionFailure;
  final CartNotice? notice;
  final int revision;

  int get missingClass => items.where((i) => i.needsClass).length;
  bool get canCheckout =>
      items.isNotEmpty && missingClass == 0 && busy.isEmpty && !clearing;

  CartState copyWith({
    CartStatus? status,
    List<CartItem>? items,
    num? total,
    Failure? failure,
    Set<String>? busy,
    bool? clearing,
    Failure? actionFailure,
    CartNotice? notice,
    int? revision,
  }) => CartState(
    status: status ?? this.status,
    items: items ?? this.items,
    total: total ?? this.total,
    failure: failure,
    busy: busy ?? this.busy,
    clearing: clearing ?? this.clearing,
    actionFailure: actionFailure,
    notice: notice,
    revision: revision ?? this.revision,
  );

  @override
  List<Object?> get props => [
    status,
    items,
    total,
    failure,
    busy,
    clearing,
    actionFailure,
    notice,
    revision,
  ];
}

class CartCubit extends Cubit<CartState> {
  CartCubit(this._repository) : super(CartState());

  final CommerceRepository _repository;
  int _request = 0;

  Future<void> load() async {
    final request = ++_request;
    emit(state.copyWith(status: CartStatus.loading));
    final result = await _repository.getCart();
    // Bỏ response cũ khi đã có lần tải mới hơn
    if (isClosed || request != _request) return;
    result.when(
      success: (cart) => emit(
        state.copyWith(
          status: CartStatus.success,
          items: cart.items,
          total: cart.total,
        ),
      ),
      failure: (f) =>
          emit(state.copyWith(status: CartStatus.failure, failure: f)),
    );
  }

  Future<void> remove(String courseId) async {
    if (state.busy.contains(courseId) || state.clearing) return;
    emit(state.copyWith(busy: {...state.busy, courseId}));
    final result = await _repository.removeFromCart(courseId);
    if (isClosed) return;
    final busy = {...state.busy}..remove(courseId);
    result.when(
      success: (_) {
        final items = state.items.where((i) => i.courseId != courseId);
        emit(
          state.copyWith(
            items: items.toList(),
            total: items.fold<num>(0, (s, i) => s + i.course.effectivePrice),
            busy: busy,
            notice: CartNotice.removed,
            revision: state.revision + 1,
          ),
        );
      },
      failure: (f) => emit(
        state.copyWith(
          busy: busy,
          actionFailure: f,
          revision: state.revision + 1,
        ),
      ),
    );
  }

  Future<void> clear() async {
    if (state.clearing || state.busy.isNotEmpty) return;
    emit(state.copyWith(clearing: true));
    final result = await _repository.clearCart();
    if (isClosed) return;
    result.when(
      success: (_) => emit(
        state.copyWith(
          items: const [],
          total: 0,
          clearing: false,
          notice: CartNotice.cleared,
          revision: state.revision + 1,
        ),
      ),
      failure: (f) => emit(
        state.copyWith(
          clearing: false,
          actionFailure: f,
          revision: state.revision + 1,
        ),
      ),
    );
  }

  /// [classId] null = bỏ chọn
  Future<void> setClass(String courseId, String? classId) async {
    if (state.busy.contains(courseId) || state.clearing) return;
    emit(state.copyWith(busy: {...state.busy, courseId}));
    final result = await _repository.setCartClass(courseId, classId);
    if (isClosed) return;
    final busy = {...state.busy}..remove(courseId);
    result.when(
      success: (name) => emit(
        state.copyWith(
          items: [
            for (final i in state.items)
              i.courseId == courseId
                  ? i.withClass(name == null ? null : classId, name)
                  : i,
          ],
          busy: busy,
          notice: CartNotice.classChanged,
          revision: state.revision + 1,
        ),
      ),
      failure: (f) => emit(
        state.copyWith(
          busy: busy,
          actionFailure: f,
          revision: state.revision + 1,
        ),
      ),
    );
  }
}
