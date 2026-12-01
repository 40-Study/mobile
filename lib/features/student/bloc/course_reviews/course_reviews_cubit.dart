import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/course/data/dto/create_review_dto.dart';
import 'package:study/features/course/data/models/course_review.dart';
import 'package:study/features/course/data/models/review_model.dart';
import 'package:study/features/course/repository/course_repository.dart';
import 'package:study/features/student/bloc/course_reviews/course_reviews_state.dart';

export 'course_reviews_state.dart';

const _helpful = 'helpful';

/// Danh sách + viết/sửa/xoá review của một khoá (`/courses/:id/reviews`).
class CourseReviewsCubit extends Cubit<CourseReviewsState> {
  CourseReviewsCubit(
    this._repository, {
    required String courseId,
    String? viewerId,
    this.pageSize = 10,
  }) : _courseId = courseId,
       _viewerId = (viewerId?.isEmpty ?? true) ? null : viewerId,
       super(const CourseReviewsState());

  final CourseRepository _repository;
  final String _courseId;
  final String? _viewerId;
  final int pageSize;

  /// Token cho list: reload/refresh mới làm response cũ bị bỏ.
  int _listToken = 0;

  Future<void> load() async {
    final token = ++_listToken;
    emit(
      state.copyWith(
        status: CourseReviewsStatus.loading,
        failure: () => null,
        isLoadingMore: false,
        loadMoreFailure: () => null,
      ),
    );
    await _fetchFirstPage(token, silent: false);
  }

  Future<void> loadMore() async {
    if (state.status != CourseReviewsStatus.success ||
        state.isLoadingMore ||
        !state.hasMore) {
      return;
    }
    final token = _listToken;
    emit(state.copyWith(isLoadingMore: true, loadMoreFailure: () => null));
    final result = await _repository.getCourseReviews(
      _courseId,
      page: state.page + 1,
      pageSize: pageSize,
      userId: _viewerId,
    );
    if (isClosed || token != _listToken) return;
    result.when(
      success: (page) {
        final known = {for (final r in state.reviews) r.id};
        final merged = [
          ...state.reviews,
          ...page.reviews.where((r) => !known.contains(r.id)),
        ];
        emit(
          state.copyWith(
            reviews: merged,
            page: page.page,
            total: page.total,
            averageRating: page.averageRating,
            isLoadingMore: false,
            ownReview: () => _findOwn(page.reviews) ?? state.ownReview,
          ),
        );
      },
      failure: (failure) => emit(
        state.copyWith(isLoadingMore: false, loadMoreFailure: () => failure),
      ),
    );
  }

  /// Tạo mới nếu chưa có review của mình, ngược lại cập nhật.
  Future<void> submit({required int rating, String comment = ''}) async {
    if (_viewerId == null || state.isSubmitting || state.deletingId != null) {
      return;
    }
    if (rating < 1 || rating > 5) return;
    final text = comment.trim();
    final own = state.ownReview;
    emit(state.copyWith(isSubmitting: true));
    final result = own == null
        ? await _repository.createReview(
            _courseId,
            CreateReviewDto(
              rating: rating,
              comment: text.isEmpty ? null : text,
            ),
          )
        // Update gửi "" để xoá comment cũ
        : await _repository.updateReview(
            own.id,
            CreateReviewDto(rating: rating, comment: text),
          );
    if (isClosed) return;
    final action = own == null
        ? CourseReviewsAction.created
        : CourseReviewsAction.updated;
    result.when(
      success: (review) {
        final saved = own == null
            ? review
            : review.copyWith(
                // Response update không kèm reaction của mình
                userReaction: own.userReaction,
                userName: review.userName ?? own.userName,
              );
        final reviews = own == null
            ? [saved, ...state.reviews.where((r) => r.id != saved.id)]
            : [for (final r in state.reviews) r.id == own.id ? saved : r];
        emit(
          state.copyWith(
            reviews: reviews,
            total: own == null ? state.total + 1 : state.total,
            ownReview: () => saved,
            isSubmitting: false,
            actionSeq: state.actionSeq + 1,
            lastAction: () => action,
            actionFailure: () => null,
          ),
        );
        _refreshSilently();
      },
      failure: (failure) {
        emit(
          state.copyWith(
            isSubmitting: false,
            actionSeq: state.actionSeq + 1,
            lastAction: () => action,
            actionFailure: () => failure,
          ),
        );
        // 409 đã review / 404 review mất: tải lại để khớp server
        if (failure case ServerFailure(statusCode: 409 || 404)) {
          _refreshSilently();
        }
      },
    );
  }

