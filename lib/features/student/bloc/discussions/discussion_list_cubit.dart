import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/data/discussions/discussion_models.dart';
import 'package:study/features/student/data/discussions/discussions_repository.dart';

enum DiscussionListStatus { initial, loading, success, failure }

enum DiscussionSubmitStatus { idle, submitting, success, failure }

/// Giới hạn an toàn khi duyệt hết trang.
const discussionMaxPages = 50;

@immutable
class DiscussionListState extends Equatable {
  const DiscussionListState({
    this.status = DiscussionListStatus.initial,
    this.posts = const [],
    this.total = 0,
    this.page = 0,
    this.category,
    this.failure,
    this.isLoadingMore = false,
    this.loadMoreFailure,
    this.submitStatus = DiscussionSubmitStatus.idle,
    this.submitFailure,
  });

  final DiscussionListStatus status;
  final List<DiscussionPost> posts;
  final int total;

  /// Trang cuối đã tải (0 = chưa tải).
  final int page;

  /// Lọc diễn đàn; null = tất cả. Không dùng cho hỏi đáp theo bài.
  final String? category;
  final Failure? failure;
  final bool isLoadingMore;
  final Failure? loadMoreFailure;
  final DiscussionSubmitStatus submitStatus;
  final Failure? submitFailure;

  bool get hasMore => posts.length < total && page < discussionMaxPages;

  DiscussionListState copyWith({
    DiscussionListStatus? status,
    List<DiscussionPost>? posts,
    int? total,
    int? page,
    Failure? Function()? failure,
    bool? isLoadingMore,
    Failure? Function()? loadMoreFailure,
    DiscussionSubmitStatus? submitStatus,
    Failure? Function()? submitFailure,
  }) => DiscussionListState(
    status: status ?? this.status,
    posts: posts != null ? List.unmodifiable(posts) : this.posts,
    total: total ?? this.total,
    page: page ?? this.page,
    category: category,
    failure: failure != null ? failure() : this.failure,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    loadMoreFailure: loadMoreFailure != null
        ? loadMoreFailure()
        : this.loadMoreFailure,
    submitStatus: submitStatus ?? this.submitStatus,
    submitFailure: submitFailure != null ? submitFailure() : this.submitFailure,
  );

  @override
  List<Object?> get props => [
    status,
    posts,
    total,
    page,
    category,
    failure,
    isLoadingMore,
    loadMoreFailure,
    submitStatus,
    submitFailure,
  ];
}

/// List diễn đàn (lessonId null) hoặc hỏi đáp của một bài học.
class DiscussionListCubit extends Cubit<DiscussionListState> {
  DiscussionListCubit(this._repository, {String? lessonId})
    : _lessonId = lessonId,
      super(const DiscussionListState());

  final DiscussionsRepository _repository;
  final String? _lessonId;

  // Tăng mỗi lần tải lại → bỏ response cũ về muộn
  int _request = 0;

  bool get _isLesson => _lessonId != null;

  Future<void> load() => _loadFirst(state.category, keepPosts: false);

  /// Pull-to-refresh: giữ list cũ trong lúc tải.
  Future<void> refresh() => _loadFirst(state.category, keepPosts: true);

  Future<void> selectCategory(String? category) async {
    if (_isLesson || category == state.category) return;
    await _loadFirst(category, keepPosts: false);
  }

  Future<void> _loadFirst(String? category, {required bool keepPosts}) async {
    final request = ++_request;
    emit(
      DiscussionListState(
        status: DiscussionListStatus.loading,
        posts: keepPosts ? state.posts : const [],
        total: keepPosts ? state.total : 0,
        page: keepPosts ? state.page : 0,
        category: category,
        submitStatus: state.submitStatus == DiscussionSubmitStatus.submitting
            ? state.submitStatus
            : DiscussionSubmitStatus.idle,
      ),
    );
    final result = await _fetch(category, 1);
    if (isClosed || request != _request) return;
    result.when(
      success: (page) => emit(
        state.copyWith(
          status: DiscussionListStatus.success,
          posts: page.posts,
          total: page.total,
          page: 1,
          failure: () => null,
        ),
      ),
      failure: (failure) => emit(
        state.copyWith(
          status: DiscussionListStatus.failure,
          failure: () => failure,
        ),
      ),
    );
  }

  Future<void> loadMore() async {
    if (state.status != DiscussionListStatus.success ||
        state.isLoadingMore ||
        !state.hasMore) {
      return;
    }
    final request = _request;
    final nextPage = state.page + 1;
    emit(state.copyWith(isLoadingMore: true, loadMoreFailure: () => null));
    final result = await _fetch(state.category, nextPage);
    if (isClosed || request != _request) return;
    result.when(
      success: (page) {
        // Dedupe theo id: bài mới đăng làm lệch offset
        final seen = state.posts.map((p) => p.id).toSet();
        final merged = [
          ...state.posts,
          ...page.posts.where((p) => seen.add(p.id)),
        ];
        emit(
          state.copyWith(
            posts: merged,
            total: page.total,
            // Trang rỗng → dừng để không gọi vô hạn
            page: page.posts.isEmpty ? discussionMaxPages : nextPage,
            isLoadingMore: false,
          ),
        );
      },
      failure: (failure) => emit(
        state.copyWith(isLoadingMore: false, loadMoreFailure: () => failure),
      ),
    );
  }

  /// Đăng bài; validate ở UI, chặn bấm lặp ở đây.
  Future<void> createPost({
    required String title,
    required String content,
    String? category,
  }) async {
    if (state.submitStatus == DiscussionSubmitStatus.submitting) return;
    final cat = _isLesson ? discussionLessonCategory : category;
    if (cat == null || title.trim().isEmpty || content.trim().isEmpty) return;
    emit(
      state.copyWith(
        submitStatus: DiscussionSubmitStatus.submitting,
        submitFailure: () => null,
      ),
    );
    final result = await _repository.createPost(
      title: title,
      content: content,
      category: cat,
      lessonId: _lessonId,
    );
    if (isClosed) return;
    final failure = result.errorOrNull;
    if (failure != null) {
      emit(
        state.copyWith(
          submitStatus: DiscussionSubmitStatus.failure,
          submitFailure: () => failure,
        ),
      );
      return;
    }
    emit(state.copyWith(submitStatus: DiscussionSubmitStatus.success));
    // Tải lại để lấy thứ tự + số liệu theo server
    await refresh();
  }

  Future<ApiResult<DiscussionPage>> _fetch(String? category, int page) {
    final lessonId = _lessonId;
    return lessonId != null
        ? _repository.listByLesson(lessonId, page: page)
        : _repository.listPosts(category: category, page: page);
  }
}
