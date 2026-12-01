import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/course/data/models/review_model.dart';

enum CourseReviewsStatus { initial, loading, success, failure }

/// Thao tác ghi vừa kết thúc, UI nghe `actionSeq` để hiện snackbar/reset form.
enum CourseReviewsAction { created, updated, deleted, reacted }

@immutable
class CourseReviewsState extends Equatable {
  const CourseReviewsState({
    this.status = CourseReviewsStatus.initial,
    this.reviews = const [],
    this.total = 0,
    this.page = 0,
    this.averageRating = 0,
    this.failure,
    this.isLoadingMore = false,
    this.loadMoreFailure,
    this.ownReview,
    this.isSubmitting = false,
    this.deletingId,
    this.reactingIds = const {},
    this.actionSeq = 0,
    this.lastAction,
    this.actionFailure,
  });

  final CourseReviewsStatus status;
  final List<ReviewModel> reviews;
  final int total;

  /// Trang cuối đã tải (0 = chưa tải).
  final int page;
  final double averageRating;
  final Failure? failure;
  final bool isLoadingMore;
  final Failure? loadMoreFailure;

  /// Review của người đang xem, giữ riêng khỏi list phân trang.
  final ReviewModel? ownReview;
  final bool isSubmitting;
  final String? deletingId;
  final Set<String> reactingIds;
  final int actionSeq;
  final CourseReviewsAction? lastAction;
  final Failure? actionFailure;

  bool get hasMore => reviews.length < total;

  String? get ownReviewId => ownReview?.id;

  CourseReviewsState copyWith({
    CourseReviewsStatus? status,
    List<ReviewModel>? reviews,
    int? total,
    int? page,
    double? averageRating,
    Failure? Function()? failure,
    bool? isLoadingMore,
    Failure? Function()? loadMoreFailure,
    ReviewModel? Function()? ownReview,
    bool? isSubmitting,
    String? Function()? deletingId,
    Set<String>? reactingIds,
    int? actionSeq,
    CourseReviewsAction? Function()? lastAction,
    Failure? Function()? actionFailure,
  }) {
    return CourseReviewsState(
      status: status ?? this.status,
      reviews: reviews != null ? List.unmodifiable(reviews) : this.reviews,
      total: total ?? this.total,
      page: page ?? this.page,
      averageRating: averageRating ?? this.averageRating,
      failure: failure != null ? failure() : this.failure,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreFailure: loadMoreFailure != null
          ? loadMoreFailure()
          : this.loadMoreFailure,
      ownReview: ownReview != null ? ownReview() : this.ownReview,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      deletingId: deletingId != null ? deletingId() : this.deletingId,
      reactingIds: reactingIds != null
          ? Set.unmodifiable(reactingIds)
          : this.reactingIds,
      actionSeq: actionSeq ?? this.actionSeq,
      lastAction: lastAction != null ? lastAction() : this.lastAction,
      actionFailure: actionFailure != null
          ? actionFailure()
          : this.actionFailure,
    );
  }

  @override
  List<Object?> get props => [
    status,
    List.of(reviews),
    total,
    page,
    averageRating,
    failure,
    isLoadingMore,
    loadMoreFailure,
    ownReview,
    isSubmitting,
    deletingId,
    Set.of(reactingIds),
    actionSeq,
    lastAction,
    actionFailure,
  ];
}
