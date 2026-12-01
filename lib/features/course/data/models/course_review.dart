import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/features/course/data/models/review_model.dart';

/// Một trang `GET /courses/:id/reviews` (`ReviewListDTO`) kèm thống kê sao.
@immutable
class CourseReviewPage extends Equatable {
  const CourseReviewPage({
    this.reviews = const [],
    this.total = 0,
    this.page = 1,
    this.pageSize = 10,
    this.averageRating = 0,
    this.ratingCounts = const {},
  });

  factory CourseReviewPage.fromJson(Map<String, dynamic> json) {
    final rawCounts = json['rating_counts'];
    final counts = <int, int>{};
    if (rawCounts is Map) {
      // Key JSON là string ("5"), value là số
      for (final entry in rawCounts.entries) {
        final star = int.tryParse('${entry.key}');
        final value = entry.value;
        if (star != null && value is num) counts[star] = value.toInt();
      }
    }
    final items = json['data'];
    return CourseReviewPage(
      reviews: items is List
          ? items
                .whereType<Map<String, dynamic>>()
                .map(ReviewModel.fromJson)
                .toList(growable: false)
          : const [],
      total: (json['total'] as num?)?.toInt() ?? 0,
      page: (json['page'] as num?)?.toInt() ?? 1,
      pageSize: (json['page_size'] as num?)?.toInt() ?? 10,
      averageRating: (json['average_rating'] as num?)?.toDouble() ?? 0,
      ratingCounts: Map.unmodifiable(counts),
    );
  }

  final List<ReviewModel> reviews;
  final int total;
  final int page;
  final int pageSize;
  final double averageRating;

  /// Số review theo mức sao 1-5 (không phải %).
  final Map<int, int> ratingCounts;

  @override
  List<Object?> get props => [
    List.of(reviews),
    total,
    page,
    pageSize,
    averageRating,
    Map.of(ratingCounts),
  ];
}
