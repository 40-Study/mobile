import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/data/models/parent_open_class.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';

enum ParentOpenClassesStatus { loading, success, failure }

@immutable
class ParentOpenClassesState extends Equatable {
  const ParentOpenClassesState({
    this.status = ParentOpenClassesStatus.loading,
    this.classes = const [],
    this.failure,
  });

  final ParentOpenClassesStatus status;
  final List<ParentOpenClass> classes;
  final Failure? failure;

  @override
  List<Object?> get props => [status, classes, failure];
}

/// Lớp đang mở của một khoá cho sheet chọn lớp (phụ huynh).
class ParentOpenClassesCubit extends Cubit<ParentOpenClassesState> {
  ParentOpenClassesCubit(this._repository, this._courseId)
    : super(const ParentOpenClassesState());

  final ParentPaymentRepository _repository;
  final String _courseId;
  int _requestId = 0;

  Future<void> load() async {
    final id = ++_requestId;
    emit(const ParentOpenClassesState());
    final result = await _repository.getOpenClasses(_courseId);
    if (isClosed || id != _requestId) return;
    result.when(
      success: (list) => emit(
        ParentOpenClassesState(
          status: ParentOpenClassesStatus.success,
          classes: list,
        ),
      ),
      failure: (f) => emit(
        ParentOpenClassesState(
          status: ParentOpenClassesStatus.failure,
          failure: f,
        ),
      ),
    );
  }
}
