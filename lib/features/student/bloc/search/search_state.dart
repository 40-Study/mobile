import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/bloc/search/search_event.dart';
import 'package:study/features/student/data/models/recommended_course_item.dart';

class SearchResult extends Equatable {
  const SearchResult({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.type,
    this.imageUrl,
    this.courseId,
    this.lessonId,
    this.canOpenLesson = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final SearchFilter type;
  final String? imageUrl;

  /// Khoá chứa bài/quiz; mở chi tiết khoá khi chưa vào được bài.
  final String? courseId;
  final String? lessonId;

  /// Bài học thử (`is_preview`) hoặc đã ghi danh khoá → mở thẳng bài.
  final bool canOpenLesson;

  @override
  List<Object?> get props => [
    id,
    title,
    subtitle,
    type,
    imageUrl,
    courseId,
    lessonId,
    canOpenLesson,
  ];
}

/// Kết quả phân trang của một loại (bài học / quiz).
@immutable
class SearchSection extends Equatable {
  const SearchSection({
    this.items = const [],
    this.total = 0,
    this.page = 0,
    this.failure,
    this.isLoadingMore = false,
    this.loadMoreFailure,
  });

  final List<SearchResult> items;
  final int total;

  /// Trang cuối đã tải (0 = chưa tải được).
  final int page;

  /// Lỗi tải trang 1; giữ riêng để loại khác vẫn hiện.
  final Failure? failure;
  final bool isLoadingMore;
  final Failure? loadMoreFailure;

  bool get hasMore => failure == null && page > 0 && items.length < total;

  SearchSection copyWith({
    List<SearchResult>? items,
    int? total,
    int? page,
    Failure? Function()? failure,
    bool? isLoadingMore,
    Failure? Function()? loadMoreFailure,
  }) => SearchSection(
    items: items != null ? List.unmodifiable(items) : this.items,
    total: total ?? this.total,
    page: page ?? this.page,
    failure: failure != null ? failure() : this.failure,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    loadMoreFailure: loadMoreFailure != null
        ? loadMoreFailure()
        : this.loadMoreFailure,
  );

  @override
  List<Object?> get props => [
    items,
    total,
    page,
    failure,
    isLoadingMore,
    loadMoreFailure,
  ];
}

@immutable
sealed class SearchState extends Equatable {
  const SearchState();

  @override
  List<Object?> get props => [];
}

final class SearchInitial extends SearchState {
  const SearchInitial({
    this.recentSearches = const [],
    this.recommendedCourses = const [],
    this.failure,
    this.isLoadingRecommendations = false,
  });

  final List<String> recentSearches;
  final List<RecommendedCourseItem> recommendedCourses;
  final Failure? failure;
  final bool isLoadingRecommendations;

  SearchInitial copyWith({
    List<String>? recentSearches,
    List<RecommendedCourseItem>? recommendedCourses,
    Failure? failure,
    bool? isLoadingRecommendations,
  }) {
    return SearchInitial(
      recentSearches: recentSearches ?? this.recentSearches,
      recommendedCourses: recommendedCourses ?? this.recommendedCourses,
      failure: failure ?? this.failure,
      isLoadingRecommendations:
          isLoadingRecommendations ?? this.isLoadingRecommendations,
    );
  }

  @override
  List<Object?> get props => [
    recentSearches,
    recommendedCourses,
    failure,
    isLoadingRecommendations,
  ];
}

final class SearchInProgress extends SearchState {
  const SearchInProgress({required this.query, required this.filter});

  final String query;
  final SearchFilter filter;

  @override
  List<Object?> get props => [query, filter];
}

final class SearchSuccess extends SearchState {
  const SearchSuccess({
    required this.query,
    required this.filter,
    required this.results,
    this.courseFailure,
    this.lessons = const SearchSection(),
    this.quizzes = const SearchSection(),
  });

  final String query;
  final SearchFilter filter;

  /// Kết quả khoá học (`/api/courses?keyword=`).
  final List<SearchResult> results;
  final Failure? courseFailure;
  final SearchSection lessons;
  final SearchSection quizzes;

  List<SearchResult> get filteredResults => switch (filter) {
    SearchFilter.all => [...results, ...lessons.items, ...quizzes.items],
    SearchFilter.course => results,
    SearchFilter.lesson => lessons.items,
    SearchFilter.quiz => quizzes.items,
  };

  /// Section phân trang của tab đang chọn (null với Tất cả / Khoá học).
  SearchSection? get currentSection => switch (filter) {
    SearchFilter.lesson => lessons,
    SearchFilter.quiz => quizzes,
    _ => null,
  };

  /// Lỗi tải trang đầu của tab đang chọn.
  Failure? get currentFailure => switch (filter) {
    SearchFilter.all => null,
    SearchFilter.course => courseFailure,
    SearchFilter.lesson => lessons.failure,
    SearchFilter.quiz => quizzes.failure,
  };

  /// Tổng theo server: bài học/quiz dùng `total`, khoá học đếm list.
  int get resultCount => switch (filter) {
    SearchFilter.all => results.length + lessons.total + quizzes.total,
    SearchFilter.course => results.length,
    SearchFilter.lesson => lessons.total,
    SearchFilter.quiz => quizzes.total,
  };

  bool get hasPartialFailure =>
      courseFailure != null ||
      lessons.failure != null ||
      quizzes.failure != null;

  SearchSuccess copyWith({
    SearchFilter? filter,
    SearchSection? lessons,
    SearchSection? quizzes,
  }) => SearchSuccess(
    query: query,
    filter: filter ?? this.filter,
    results: results,
    courseFailure: courseFailure,
    lessons: lessons ?? this.lessons,
    quizzes: quizzes ?? this.quizzes,
  );

  @override
  List<Object?> get props => [
    query,
    filter,
    results,
    courseFailure,
    lessons,
    quizzes,
  ];
}

final class SearchEmpty extends SearchState {
  const SearchEmpty({required this.query});

  final String query;

  @override
  List<Object?> get props => [query];
}

final class SearchFailure extends SearchState {
  const SearchFailure({required this.failure, required this.query});
  final Failure failure;
  final String query;
  @override
  List<Object?> get props => [failure, query];
}
