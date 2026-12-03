import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:freezed_annotation/freezed_annotation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/commerce/commerce_repository.dart';

@immutable
class CartBadgeState extends Equatable {
  const CartBadgeState({
    this.count,
    this.adding = false,
    this.added = false,
    this.failure,
    this.revision = 0,
  });

  /// null khi chưa biết (chưa tải / lỗi)
  final int? count;
  final bool adding;

  /// One-shot theo [revision]: thêm vào giỏ xong / lỗi
  final bool added;
  final Failure? failure;
  final int revision;

  CartBadgeState copyWith({
    int? count,
    bool? adding,
    bool added = false,
    Failure? failure,
    int? revision,
  }) => CartBadgeState(
    count: count ?? this.count,
    adding: adding ?? this.adding,
    added: added,
    failure: failure,
    revision: revision ?? this.revision,
  );

  @override
  List<Object?> get props => [count, adding, added, failure, revision];
}

/// Số khoá trong giỏ (badge) + thêm khoá vào giỏ từ chi tiết khoá.
class CartBadgeCubit extends Cubit<CartBadgeState> {
  CartBadgeCubit(this._repository)
    : super(CartBadgeState(count: _repository.lastCartCount)) {
    _sub = _repository.cartCountChanges.listen((count) {
      if (!isClosed) emit(state.copyWith(count: count));
    });
  }

  final CommerceRepository _repository;
  late final StreamSubscription<int> _sub;

  // Repository tự đẩy số mới qua stream, lỗi thì giữ badge cũ
  Future<void> refresh() => _repository.getCart();

  Future<void> add(String courseId, {String? classId}) async {
    if (state.adding) return;
    emit(state.copyWith(adding: true));
    final result = await _repository.addToCart(courseId, classId: classId);
    if (isClosed) return;
    emit(
      state.copyWith(
        adding: false,
        added: result.isSuccess,
        failure: result.errorOrNull,
        revision: state.revision + 1,
      ),
    );
  }

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
