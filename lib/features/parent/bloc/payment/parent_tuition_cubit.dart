import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';

import 'parent_tuition_state.dart';

/// Tab Học phí: danh sách đơn thật của con + tổng quan (chỉ xem).
class ParentTuitionCubit extends Cubit<ParentTuitionState> {
  ParentTuitionCubit(this._repository, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(const ParentTuitionState());

  final ParentPaymentRepository _repository;
  final DateTime Function() _clock;

  // Token chống response cũ khi đổi con / refresh liên tục
  int _requestId = 0;

  Future<void> started() => _load(reloadChildren: true);

  Future<void> refreshed() => _load(reloadChildren: true);

  Future<void> childSelected(String? childId) async {
    if (childId == state.selectedChildId) return;
    emit(state.copyWith(selectedChildId: () => childId));
    await _load(reloadChildren: false);
  }

  Future<void> _load({required bool reloadChildren}) async {
    final requestId = ++_requestId;
    emit(
      state.copyWith(status: ParentTuitionStatus.loading, failure: () => null),
    );

    var children = state.children;
    if (reloadChildren || children.isEmpty) {
      final result = await _repository.getChildren();
      if (isClosed || requestId != _requestId) return;
      final failure = result.errorOrNull;
      if (failure != null) {
        emit(
          state.copyWith(
            status: ParentTuitionStatus.failure,
            failure: () => failure,
          ),
        );
        return;
      }
      children = result.valueOrNull ?? const [];
    }

    // Con đang chọn đã bị gỡ → về "tất cả"
    var selected = state.selectedChildId;
    if (selected != null && !children.any((c) => c.id == selected)) {
      selected = null;
    }
    // Một con thì chọn luôn con đó (selector không có chip "Tất cả")
    if (children.length == 1) selected = children.first.id;

    if (children.isEmpty) {
      emit(
        state.copyWith(
          status: ParentTuitionStatus.success,
          children: children,
          selectedChildId: () => null,
          orders: const [],
          summary: const ParentTuitionSummary(),
          deniedChildIds: const [],
          hasMore: false,
          isDemo: _repository.isDemoMode,
        ),
      );
      return;
    }

    final scope = selected == null
        ? children
        : children.where((c) => c.id == selected).toList();
    final results = await Future.wait(
      scope.map(
        (FamilyScopeChild c) =>
            _repository.getChildOrders(c.id, childName: c.name),
      ),
    );
    if (isClosed || requestId != _requestId) return;

    final orders = <ParentChildOrder>[];
    final denied = <String>[];
    var hasMore = false;
    Failure? failure;
    for (var i = 0; i < scope.length; i++) {
      results[i].when(
        success: (page) {
          orders.addAll(page.orders);
          hasMore = hasMore || page.hasMore;
        },
        failure: (f) {
          if (_isPermissionDenied(f)) {
            denied.add(scope[i].id);
          } else {
            failure ??= f;
          }
        },
      );
    }

    // Lỗi khác 403 → không hiện số liệu thiếu như thể đầy đủ
    if (failure != null) {
      emit(
        state.copyWith(
          status: ParentTuitionStatus.failure,
          children: children,
          selectedChildId: () => selected,
          failure: () => failure,
          isDemo: _repository.isDemoMode,
        ),
      );
      return;
    }

    orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    emit(
      state.copyWith(
        status: ParentTuitionStatus.success,
        children: children,
        selectedChildId: () => selected,
        orders: orders,
        summary: ParentTuitionSummary.fromOrders(orders, _clock()),
        deniedChildIds: denied,
        hasMore: hasMore,
        isDemo: _repository.isDemoMode,
      ),
    );
  }

  static bool _isPermissionDenied(Failure f) =>
      f is ServerFailure &&
      f.statusCode == 403 &&
      f.code == kChildPaymentPermissionDeniedCode;
}
