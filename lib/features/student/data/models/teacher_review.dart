import 'package:equatable/equatable.dart';

/// UUID rỗng backend dùng cho tác giả ẩn danh → không có hồ sơ để mở.
const anonymousAuthorId = '00000000-0000-0000-0000-000000000000';

String? _text(Object? raw) {
  if (raw is! String) return null;
  final value = raw.trim();
  return value.isEmpty ? null : value;
}

int _toInt(Object? raw) => switch (raw) {
  num v => v.toInt(),
  String v => int.tryParse(v) ?? 0,
  _ => 0,
};

double _toDouble(Object? raw) => switch (raw) {
  num v => v.toDouble(),
  String v => double.tryParse(v) ?? 0,
  _ => 0,
};

/// Một đánh giá ở `GET /api/teachers/:id/reviews` (review khoá + `course`).
class TeacherReview extends Equatable {
  const TeacherReview({
    required this.id,
    required this.rating,
    this.userId = '',
    this.userName,
    this.avatarUrl,
    this.comment,
    this.helpfulCount = 0,
    this.createdAt,
    this.courseId = '',
    this.courseTitle = '',
    this.courseSlug = '',
  });

  final String id;

  /// Rỗng khi tác giả ẩn danh.
  final String userId;
  final String? userName;
  final String? avatarUrl;
  final int rating;
  final String? comment;
  final int helpfulCount;
  final DateTime? createdAt;
  final String courseId;
  final String courseTitle;
  final String courseSlug;

  bool get isAnonymous => userId.isEmpty;

  static TeacherReview? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = _text(raw['id']);
    if (id == null) return null;
    final rawUser = _text(raw['user_id']);
    final anonymous = rawUser == null || rawUser == anonymousAuthorId;
    final course = raw['course'];
    final rating = _toInt(raw['rating']);
    return TeacherReview(
      id: id,
      rating: rating.clamp(0, 5),
      userId: anonymous ? '' : rawUser,
      userName: _text(raw['user_name']),
      // Ẩn danh không bao giờ có avatar
      avatarUrl: anonymous ? null : _text(raw['avatar_url']),
      comment: _text(raw['comment']),
      helpfulCount: _toInt(raw['helpful_count']),
      createdAt: raw['created_at'] is String
          ? DateTime.tryParse(raw['created_at'] as String)?.toLocal()
          : null,
      courseId:
          (course is Map ? _text(course['id']) : null) ??
          _text(raw['course_id']) ??
          '',
      courseTitle: course is Map ? _text(course['title']) ?? '' : '',
      courseSlug: course is Map ? _text(course['slug']) ?? '' : '',
    );
  }

  @override
  List<Object?> get props => [
    id,
    userId,
    userName,
    avatarUrl,
    rating,
    comment,
    helpfulCount,
    createdAt,
    courseId,
    courseTitle,
    courseSlug,
  ];
}

/// Một trang đánh giá theo giảng viên.
class TeacherReviewPage extends Equatable {
  const TeacherReviewPage({
    required this.reviews,
    required this.total,
    required this.page,
    required this.pageSize,
    required this.averageRating,
  });

  final List<TeacherReview> reviews;
  final int total;
  final int page;
  final int pageSize;
  final double averageRating;

  static TeacherReviewPage? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final rows = raw['data'];
    if (rows != null && rows is! List) return null;
    final reviews = rows is List
        ? rows.map(TeacherReview.tryParse).whereType<TeacherReview>()
        : const <TeacherReview>[];
    return TeacherReviewPage(
      reviews: List.unmodifiable(reviews),
      total: _toInt(raw['total']),
      page: _toInt(raw['page']),
      pageSize: _toInt(raw['page_size']),
      averageRating: _toDouble(raw['average_rating']),
    );
  }

  @override
  List<Object?> get props => [reviews, total, page, pageSize, averageRating];
}
