import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';

enum ChildAbsenceListStatus { initial, loading, success, failure }

enum ChildAbsenceNoticeKind { cancelled, cancelFailed }

/// Thông báo một lần (snackbar) sau khi huỷ đơn; [seq] để state luôn khác nhau.
@immutable
class ChildAbsenceNotice extends Equatable {
  const ChildAbsenceNotice(this.kind, this.seq, {this.failure});

  final ChildAbsenceNoticeKind kind;
  final int seq;
  final Failure? failure;

  @override
  List<Object?> get props => [kind, seq, failure];
}

@immutable
class ChildAbsenceListState extends Equatable {
  const ChildAbsenceListState({
    this.status = ChildAbsenceListStatus.initial,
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

  final ChildAbsenceListStatus status;
  final List<AbsenceRequest> items;

  /// null = tất cả trạng thái.
  final AbsenceRequestStatus? filter;
  final int page;
  final bool hasMore;
  final bool loadingMore;
  final Failure? failure;
  final bool failedOnLoadMore;
  final Set<String> cancellingIds;
  final ChildAbsenceNotice? notice;

  bool get isLoading =>
      status == ChildAbsenceListStatus.initial ||
      status == ChildAbsenceListStatus.loading;

  ChildAbsenceListState copyWith({
    ChildAbsenceListStatus? status,
    List<AbsenceRequest>? items,
    AbsenceRequestStatus? Function()? filter,
    int? page,
    bool? hasMore,
    bool? loadingMore,
    Failure? Function()? failure,
    bool? failedOnLoadMore,
    Set<String>? cancellingIds,
    ChildAbsenceNotice? Function()? notice,
  }) => ChildAbsenceListState(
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
