import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/portfolio/portfolio_models.dart';
import 'package:study/features/student/data/portfolio/portfolio_repository.dart';

enum PortfolioStatus { loading, success, failure }

@immutable
class PortfolioState extends Equatable {
  const PortfolioState({
    this.status = PortfolioStatus.loading,
    this.me,
    this.failure,
  });

  final PortfolioStatus status;
  final PortfolioMe? me;
  final Failure? failure;

  @override
  List<Object?> get props => [status, me, failure];

  // Redact: không log nội dung CV
  @override
  String toString() => 'PortfolioState($status)';
}

/// Màn xem portfolio (GET /portfolio/me).
class PortfolioCubit extends Cubit<PortfolioState> {
  PortfolioCubit(this._repository) : super(const PortfolioState());

  final PortfolioRepository _repository;
  int _request = 0;

  Future<void> load() async {
    if (isClosed) return;
    final request = ++_request;
    emit(PortfolioState(me: state.me));
    final result = await _repository.getMe();
    if (isClosed || request != _request) return;
    result.when(
      success: (me) =>
          emit(PortfolioState(status: PortfolioStatus.success, me: me)),
      failure: (failure) => emit(
        PortfolioState(
          status: PortfolioStatus.failure,
          me: state.me,
          failure: failure,
        ),
      ),
    );
  }

  /// Cập nhật ngay sau khi màn sửa lưu xong, khỏi gọi lại API.
  void replaceDocument(PortfolioDocument document) {
    final me = state.me;
    if (isClosed || me == null) return;
    emit(
      PortfolioState(
        status: PortfolioStatus.success,
        me: PortfolioMe(
          aiConfigured: me.aiConfigured,
          portfolio: document,
          fullName: me.fullName,
          email: me.email,
          updatedAt: DateTime.now(),
        ),
      ),
    );
  }
}
