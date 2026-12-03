import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/payments/student_payment_models.dart';
import 'package:study/features/student/data/payments/student_payment_repository.dart';

enum StudentOrderDetailStatus { loading, success, failure }

@immutable
class StudentOrderDetailState extends Equatable {
  const StudentOrderDetailState({
    this.status = StudentOrderDetailStatus.loading,
    this.order,
    this.failure,
    this.cancelling = false,
    this.cancelFailure,
    this.cancelledCount = 0,
  });

  final StudentOrderDetailStatus status;
  final StudentOrder? order;
  final Failure? failure;
  final bool cancelling;
  final Failure? cancelFailure;

  /// Tăng mỗi lần huỷ thành công → UI báo snackbar
  final int cancelledCount;

  bool get canCancel {
    final o = order;
    return o != null &&
        o.status.isAwaitingPayment &&
        !o.purchasedByParent &&
        !cancelling;
  }

  StudentOrderDetailState copyWith({
    StudentOrderDetailStatus? status,
    StudentOrder? Function()? order,
    Failure? Function()? failure,
    bool? cancelling,
    Failure? Function()? cancelFailure,
    int? cancelledCount,
  }) => StudentOrderDetailState(
    status: status ?? this.status,
    order: order == null ? this.order : order(),
    failure: failure == null ? this.failure : failure(),
    cancelling: cancelling ?? this.cancelling,
    cancelFailure: cancelFailure == null ? this.cancelFailure : cancelFailure(),
    cancelledCount: cancelledCount ?? this.cancelledCount,
  );

  @override
  List<Object?> get props => [
    status,
    order,
    failure,
    cancelling,
    cancelFailure,
    cancelledCount,
  ];
}

class StudentOrderDetailCubit extends Cubit<StudentOrderDetailState> {
  StudentOrderDetailCubit(this._repository, this._orderId)
    : super(const StudentOrderDetailState());

  final StudentPaymentRepository _repository;
  final String _orderId;
  int _requestId = 0;

  Future<void> load() async {
    final requestId = ++_requestId;
    // Giữ data cũ khi refresh
    emit(
      state.copyWith(
        status: state.order == null
            ? StudentOrderDetailStatus.loading
            : state.status,
        failure: () => null,
      ),
    );
    final result = await _repository.order(_orderId);
    if (isClosed || requestId != _requestId) return;
    result.when(
      success: (order) => emit(
        state.copyWith(
          status: StudentOrderDetailStatus.success,
          order: () => order,
        ),
      ),
      failure: (f) => emit(
        state.order == null
            ? state.copyWith(
                status: StudentOrderDetailStatus.failure,
                failure: () => f,
              )
            : state.copyWith(failure: () => f),
      ),
    );
  }

  Future<void> cancelRequested() async {
    if (!state.canCancel) return;
    emit(state.copyWith(cancelling: true, cancelFailure: () => null));
    final result = await _repository.cancelOrder(_orderId);
    if (isClosed) return;
    final ok = result.isSuccess;
    emit(
      state.copyWith(
        cancelling: false,
        cancelFailure: () => result.errorOrNull,
        cancelledCount: ok ? state.cancelledCount + 1 : null,
      ),
    );
    // Reload để lấy trạng thái thật (huỷ / đã thanh toán)
    await load();
  }
}
