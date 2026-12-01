import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/data/attendance/child_attendance_models.dart';

enum ChildAttendanceLoadStatus { initial, loading, success, failure }

@immutable
class ChildAttendanceState extends Equatable {
  const ChildAttendanceState({
    this.status = ChildAttendanceLoadStatus.initial,
    this.records = const [],
    this.stats,
    this.page = 0,
    this.total = 0,
    this.hasMore = false,
    this.loadingMore = false,
    this.failure,
    this.failedOnLoadMore = false,
  });

  final ChildAttendanceLoadStatus status;
  final List<ChildAttendanceRecord> records;
  final ChildAttendanceStats? stats;
  final int page;
  final int total;
  final bool hasMore;
  final bool loadingMore;
  final Failure? failure;

  /// true khi [failure] đến từ loadMore (vẫn giữ danh sách cũ).
  final bool failedOnLoadMore;

  bool get isLoading =>
      status == ChildAttendanceLoadStatus.initial ||
      status == ChildAttendanceLoadStatus.loading;

  ChildAttendanceState copyWith({
    ChildAttendanceLoadStatus? status,
    List<ChildAttendanceRecord>? records,
    ChildAttendanceStats? Function()? stats,
    int? page,
    int? total,
    bool? hasMore,
    bool? loadingMore,
    Failure? Function()? failure,
    bool? failedOnLoadMore,
  }) => ChildAttendanceState(
    status: status ?? this.status,
    records: records == null ? this.records : List.unmodifiable(records),
    stats: stats == null ? this.stats : stats(),
    page: page ?? this.page,
    total: total ?? this.total,
    hasMore: hasMore ?? this.hasMore,
    loadingMore: loadingMore ?? this.loadingMore,
    failure: failure == null ? this.failure : failure(),
    failedOnLoadMore: failedOnLoadMore ?? this.failedOnLoadMore,
  );

  @override
  List<Object?> get props => [
    status,
    records,
    stats,
    page,
    total,
    hasMore,
    loadingMore,
    failure,
    failedOnLoadMore,
  ];
}
