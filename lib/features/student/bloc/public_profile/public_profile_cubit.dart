import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/public_profile/public_profile_models.dart';
import 'package:study/features/student/data/public_profile/public_profile_repository.dart';

enum PublicLookupStatus { initial, loading, success, failure, invalidInput }

@immutable
class PublicLookupState<T> extends Equatable {
  const PublicLookupState({
    this.status = PublicLookupStatus.initial,
    this.data,
    this.failure,
  });

  final PublicLookupStatus status;
  final T? data;
  final Failure? failure;

  PublicLookupState<T> copyWith({
    PublicLookupStatus? status,
    T? data,
    Failure? failure,
  }) => PublicLookupState<T>(
    status: status ?? this.status,
    data: data ?? this.data,
    failure: failure ?? this.failure,
  );

  @override
  List<Object?> get props => [status, data, failure];

  // Redact state để BlocObserver không log tên người học.
  @override
  String toString() => 'PublicLookupState($status)';
}

class PublicProfileCubit
    extends Cubit<PublicLookupState<StudentPublicProfile>> {
  PublicProfileCubit(this._repository) : super(const PublicLookupState());

  final PublicProfileRepository _repository;
  int _request = 0;

  Future<void> load(String userId) async {
    if (isClosed) return;
    final request = ++_request;
    emit(const PublicLookupState(status: PublicLookupStatus.loading));
    final result = await _repository.getProfile(userId);
    if (isClosed || request != _request) return;
    result.when(
      success: (profile) => emit(
        PublicLookupState(status: PublicLookupStatus.success, data: profile),
      ),
      failure: (failure) => emit(
        PublicLookupState(status: PublicLookupStatus.failure, failure: failure),
      ),
    );
  }
}

class CertificateVerifyCubit
    extends Cubit<PublicLookupState<CertificateVerification>> {
  CertificateVerifyCubit(this._repository) : super(const PublicLookupState());

  final PublicProfileRepository _repository;
  int _request = 0;

  void clear() {
    if (isClosed) return;
    ++_request;
    emit(const PublicLookupState());
  }

  Future<void> verify(String input) async {
    if (isClosed || state.status == PublicLookupStatus.loading) return;
    final number = input
        .replaceAll(RegExp('[\u200B-\u200D\u2060\uFEFF]'), '')
        .trim();
    final request = ++_request;
    if (number.isEmpty) {
      emit(const PublicLookupState(status: PublicLookupStatus.invalidInput));
      return;
    }
    emit(const PublicLookupState(status: PublicLookupStatus.loading));
    final result = await _repository.verifyCertificate(number);
    if (isClosed ||
        request != _request ||
        state.status != PublicLookupStatus.loading) {
      return;
    }
    result.when(
      success: (certificate) => emit(
        PublicLookupState(
          status: PublicLookupStatus.success,
          data: certificate,
        ),
      ),
      failure: (failure) => emit(
        PublicLookupState(status: PublicLookupStatus.failure, failure: failure),
      ),
    );
  }
}
