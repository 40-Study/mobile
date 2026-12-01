import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/bloc/search/search_event.dart';
import 'package:study/features/student/data/models/recommended_course_item.dart';

class SearchResult {
  const SearchResult({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.type,
    this.imageUrl,
  });

  final String id;
  final String title;
  final String subtitle;
  final SearchFilter type;
  final String? imageUrl;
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
  });

  final String query;
  final SearchFilter filter;
  final List<SearchResult> results;

  List<SearchResult> get filteredResults {
    if (filter == SearchFilter.all) return results;
    return results.where((r) => r.type == filter).toList();
  }

  @override
  List<Object?> get props => [query, filter, results];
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
