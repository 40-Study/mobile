import 'package:equatable/equatable.dart';

/// Tóm tắt khóa trong wishlist (backend `CartCourseInfoDTO`), decimal có thể là string.
class WishlistCourseModel extends Equatable {
  const WishlistCourseModel({
    required this.id,
    required this.title,
    this.slug,
    this.thumbnailUrl,
    this.price,
    this.discountPrice,
    this.instructorName,
    this.totalLessons,
  });

  factory WishlistCourseModel.fromJson(Map<String, dynamic> json) {
    return WishlistCourseModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      slug: _str(json['slug']),
      thumbnailUrl: _str(json['thumbnail_url']),
      price: _num(json['price']),
      discountPrice: _num(json['discount_price']),
      instructorName: _str(json['instructor_name']),
      totalLessons: _num(json['total_lessons'])?.toInt(),
    );
  }

  final String id;
  final String title;
  final String? slug;
  final String? thumbnailUrl;
  final num? price;
  final num? discountPrice;
  final String? instructorName;
  final int? totalLessons;

  @override
  List<Object?> get props => [
    id,
    title,
    slug,
    thumbnailUrl,
    price,
    discountPrice,
    instructorName,
    totalLessons,
  ];
}

/// Một item `GET /api/wishlist`, `courseId` là id dùng để mở CourseDetail.
class WishlistItemModel extends Equatable {
  const WishlistItemModel({
    required this.id,
    required this.courseId,
    this.createdAt,
    this.course,
  });

  factory WishlistItemModel.fromJson(Map<String, dynamic> json) {
    final course = json['course'];
    return WishlistItemModel(
      id: json['id']?.toString() ?? '',
      courseId: json['course_id']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
      course: course is Map<String, dynamic>
          ? WishlistCourseModel.fromJson(course)
          : null,
    );
  }

  final String id;
  final String courseId;
  final DateTime? createdAt;
  final WishlistCourseModel? course;

  String get title => course?.title ?? '';

  @override
  List<Object?> get props => [id, courseId, createdAt, course];
}

String? _str(Object? v) => v is String && v.isNotEmpty ? v : null;

num? _num(Object? v) {
  if (v is num) return v;
  if (v is String) return num.tryParse(v);
  return null;
}
