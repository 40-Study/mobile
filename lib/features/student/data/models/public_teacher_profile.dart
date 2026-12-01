import 'package:equatable/equatable.dart';

// Backend bật `decimal.MarshalJSONWithoutQuotes` nên decimal là số; vẫn đọc chuỗi cho chắc
double? _toDouble(Object? raw) => switch (raw) {
  num v => v.toDouble(),
  String v => double.tryParse(v),
  _ => null,
};

int _toInt(Object? raw) => switch (raw) {
  num v => v.toInt(),
  String v => int.tryParse(v) ?? 0,
  _ => 0,
};

String? _text(Object? raw) {
  final value = raw?.toString().trim();
  return value == null || value.isEmpty ? null : value;
}

/// Số liệu công khai (`PublicTeacherStatsDTO`); null khi hồ sơ bị ẩn.
class PublicTeacherStats extends Equatable {
  const PublicTeacherStats({
    required this.courseCount,
    required this.studentCount,
    required this.reviewCount,
    required this.averageRating,
  });

  final int courseCount;
  final int studentCount;
  final int reviewCount;
  final double averageRating;

  static PublicTeacherStats? tryParse(Object? raw) {
    if (raw is! Map) return null;
    return PublicTeacherStats(
      courseCount: _toInt(raw['course_count']),
      studentCount: _toInt(raw['student_count']),
      reviewCount: _toInt(raw['review_count']),
      averageRating: _toDouble(raw['average_rating']) ?? 0,
    );
  }

  @override
  List<Object?> get props => [
    courseCount,
    studentCount,
    reviewCount,
    averageRating,
  ];
}

/// Khoá đã xuất bản của giảng viên (`PublicTeacherCourseDTO`).
class PublicTeacherCourse extends Equatable {
  const PublicTeacherCourse({
    required this.id,
    required this.title,
    this.slug = '',
    this.shortDescription,
    this.thumbnailUrl,
    this.level = '',
    this.price = 0,
    this.discountPrice,
    this.isFree = false,
    this.averageRating = 0,
    this.totalReviews = 0,
    this.totalStudents = 0,
    this.totalLessons = 0,
    this.totalDurationMinutes = 0,
    this.publishedAt,
  });

  final String id;
  final String title;
  final String slug;
  final String? shortDescription;
  final String? thumbnailUrl;

  /// `beginner` | `intermediate` | `advanced` (giá trị lạ thì UI ẩn nhãn)
  final String level;
  final double price;
  final double? discountPrice;
  final bool isFree;
  final double averageRating;
  final int totalReviews;
  final int totalStudents;
  final int totalLessons;
  final int totalDurationMinutes;
  final DateTime? publishedAt;

  static PublicTeacherCourse? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id']?.toString() ?? '';
    final title = _text(raw['title']);
    if (id.isEmpty || title == null) return null;
    return PublicTeacherCourse(
      id: id,
      title: title,
      slug: raw['slug']?.toString() ?? '',
      shortDescription: _text(raw['short_description']),
      thumbnailUrl: _text(raw['thumbnail_url']),
      level: raw['level']?.toString() ?? '',
      price: _toDouble(raw['price']) ?? 0,
      discountPrice: _toDouble(raw['discount_price']),
      isFree: raw['is_free'] == true,
      averageRating: _toDouble(raw['average_rating']) ?? 0,
      totalReviews: _toInt(raw['total_reviews']),
      totalStudents: _toInt(raw['total_students']),
      totalLessons: _toInt(raw['total_lessons']),
      totalDurationMinutes: _toInt(raw['total_duration_minutes']),
      publishedAt: DateTime.tryParse(raw['published_at']?.toString() ?? ''),
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    slug,
    shortDescription,
    thumbnailUrl,
    level,
    price,
    discountPrice,
    isFree,
    averageRating,
    totalReviews,
    totalStudents,
    totalLessons,
    totalDurationMinutes,
    publishedAt,
  ];
}

/// Hồ sơ công khai giảng viên từ `GET /api/teachers/:id/public-profile`.
///
/// [profileHidden] = true: backend chỉ trả tên + khoá học, các field còn lại null/false.
class PublicTeacherProfile extends Equatable {
  const PublicTeacherProfile({
    required this.id,
    required this.userName,
    this.fullName,
    this.avatarUrl,
    this.bio,
    this.isVerified = false,
    this.joinedAt,
    this.profileHidden = false,
    this.specialization,
    this.education,
    this.experienceYears,
    this.department,
    this.stats,
    this.courses = const [],
  });

  final String id;
  final String userName;
  final String? fullName;
  final String? avatarUrl;
  final String? bio;
  final bool isVerified;
  final DateTime? joinedAt;
  final bool profileHidden;
  final String? specialization;
  final String? education;
  final int? experienceYears;
  final String? department;
  final PublicTeacherStats? stats;
  final List<PublicTeacherCourse> courses;

  /// Giống web: full_name, rỗng thì user_name
  String get displayName => fullName ?? userName;

  bool get hasIntro =>
      bio != null ||
      specialization != null ||
      education != null ||
      experienceYears != null ||
      department != null;

  static PublicTeacherProfile? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id']?.toString() ?? '';
    if (id.isEmpty) return null;
    final rawCourses = raw['courses'];
    final experience = raw['experience_years'];
    return PublicTeacherProfile(
      id: id,
      userName: raw['user_name']?.toString() ?? '',
      fullName: _text(raw['full_name']),
      avatarUrl: _text(raw['avatar_url']),
      bio: _text(raw['bio']),
      isVerified: raw['is_verified'] == true,
      joinedAt: DateTime.tryParse(raw['joined_at']?.toString() ?? ''),
      profileHidden: raw['profile_hidden'] == true,
      specialization: _text(raw['specialization']),
      education: _text(raw['education']),
      experienceYears: experience is num ? experience.toInt() : null,
      department: _text(raw['department']),
      stats: PublicTeacherStats.tryParse(raw['stats']),
      // Bỏ item hỏng để một khoá lỗi không làm mất cả danh sách
      courses: rawCourses is List
          ? rawCourses
                .map(PublicTeacherCourse.tryParse)
                .whereType<PublicTeacherCourse>()
                .toList(growable: false)
          : const [],
    );
  }

  @override
  List<Object?> get props => [
    id,
    userName,
    fullName,
    avatarUrl,
    bio,
    isVerified,
    joinedAt,
    profileHidden,
    specialization,
    education,
    experienceYears,
    department,
    stats,
    courses,
  ];
}
