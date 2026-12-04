import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';

enum StudentAbsenceListStatus { initial, loading, success, failure }

enum StudentAbsenceNoticeKind { cancelled, cancelFailed }

/// Thông báo một lần sau khi huỷ; [seq] để state luôn khác nhau.
@immutable
class StudentAbsenceNotice extends Equatable {
  const StudentAbsenceNotice(this.kind, this.seq, {this.failure});

  final StudentAbsenceNoticeKind kind;
  final int seq;
  final Failure? failure;

  @override
  List<Object?> get props => [kind, seq, failure];
}

@immutable
class StudentAbsenceListState extends Equatable {
  const StudentAbsenceListState({
    this.status = StudentAbsenceListStatus.initial,
    this.items = const [],
    this.filter,
    this.page = 0,
    this.hasMore = false,
    this.loadingMore = false,
    this.failure,
    this.failedOnLoadMore = false,
    this.cancellingIds = const {},
    this.notice,
  });

  final StudentAbsenceListStatus status;
  final List<AbsenceRequest> items;

  /// null = tất cả trạng thái.
  final AbsenceRequestStatus? filter;
  final int page;
  final bool hasMore;
  final bool loadingMore;
  final Failure? failure;
  final bool failedOnLoadMore;
  final Set<String> cancellingIds;
  final StudentAbsenceNotice? notice;

  bool get isLoading =>
      status == StudentAbsenceListStatus.initial ||
      status == StudentAbsenceListStatus.loading;

  StudentAbsenceListState copyWith({
    StudentAbsenceListStatus? status,
    List<AbsenceRequest>? items,
    AbsenceRequestStatus? Function()? filter,
    int? page,
    bool? hasMore,
    bool? loadingMore,
    Failure? Function()? failure,
    bool? failedOnLoadMore,
    Set<String>? cancellingIds,
    StudentAbsenceNotice? Function()? notice,
  }) => StudentAbsenceListState(
    status: status ?? this.status,
    items: items == null ? this.items : List.unmodifiable(items),
    filter: filter == null ? this.filter : filter(),
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    loadingMore: loadingMore ?? this.loadingMore,
    failure: failure == null ? this.failure : failure(),
    failedOnLoadMore: failedOnLoadMore ?? this.failedOnLoadMore,
    cancellingIds: cancellingIds == null
        ? this.cancellingIds
        : Set.unmodifiable(cancellingIds),
    notice: notice == null ? this.notice : notice(),
  );

  @override
  List<Object?> get props => [
    status,
    items,
    filter,
    page,
    hasMore,
    loadingMore,
    failure,
    failedOnLoadMore,
    cancellingIds,
    notice,
  ];
}
