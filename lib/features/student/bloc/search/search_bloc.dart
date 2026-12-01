import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/search/search_event.dart';
import 'package:study/features/student/bloc/search/search_state.dart';
import 'package:study/features/student/data/models/recommended_course_item.dart';
import 'package:study/features/student/data/search_history_storage.dart';
import 'package:study/features/student/domain/search_recommendation_engine.dart';
import 'package:study/features/student/repository/student_repository.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc(
    this._repository, {
    SearchRecommendationEngine recEngine = const SearchRecommendationEngine(),
    SearchHistoryStorage? historyStorage,
    String? userId,
  }) : _recEngine = recEngine,
       _history = historyStorage ?? SearchHistoryStorage(),
       _userId = userId,
       super(const SearchInitial()) {
    on<SearchInitRequested>(_onInitRequested);
    on<SearchQueryChanged>(_onQueryChanged);
    on<SearchFilterChanged>(_onFilterChanged);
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
      emit(const SearchInitial());
      if (event.userId != null) add(const SearchInitRequested());
    });
  }

  final StudentRepository _repository;
  final SearchRecommendationEngine _recEngine;
  final SearchHistoryStorage _history;
  String? _userId;
  int _request = 0;
  bool _historyLoaded = false;
  Future<ApiResult<List<String>>>? _historyLoad;
  List<String> _recentSearches = [];
  List<RecommendedCourseItem> _cachedRecommendations = [];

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
    final result = await _repository.searchCourses(query);
    if (isClosed || request != _request) return;
    result.when(
      success: (courses) {
        final results = courses
            .map(
              (course) => SearchResult(
                id: course.id,
                title: course.title,
                subtitle: course.categoryName ?? '',
                type: SearchFilter.course,
                imageUrl: course.thumbnailUrl,
              ),
            )
            .toList();
        emit(
          results.isEmpty
              ? SearchEmpty(query: query)
              : SearchSuccess(query: query, filter: filter, results: results),
        );
      },
      failure: (failure) => emit(SearchFailure(query: query, failure: failure)),
    );
  }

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
    if (current is SearchSuccess) {
      emit(
        SearchSuccess(
          query: current.query,
          filter: event.filter,
          results: current.results,
        ),
      );
    }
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
