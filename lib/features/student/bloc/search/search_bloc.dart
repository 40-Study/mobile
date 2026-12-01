import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/course/data/models/enrollment_model.dart';
import 'package:study/features/student/bloc/search/search_event.dart';
import 'package:study/features/student/bloc/search/search_state.dart';
import 'package:study/features/student/data/models/recommended_course_item.dart';
import 'package:study/features/student/data/search/content_search_models.dart';
import 'package:study/features/student/data/search/content_search_repository.dart';
import 'package:study/features/student/data/search_history_storage.dart';
import 'package:study/features/student/domain/search_recommendation_engine.dart';
import 'package:study/features/student/repository/student_repository.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc(
    this._repository, {
    SearchRecommendationEngine recEngine = const SearchRecommendationEngine(),
    SearchHistoryStorage? historyStorage,
    String? userId,
    ContentSearchRepository? contentSearch,
  }) : _recEngine = recEngine,
       _contentSearch = contentSearch,
       _history = historyStorage ?? SearchHistoryStorage(),
       _userId = userId,
       super(const SearchInitial()) {
    on<SearchInitRequested>(_onInitRequested);
    on<SearchQueryChanged>(_onQueryChanged);
    on<SearchFilterChanged>(_onFilterChanged);
    on<SearchMoreRequested>(_onMoreRequested);
    on<SearchSectionRetried>(_onSectionRetried);
    on<SearchCleared>((event, emit) {
      _request++;
      emit(_initial());
    });
    on<SearchRecentRemoved>((event, emit) => _editHistory(event.query, emit));
    on<SearchRecentCleared>((event, emit) => _editHistory(null, emit));
    on<SearchQuerySubmitted>(_onQuerySubmitted);
    on<SearchSessionChanged>((event, emit) {
      _request++;
      _userId = event.userId;
      _recentSearches = [];
      _historyLoaded = false;
      _historyLoad = null;
      _cachedRecommendations = [];
      _enrolledCourseIds = null;
      emit(const SearchInitial());
      if (event.userId != null) add(const SearchInitRequested());
    });
  }

  final StudentRepository _repository;
  final SearchRecommendationEngine _recEngine;
  final SearchHistoryStorage _history;

  /// Null → chỉ tìm khoá học (bài học/quiz tắt).
  final ContentSearchRepository? _contentSearch;
  String? _userId;
  int _request = 0;
  bool _historyLoaded = false;
  Future<ApiResult<List<String>>>? _historyLoad;
  List<String> _recentSearches = [];
  List<RecommendedCourseItem> _cachedRecommendations = [];

  // Khoá đã ghi danh → quyết định mở thẳng bài hay mở chi tiết khoá
  Set<String>? _enrolledCourseIds;

  SearchInitial _initial({Failure? failure}) => SearchInitial(
    recentSearches: List.of(_recentSearches),
    recommendedCourses: List.of(_cachedRecommendations),
    failure: failure,
  );

  Future<void> _onInitRequested(
    SearchInitRequested event,
    Emitter<SearchState> emit,
  ) async {
    final request = ++_request;
    emit(
      SearchInitial(
        recentSearches: List.of(_recentSearches),
        isLoadingRecommendations: true,
      ),
    );
    final history = await (_historyLoad ??= _history.load(_userId));
    if (isClosed || request != _request) return;
    if (history.isFailure) {
      _historyLoad = null;
      emit(_initial(failure: history.errorOrNull));
      return;
    }
    if (!_historyLoaded) _recentSearches = history.valueOrNull ?? [];
    _historyLoaded = true;
    final courses = await _repository.getAllCourses();
    if (isClosed || request != _request) return;
    if (courses.isFailure) {
      _cachedRecommendations = [];
      emit(_initial(failure: courses.errorOrNull));
      return;
    }
    final enrollments = await _repository.getActiveEnrollments();
    if (isClosed || request != _request) return;
    if (enrollments.isSuccess) {
      _enrolledCourseIds = _courseIdsOf(enrollments.valueOrNull ?? []);
    }
    _cachedRecommendations = _recEngine.generateRecommendations(
      allCourses: courses.valueOrNull ?? [],
      activeEnrollments: enrollments.valueOrNull ?? [],
      recentSearches: _recentSearches,
    );
    emit(_initial(failure: history.errorOrNull));
  }

  Future<void> _onQueryChanged(
    SearchQueryChanged event,
    Emitter<SearchState> emit,
  ) async {
    final query = event.query.trim();
    final current = state;
    if (current is SearchInProgress && current.query == query) return;
    final request = ++_request;
    if (query.isEmpty) {
      emit(_initial());
      return;
    }
    final filter = state is SearchSuccess
        ? (state as SearchSuccess).filter
        : SearchFilter.all;
    emit(SearchInProgress(query: query, filter: filter));
    if (!_historyLoaded) {
      final history = await (_historyLoad ??= _history.load(_userId));
      if (isClosed || request != _request) return;
      if (history.isFailure) {
        _historyLoad = null;
        emit(SearchFailure(query: query, failure: history.errorOrNull!));
        return;
      }
      _recentSearches = history.valueOrNull ?? [];
      _historyLoaded = true;
    }
    final content = _contentSearch;
    if (content == null) {
      final result = await _repository.searchCourses(query);
      if (isClosed || request != _request) return;
      result.when(
        success: (courses) {
          final results = _courseResults(courses);
          emit(
            results.isEmpty
                ? SearchEmpty(query: query)
                : SearchSuccess(query: query, filter: filter, results: results),
          );
        },
        failure: (failure) =>
            emit(SearchFailure(query: query, failure: failure)),
      );
      return;
    }
    // Gọi song song 3 nguồn; lỗi riêng từng loại không chặn loại khác
    final coursesFuture = _repository.searchCourses(query);
    final lessonsFuture = content.searchLessons(query);
    final quizzesFuture = content.searchQuizzes(query);
    // Mỗi lượt tìm lấy lại ghi danh → vừa ghi danh xong vẫn mở thẳng bài
    _enrolledCourseIds = null;
    final enrolledFuture = _loadEnrolled();
    final courses = await coursesFuture;
    final lessons = await lessonsFuture;
    final quizzes = await quizzesFuture;
    final enrolled = await enrolledFuture;
    if (isClosed || request != _request) return;
    final courseResults = _courseResults(courses.valueOrNull ?? const []);
    final lessonSection = _section(
      lessons,
      (hit) => _lessonResult(hit, enrolled),
    );
    final quizSection = _section(quizzes, (hit) => _quizResult(hit, enrolled));
    if (courseResults.isEmpty &&
        lessonSection.items.isEmpty &&
        quizSection.items.isEmpty) {
      final failure =
          courses.errorOrNull ?? lessons.errorOrNull ?? quizzes.errorOrNull;
      emit(
        failure != null
            ? SearchFailure(query: query, failure: failure)
            : SearchEmpty(query: query),
      );
      return;
    }
    emit(
      SearchSuccess(
        query: query,
        filter: filter,
        results: courseResults,
        courseFailure: courses.errorOrNull,
        lessons: lessonSection,
        quizzes: quizSection,
      ),
    );
  }

  Future<void> _onMoreRequested(
    SearchMoreRequested event,
    Emitter<SearchState> emit,
  ) async {
    final current = state;
    if (current is! SearchSuccess) return;
    final section = _sectionOf(current, event.filter);
    // Prevent duplicate request
    if (section == null || section.isLoadingMore || !section.hasMore) return;
    await _fetchPage(event.filter, section.page + 1, emit);
  }

  Future<void> _onSectionRetried(
    SearchSectionRetried event,
    Emitter<SearchState> emit,
  ) async {
    final current = state;
    if (current is! SearchSuccess) return;
    final section = _sectionOf(current, event.filter);
    if (section == null || section.isLoadingMore || section.failure == null) {
      return;
    }
    await _fetchPage(event.filter, 1, emit);
  }

  Future<void> _fetchPage(
    SearchFilter filter,
    int page,
    Emitter<SearchState> emit,
  ) async {
    final content = _contentSearch;
    final start = state;
    if (content == null || start is! SearchSuccess) return;
    final request = _request;
    final query = start.query;
    _emitSection(
      emit,
      filter,
      (s) => s.copyWith(
        isLoadingMore: true,
        loadMoreFailure: () => null,
        failure: page == 1 ? () => null : null,
      ),
    );
    final enrolled = await _loadEnrolled();
    if (isClosed || request != _request) return;
    final result = filter == SearchFilter.lesson
        ? (await content.searchLessons(
            query,
            page: page,
          )).map((p) => _mapPage(p, (hit) => _lessonResult(hit, enrolled)))
        : (await content.searchQuizzes(
            query,
            page: page,
          )).map((p) => _mapPage(p, (hit) => _quizResult(hit, enrolled)));
    // Query đổi / đã xoá trong lúc chờ → bỏ response cũ
    if (isClosed || request != _request || state is! SearchSuccess) return;
    result.when(
      success: (data) => _emitSection(emit, filter, (s) {
        final base = page == 1 ? const <SearchResult>[] : s.items;
        final seen = base.map((r) => r.id).toSet();
        final merged = [...base, ...data.items.where((r) => seen.add(r.id))];
        return SearchSection(
          items: List.unmodifiable(merged),
          // Trang rỗng → coi như hết, tránh gọi vô hạn
          total: data.items.isEmpty ? merged.length : data.total,
          page: page,
        );
      }),
      failure: (failure) => _emitSection(
        emit,
        filter,
        (s) => page == 1
            ? s.copyWith(isLoadingMore: false, failure: () => failure)
            : s.copyWith(isLoadingMore: false, loadMoreFailure: () => failure),
      ),
    );
  }

  void _emitSection(
    Emitter<SearchState> emit,
    SearchFilter filter,
    SearchSection Function(SearchSection) update,
  ) {
    final current = state;
    if (current is! SearchSuccess) return;
    emit(
      filter == SearchFilter.lesson
          ? current.copyWith(lessons: update(current.lessons))
          : current.copyWith(quizzes: update(current.quizzes)),
    );
  }

  static SearchSection? _sectionOf(SearchSuccess s, SearchFilter filter) =>
      switch (filter) {
        SearchFilter.lesson => s.lessons,
        SearchFilter.quiz => s.quizzes,
        _ => null,
      };

  Future<Set<String>> _loadEnrolled() async {
    final cached = _enrolledCourseIds;
    if (cached != null) return cached;
    if (_userId == null) return const {};
    final result = await _repository.getActiveEnrollments();
    // Lỗi → coi như chưa ghi danh (mở chi tiết khoá), không cache để thử lại
    if (result.isFailure) return const {};
    return _enrolledCourseIds = _courseIdsOf(result.valueOrNull ?? []);
  }

  // Ghi danh còn quyền vào bài: active hoặc đã hoàn thành
  static const _accessStatuses = {'active', 'completed'};

  static Set<String> _courseIdsOf(List<EnrollmentModel> enrollments) => {
    for (final e in enrollments)
      if (e.status == null || _accessStatuses.contains(e.status))
        if ((e.courseId ?? e.course?.id) case final id? when id.isNotEmpty) id,
  };

  static List<SearchResult> _courseResults(List<CourseModel> courses) => courses
      .map(
        (course) => SearchResult(
          id: course.id,
          title: course.title,
          subtitle: course.categoryName ?? '',
          type: SearchFilter.course,
          imageUrl: course.thumbnailUrl,
          courseId: course.id,
        ),
      )
      .toList();

  static SearchResult _lessonResult(LessonSearchHit hit, Set<String> enrolled) {
    final section = hit.sectionTitle;
    return SearchResult(
      id: hit.lessonId,
      title: hit.title,
      subtitle: section == null
          ? hit.course.title
          : '${hit.course.title} · $section',
      type: SearchFilter.lesson,
      imageUrl: hit.course.thumbnailUrl,
      courseId: hit.course.id,
      lessonId: hit.lessonId,
      canOpenLesson: hit.isPreview || enrolled.contains(hit.course.id),
    );
  }

  // Quiz không có is_preview → chỉ mở bài khi đã ghi danh
  static SearchResult _quizResult(QuizSearchHit hit, Set<String> enrolled) =>
      SearchResult(
        id: hit.quizId,
        title: hit.title,
        subtitle: hit.course.title,
        type: SearchFilter.quiz,
        imageUrl: hit.course.thumbnailUrl,
        courseId: hit.course.id,
        lessonId: hit.lessonId,
        canOpenLesson: hit.lessonId != null && enrolled.contains(hit.course.id),
      );

  static SearchHitPage<SearchResult> _mapPage<T>(
    SearchHitPage<T> page,
    SearchResult Function(T) map,
  ) => SearchHitPage<SearchResult>(
    items: page.items.map(map).toList(growable: false),
    total: page.total,
    page: page.page,
    pageSize: page.pageSize,
  );

  static SearchSection _section<T>(
    ApiResult<SearchHitPage<T>> result,
    SearchResult Function(T) map,
  ) => result.when(
    success: (page) => SearchSection(
      items: page.items.map(map).toList(growable: false),
      total: page.total,
      page: 1,
    ),
    failure: (failure) => SearchSection(failure: failure),
  );

  // Lưu lịch sử chỉ khi chốt từ khoá, không lưu từng phím gõ
  Future<void> _onQuerySubmitted(
    SearchQuerySubmitted event,
    Emitter<SearchState> emit,
  ) async {
    final query = event.query.trim();
    if (query.length < 2) return;
    if (!_historyLoaded) {
      final history = await (_historyLoad ??= _history.load(_userId));
      if (isClosed) return;
      if (history.isFailure) {
        _historyLoad = null;
        return;
      }
      _recentSearches = history.valueOrNull ?? [];
      _historyLoaded = true;
    }
    _recentSearches = [
      query,
      ..._recentSearches.where((s) => s.toLowerCase() != query.toLowerCase()),
    ].take(SearchHistoryStorage.maxItems).toList();
    final saved = await _history.save(_userId, _recentSearches);
    if (isClosed || saved.isSuccess) return;
    final current = state;
    // Lỗi lưu không chặn kết quả tìm kiếm; chỉ báo ở màn trống
    if (current is SearchInitial) emit(_initial(failure: saved.errorOrNull));
  }

  void _onFilterChanged(SearchFilterChanged event, Emitter<SearchState> emit) {
    final current = state;
    if (current is SearchSuccess) emit(current.copyWith(filter: event.filter));
  }

  Future<void> _editHistory(String? query, Emitter<SearchState> emit) async {
    if (query == null && _recentSearches.isEmpty) return;
    if (query != null && !_recentSearches.contains(query)) return;
    final request = ++_request;
    final next = query == null
        ? <String>[]
        : _recentSearches.where((s) => s != query).toList();
    _recentSearches = next;
    emit(_initial());
    final saved = await _history.save(_userId, next);
    if (isClosed || request != _request) return;
    if (saved.isFailure) emit(_initial(failure: saved.errorOrNull));
  }

  @override
  Future<void> close() async {
    _request++;
    return super.close();
  }
}
