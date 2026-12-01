import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/models/teacher_review.dart';
import 'package:study/features/student/repository/teacher_profile_repository.dart';

enum InstructorReviewsStatus { initial, loading, success, failure }

@immutable
class InstructorReviewsState extends Equatable {
  const InstructorReviewsState({
    this.status = InstructorReviewsStatus.initial,
    this.reviews = const [],
    this.total = 0,
    this.page = 0,
    this.averageRating = 0,
    this.failure,
    this.isLoadingMore = false,
    this.loadMoreFailure,
  });

  final InstructorReviewsStatus status;
  final List<TeacherReview> reviews;
  final int total;

  /// Trang cuối đã tải (0 = chưa tải).
  final int page;
  final double averageRating;
  final Failure? failure;
  final bool isLoadingMore;
  final Failure? loadMoreFailure;

  bool get hasMore => reviews.length < total;

  InstructorReviewsState copyWith({
    InstructorReviewsStatus? status,
    List<TeacherReview>? reviews,
    int? total,
    int? page,
    double? averageRating,
    Failure? Function()? failure,
    bool? isLoadingMore,
    Failure? Function()? loadMoreFailure,
  }) => InstructorReviewsState(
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
  );

  @override
  List<Object?> get props => [
    status,
    reviews,
    total,
    page,
    averageRating,
    failure,
    isLoadingMore,
    loadMoreFailure,
  ];
}

/// Đánh giá theo giảng viên (`GET /teachers/:id/reviews`), phân trang.
class InstructorReviewsCubit extends Cubit<InstructorReviewsState> {
  InstructorReviewsCubit(this._repository, {this.pageSize = 10})
    : super(const InstructorReviewsState());

  final TeacherProfileRepository _repository;
  final int pageSize;

  String? _teacherId;

  // Tải lại → bỏ response cũ (cả load more đang chạy)
  int _request = 0;

  Future<void> load(String teacherId) async {
    _teacherId = teacherId;
    final request = ++_request;
    emit(const InstructorReviewsState(status: InstructorReviewsStatus.loading));
    final result = await _repository.getReviews(teacherId, pageSize: pageSize);
    if (isClosed || request != _request) return;
    result.when(
      success: (page) => emit(
        InstructorReviewsState(
          status: InstructorReviewsStatus.success,
          reviews: page.reviews,
          total: page.total,
          page: 1,
          averageRating: page.averageRating,
        ),
      ),
      failure: (failure) => emit(
        InstructorReviewsState(
          status: InstructorReviewsStatus.failure,
          failure: failure,
        ),
      ),
    );
  }

  Future<void> retry() async {
    final id = _teacherId;
    if (id == null || state.status == InstructorReviewsStatus.loading) return;
    await load(id);
  }

  Future<void> loadMore() async {
    final id = _teacherId;
    // Prevent duplicate request
    if (id == null ||
        state.status != InstructorReviewsStatus.success ||
        state.isLoadingMore ||
        !state.hasMore) {
      return;
    }
    final request = _request;
    final nextPage = state.page + 1;
    emit(state.copyWith(isLoadingMore: true, loadMoreFailure: () => null));
    final result = await _repository.getReviews(
      id,
      page: nextPage,
      pageSize: pageSize,
    );
    if (isClosed || request != _request) return;
    result.when(
      success: (page) {
        // Dedupe theo id: review mới làm lệch offset
        final seen = state.reviews.map((r) => r.id).toSet();
        final merged = [
          ...state.reviews,
          ...page.reviews.where((r) => seen.add(r.id)),
        ];
        emit(
          state.copyWith(
            reviews: merged,
            // Trang rỗng → coi như hết để không gọi vô hạn
            total: page.reviews.isEmpty ? merged.length : page.total,
            page: nextPage,
            averageRating: page.averageRating,
            isLoadingMore: false,
          ),
        );
      },
      failure: (failure) => emit(
        state.copyWith(isLoadingMore: false, loadMoreFailure: () => failure),
      ),
    );
  }
}
