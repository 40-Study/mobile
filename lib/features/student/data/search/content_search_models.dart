import 'package:equatable/equatable.dart';

/// Giới hạn `keyword` của `/api/search/*` (backend 1..100 ký tự sau trim).
const searchKeywordMaxLength = 100;

/// Số dòng mỗi trang (backend 1..50, mặc định 20).
const contentSearchPageSize = 20;

int _toInt(Object? raw) => switch (raw) {
  num v => v.toInt(),
  String v => int.tryParse(v) ?? 0,
  _ => 0,
};

String? _text(Object? raw) {
  if (raw is! String) return null;
  final value = raw.trim();
  return value.isEmpty ? null : value;
}

/// Khoá chứa bài/quiz (`course{id, slug, title, thumbnail_url?}`).
class SearchCourseRef extends Equatable {
  const SearchCourseRef({
    required this.id,
    this.slug = '',
    this.title = '',
    this.thumbnailUrl,
  });

  final String id;
  final String slug;
  final String title;
  final String? thumbnailUrl;

  static SearchCourseRef? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = _text(raw['id']);
    if (id == null) return null;
    return SearchCourseRef(
      id: id,
      slug: _text(raw['slug']) ?? '',
      title: _text(raw['title']) ?? '',
      thumbnailUrl: _text(raw['thumbnail_url']),
    );
  }

  @override
  List<Object?> get props => [id, slug, title, thumbnailUrl];
}

/// Một dòng `/api/search/lessons`.
class LessonSearchHit extends Equatable {
  const LessonSearchHit({
    required this.lessonId,
    required this.title,
    required this.course,
    this.snippet,
    this.isPreview = false,
    this.sectionId,
    this.sectionTitle,
  });

  final String lessonId;
  final String title;
  final String? snippet;
  final bool isPreview;
  final String? sectionId;
  final String? sectionTitle;
  final SearchCourseRef course;

  /// Thiếu id bài/khoá thì không mở được → bỏ dòng.
  static LessonSearchHit? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = _text(raw['lesson_id']);
    final course = SearchCourseRef.tryParse(raw['course']);
    if (id == null || course == null) return null;
    return LessonSearchHit(
      lessonId: id,
      title: _text(raw['title']) ?? '',
      snippet: _text(raw['snippet']),
      isPreview: raw['is_preview'] == true,
      sectionId: _text(raw['section_id']),
      sectionTitle: _text(raw['section_title']),
      course: course,
    );
  }

  @override
  List<Object?> get props => [
    lessonId,
    title,
    snippet,
    isPreview,
    sectionId,
    sectionTitle,
    course,
  ];
}

/// Một dòng `/api/search/quizzes`; [lessonId] null khi quiz gắn thẳng khoá.
class QuizSearchHit extends Equatable {
  const QuizSearchHit({
    required this.quizId,
    required this.title,
    required this.course,
    this.snippet,
    this.lessonId,
  });

  final String quizId;
  final String title;
  final String? snippet;
  final String? lessonId;
  final SearchCourseRef course;

  static QuizSearchHit? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = _text(raw['quiz_id']);
    final course = SearchCourseRef.tryParse(raw['course']);
    if (id == null || course == null) return null;
    return QuizSearchHit(
      quizId: id,
      title: _text(raw['title']) ?? '',
      snippet: _text(raw['snippet']),
      lessonId: _text(raw['lesson_id']),
      course: course,
    );
  }

  @override
  List<Object?> get props => [quizId, title, snippet, lessonId, course];
}

/// Một trang `{data, total, page, page_size}`.
class SearchHitPage<T> extends Equatable {
  const SearchHitPage({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  final List<T> items;
  final int total;
  final int page;
  final int pageSize;

  static SearchHitPage<T>? tryParse<T>(
    Object? raw,
    T? Function(Object?) parseItem,
  ) {
    if (raw is! Map) return null;
    final rows = raw['data'];
    // `data` null khi rỗng (Go nil slice) → list rỗng
    if (rows != null && rows is! List) return null;
    final items = rows is List
        ? rows.map(parseItem).whereType<T>().toList()
        : <T>[];
    return SearchHitPage<T>(
      items: List.unmodifiable(items),
      total: _toInt(raw['total']),
      page: _toInt(raw['page']),
      pageSize: _toInt(raw['page_size']),
    );
  }

  @override
  List<Object?> get props => [items, total, page, pageSize];
}
