import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/contests/contest_models.dart';
import 'package:study/features/student/data/contests/contest_repository.dart';

enum ContestCertificateStatus { initial, loading, success, failure }

@immutable
class ContestCertificateState extends Equatable {
  const ContestCertificateState({
    this.status = ContestCertificateStatus.initial,
    this.certificate,
    this.failure,
  });

  final ContestCertificateStatus status;
  final ContestCertificate? certificate;
  final Failure? failure;

  @override
  List<Object?> get props => [status, certificate, failure];
}

class ContestCertificateCubit extends Cubit<ContestCertificateState> {
  ContestCertificateCubit(this._repository)
    : super(const ContestCertificateState());

  final ContestRepository _repository;
  String? _contestId;
  int _request = 0;

  Future<void> load(String contestId) async {
    _contestId = contestId;
    final request = ++_request;
    emit(
      const ContestCertificateState(status: ContestCertificateStatus.loading),
    );
    final result = await _repository.certificate(contestId);
    if (isClosed || request != _request) return;
    result.when(
      success: (value) => emit(
        ContestCertificateState(
          status: ContestCertificateStatus.success,
          certificate: value,
        ),
      ),
      failure: (failure) => emit(
        ContestCertificateState(
          status: ContestCertificateStatus.failure,
          failure: failure,
        ),
      ),
    );
  }

  Future<void> retry() async {
    final id = _contestId;
    if (id == null || state.status == ContestCertificateStatus.loading) return;
    await load(id);
  }
}
