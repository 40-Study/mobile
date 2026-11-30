import 'package:equatable/equatable.dart';

String? profileText(Object? value) =>
    value is String && value.trim().isNotEmpty ? value.trim() : null;

DateTime? profileDate(Object? value) {
  final date = value is String ? DateTime.tryParse(value) : null;
  return date != null && date.year > 1 ? date : null;
}

int? _count(Object? value) => value is int && value >= 0 ? value : null;

class PublicProfileStats extends Equatable {
  const PublicProfileStats({
    this.level,
    this.points,
    this.streak,
    this.courses,
  });

  factory PublicProfileStats.fromJson(Map<String, dynamic> json) =>
      PublicProfileStats(
        level: _count(json['level']),
        points: _count(json['total_points']),
        streak: _count(json['current_streak']),
        courses: _count(json['courses_completed']),
      );

  final int? level;
  final int? points;
  final int? streak;
  final int? courses;

  @override
  List<Object?> get props => [level, points, streak, courses];
}

class PublicProfileEntry extends Equatable {
  const PublicProfileEntry(this.id, this.title, this.date);

  static PublicProfileEntry? tryParse(Object? value, {required bool course}) {
    if (value is! Map<String, dynamic>) return null;
    final id = profileText(value['id']);
    final title = profileText(value[course ? 'title' : 'name']);
    if (id == null || title == null) return null;
    return PublicProfileEntry(
      id,
      title,
      profileDate(value[course ? 'completed_at' : 'earned_at']),
    );
  }

  final String id;
  final String title;
  final DateTime? date;

  @override
  List<Object?> get props => [id, title, date];

  @override
  bool get stringify => false;
}

class PublicProfileActivity extends Equatable {
  const PublicProfileActivity(this.date, this.count);

  static PublicProfileActivity? tryParse(Object? value) {
    if (value is! Map<String, dynamic>) return null;
    final date = profileDate(value['date']);
    final count = _count(value['count']);
    return date == null || count == null
        ? null
        : PublicProfileActivity(date, count);
  }

  final DateTime date;
  final int count;

  @override
  List<Object?> get props => [date, count];
}

List<T> _items<T>(Object? value, T? Function(Object?) parse) =>
    List<T>.unmodifiable(
      value is List ? value.map(parse).whereType<T>() : <T>[],
    );

class StudentPublicProfile extends Equatable {
  const StudentPublicProfile({
    required this.userId,
    required this.name,
    required this.isPrivate,
    this.joinedAt,
    this.stats,
    this.achievements = const [],
    this.courses = const [],
    this.activity = const [],
  });

  static StudentPublicProfile? tryParse(Object? value) {
    if (value is! Map<String, dynamic>) return null;
    final id = profileText(value['user_id']);
    final name =
        profileText(value['full_name']) ?? profileText(value['user_name']);
    if (id == null || name == null || value['is_private'] is! bool) return null;
    final private = value['is_private'] as bool;
    // Privacy gate: bỏ dữ liệu thừa ngay ở model.
    if (private) {
      return StudentPublicProfile(userId: id, name: name, isPrivate: true);
    }
    final stats = value['stats'];
    return StudentPublicProfile(
      userId: id,
      name: name,
      isPrivate: false,
      joinedAt: profileDate(value['joined_at']),
      stats: stats is Map<String, dynamic>
          ? PublicProfileStats.fromJson(stats)
          : null,
      achievements: _items(
        value['featured_achievements'],
        (item) => PublicProfileEntry.tryParse(item, course: false),
      ),
      courses: _items(
        value['completed_courses'],
        (item) => PublicProfileEntry.tryParse(item, course: true),
      ),
      activity: _items(value['activity'], PublicProfileActivity.tryParse),
    );
  }

  final String userId;
  final String name;
  final bool isPrivate;
  final DateTime? joinedAt;
  final PublicProfileStats? stats;
  final List<PublicProfileEntry> achievements;
  final List<PublicProfileEntry> courses;
  final List<PublicProfileActivity> activity;

  @override
  List<Object?> get props => [
    userId,
    name,
    isPrivate,
    joinedAt,
    stats,
    List.of(achievements),
    List.of(courses),
    List.of(activity),
  ];

  @override
  bool get stringify => false;
}

class CertificateVerification extends Equatable {
  const CertificateVerification({
    required this.valid,
    this.revoked = false,
    this.number,
    this.name,
    this.course,
    this.issuedAt,
  });

  static CertificateVerification? tryParse(Object? value) {
    if (value is! Map<String, dynamic> || value['valid'] is! bool) return null;
    if (value['revoked'] != null && value['revoked'] is! bool) return null;
    final revoked = value['revoked'] == true;
    final valid = value['valid'] == true && !revoked;
    return CertificateVerification(
      valid: valid,
      revoked: revoked,
      number: profileText(value['certificate_number']),
      name: valid ? profileText(value['user_name']) : null,
      course: valid ? profileText(value['course_name']) : null,
      issuedAt: valid ? profileDate(value['issued_at']) : null,
    );
  }

  final bool valid;
  final bool revoked;
  final String? number;
  final String? name;
  final String? course;
  final DateTime? issuedAt;

  @override
  List<Object?> get props => [valid, revoked, number, name, course, issuedAt];

  @override
  bool get stringify => false;
}