  Future<void> deleteOwn() async {
    final own = state.ownReview;
    if (own == null || state.deletingId != null || state.isSubmitting) return;
    emit(state.copyWith(deletingId: () => own.id));
    final result = await _repository.deleteReview(own.id);
    if (isClosed) return;
    result.when(
      success: (_) {
        emit(
          state.copyWith(
            reviews: state.reviews.where((r) => r.id != own.id).toList(),
            total: state.total > 0 ? state.total - 1 : 0,
            ownReview: () => null,
            deletingId: () => null,
            actionSeq: state.actionSeq + 1,
            lastAction: () => CourseReviewsAction.deleted,
            actionFailure: () => null,
          ),
        );
        _refreshSilently();
      },
      failure: (failure) => emit(
        state.copyWith(
          deletingId: () => null,
          actionSeq: state.actionSeq + 1,
          lastAction: () => CourseReviewsAction.deleted,
          actionFailure: () => failure,
        ),
      ),
    );
  }

  /// Bật/tắt "Hữu ích" cho review của người khác.
  Future<void> toggleHelpful(String reviewId) async {
    if (_viewerId == null || state.reactingIds.contains(reviewId)) return;
    final target = _byId(reviewId);
    if (target == null || target.userId == _viewerId) return;
    final wasHelpful = target.userReaction == _helpful;
    emit(state.copyWith(reactingIds: {...state.reactingIds, reviewId}));
    final result = wasHelpful
        ? await _repository.removeReviewReaction(reviewId)
        : await _repository.reactToReview(reviewId, reactionType: _helpful);
    if (isClosed) return;
    final reacting = {...state.reactingIds}..remove(reviewId);
    result.when(
      success: (_) {
        final count = target.helpfulCount + (wasHelpful ? -1 : 1);
        emit(
          state.copyWith(
            reviews: [
              for (final r in state.reviews)
                r.id == reviewId
                    ? r.copyWith(
                        helpfulCount: count < 0 ? 0 : count,
                        userReaction: wasHelpful ? null : _helpful,
                      )
                    : r,
            ],
            reactingIds: reacting,
            actionSeq: state.actionSeq + 1,
            lastAction: () => CourseReviewsAction.reacted,
            actionFailure: () => null,
          ),
        );
      },
      failure: (failure) => emit(
        state.copyWith(
          reactingIds: reacting,
          actionSeq: state.actionSeq + 1,
          lastAction: () => CourseReviewsAction.reacted,
          actionFailure: () => failure,
        ),
      ),
    );
  }

  ReviewModel? _byId(String id) {
    for (final r in state.reviews) {
      if (r.id == id) return r;
    }
    return null;
  }

  ReviewModel? _findOwn(List<ReviewModel> reviews) {
    final viewer = _viewerId;
    if (viewer == null) return null;
    for (final r in reviews) {
      if (r.userId == viewer) return r;
    }
    return null;
  }

  // Refresh trang 1 để lấy lại điểm trung bình/tổng sau khi ghi
  void _refreshSilently() => _fetchFirstPage(++_listToken, silent: true);

  Future<void> _fetchFirstPage(int token, {required bool silent}) async {
    final result = await _repository.getCourseReviews(
      _courseId,
      pageSize: pageSize,
      userId: _viewerId,
    );
    if (isClosed || token != _listToken) return;
    result.when(
      success: (CourseReviewPage page) => emit(
        state.copyWith(
          status: CourseReviewsStatus.success,
          reviews: page.reviews,
          total: page.total,
          page: page.page,
          averageRating: page.averageRating,
          failure: () => null,
          isLoadingMore: false,
          // Review của mình có thể nằm ngoài trang 1 → giữ bản đã biết
          ownReview: () =>
              _findOwn(page.reviews) ?? (silent ? state.ownReview : null),
        ),
      ),
      failure: (failure) {
        // Refresh ngầm lỗi thì giữ list hiện có
        if (silent) return;
        emit(
          state.copyWith(
            status: CourseReviewsStatus.failure,
            failure: () => failure,
          ),
        );
      },
    );
  }
}
