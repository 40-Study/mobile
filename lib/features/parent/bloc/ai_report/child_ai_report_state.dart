import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/data/ai_report/child_ai_report_models.dart';
import 'package:study/features/parent/data/analytics/child_report_period.dart';

enum ChildAiReportStatus { initial, loading, success, failure }

/// [report] giữ lại khi làm mới lỗi; đổi kỳ thì xoá.
@immutable
class ChildAiReportState extends Equatable {
  const ChildAiReportState({
    this.status = ChildAiReportStatus.initial,
    this.period = ChildReportPeriod.week,
    this.report,
    this.failure,
  });

  final ChildAiReportStatus status;
  final ChildReportPeriod period;
  final ChildAiReport? report;
  final Failure? failure;

  ChildAiReportState copyWith({
    ChildAiReportStatus? status,
    ChildReportPeriod? period,
    ChildAiReport? Function()? report,
    Failure? Function()? failure,
  }) => ChildAiReportState(
    status: status ?? this.status,
    period: period ?? this.period,
    report: report != null ? report() : this.report,
    failure: failure != null ? failure() : this.failure,
  );

  @override
  List<Object?> get props => [status, period, report, failure];
}
