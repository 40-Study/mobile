import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/reports/report_models.dart';
import 'package:study/features/student/data/reports/reports_repository.dart';

enum ReportSheetStatus { editing, submitting, success, duplicate, failure }

@immutable
class ReportSheetState extends Equatable {
  const ReportSheetState({
    this.status = ReportSheetStatus.editing,
    this.reason,
    this.failure,
  });

  final ReportSheetStatus status;
  final ReportReason? reason;
  final Failure? failure;

  bool get canSubmit =>
      reason != null &&
      status != ReportSheetStatus.submitting &&
      status != ReportSheetStatus.success &&
      status != ReportSheetStatus.duplicate;

  @override
  List<Object?> get props => [status, reason, failure];
}

/// Gửi một báo cáo (POST /reports). Mỗi sheet một cubit.
class ReportSheetCubit extends Cubit<ReportSheetState> {
  ReportSheetCubit(this._repository, {required this.type, required this.id})
    : super(const ReportSheetState());

  final ReportsRepository _repository;
  final ReportTargetType type;
  final String id;

  void selectReason(ReportReason reason) {
    if (isClosed || state.status == ReportSheetStatus.submitting) return;
    emit(ReportSheetState(reason: reason));
  }

  Future<void> submit(String description) async {
    // Prevent duplicate request
    if (isClosed || !state.canSubmit) return;
    final reason = state.reason!;
    emit(
      ReportSheetState(status: ReportSheetStatus.submitting, reason: reason),
    );
    final result = await _repository.create(
      type: type,
      id: id,
      reason: reason,
      description: description,
    );
    if (isClosed) return;
    result.when(
      success: (_) => emit(
        ReportSheetState(status: ReportSheetStatus.success, reason: reason),
      ),
      failure: (failure) => emit(
        ReportSheetState(
          status: failure.code == reportDuplicateCode
              ? ReportSheetStatus.duplicate
              : ReportSheetStatus.failure,
          reason: reason,
          failure: failure,
        ),
      ),
    );
  }
}
