import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/data/analytics/child_focus_models.dart';
import 'package:study/features/parent/data/analytics/child_report_period.dart';

enum ChildFocusStatus { initial, loading, success, failure }

/// [data] giữ lại khi refresh lỗi (UI báo dữ liệu cũ); đổi kỳ thì xoá.
@immutable
class ChildFocusState extends Equatable {
  const ChildFocusState({
    this.status = ChildFocusStatus.initial,
    this.period = ChildReportPeriod.week,
    this.data,
    this.failure,
  });

  final ChildFocusStatus status;
  final ChildReportPeriod period;
  final ChildFocusSeries? data;
  final Failure? failure;

  ChildFocusState copyWith({
    ChildFocusStatus? status,
    ChildReportPeriod? period,
    ChildFocusSeries? Function()? data,
    Failure? Function()? failure,
  }) => ChildFocusState(
    status: status ?? this.status,
    period: period ?? this.period,
    data: data != null ? data() : this.data,
    failure: failure != null ? failure() : this.failure,
  );

  @override
  List<Object?> get props => [status, period, data, failure];
}
