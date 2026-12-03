import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:study/core/utils/json_converters.dart';

part 'course_model.freezed.dart';
part 'course_model.g.dart';

@freezed
abstract class CourseModel with _$CourseModel {
  const factory CourseModel({
    required String id,
    String? slug,
    required String title,
    @JsonKey(name: 'short_description') String? shortDescription,
    String? description,
    @JsonKey(name: 'thumbnail_url') String? thumbnailUrl,
    @JsonKey(name: 'preview_video_url') String? previewVideoUrl,
    @JsonKey(name: 'instructor_id') String? instructorId,
    @JsonKey(name: 'instructor_name') String? instructorName,
    @JsonKey(name: 'instructor_avatar') String? instructorAvatar,
    @JsonKey(name: 'category_id') String? categoryId,
    @JsonKey(name: 'category_name') String? categoryName,
    @StringToDoubleConverter() @Default(0) double price,
    @StringToNullableDoubleConverter()
    @JsonKey(name: 'discount_price')
    double? discountPrice,
    @JsonKey(name: 'discount_expires_at') DateTime? discountExpiresAt,
    String? level,
    // `self_paced` | `cohort`; thiếu (backend cũ) → null, UI không gắn nhãn
    @JsonKey(name: 'delivery_mode') String? deliveryMode,
    String? language,
    @JsonKey(name: 'is_free') @Default(false) bool isFree,
    @JsonKey(name: 'is_published') @Default(false) bool isPublished,
    String? status,
    @StringToDoubleConverter()
    @JsonKey(name: 'average_rating')
    @Default(0)
    double averageRating,
    // Backend gửi total_reviews (courseDTO.go)
    @JsonKey(name: 'total_reviews') @Default(0) int totalRatings,
    @JsonKey(name: 'total_students') @Default(0) int totalStudents,
    @JsonKey(name: 'total_lessons') @Default(0) int totalLessons,
    @JsonKey(name: 'total_sections') @Default(0) int totalSections,
    @JsonKey(name: 'total_duration_minutes') @Default(0) int totalDurationMins,
    List<String>? requirements,
    List<String>? objectives,
    @JsonKey(name: 'target_audience') List<String>? targetAudience,
    List<TagModel>? tags,
    List<SectionModel>? sections,
    @JsonKey(name: 'is_enrolled') bool? isEnrolled,
    @JsonKey(name: 'enrollment_id') String? enrollmentId,
    @StringToNullableDoubleConverter()
    @JsonKey(name: 'enrollment_progress')
    double? enrollmentProgress,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  }) = _CourseModel;

  factory CourseModel.fromJson(Map<String, dynamic> json) =>
      _$CourseModelFromJson(json);
}

/// Hình thức học của khoá (`delivery_mode`).
enum CourseDeliveryMode { selfPaced, cohort }

extension CourseDeliveryModeX on CourseModel {
  /// null khi server không trả hoặc trả giá trị lạ.
  CourseDeliveryMode? get deliveryModeKind => switch (deliveryMode) {
    'self_paced' => CourseDeliveryMode.selfPaced,
    'cohort' => CourseDeliveryMode.cohort,
    _ => null,
  };

  bool get isCohort => deliveryModeKind == CourseDeliveryMode.cohort;
}

@freezed
abstract class SectionModel with _$SectionModel {
  const factory SectionModel({
    required String id,
    @JsonKey(name: 'course_id') String? courseId,
    required String title,
    String? description,
    @JsonKey(name: 'display_order') @Default(0) int displayOrder,
    @JsonKey(name: 'total_lessons') @Default(0) int totalLessons,
    @JsonKey(name: 'total_duration_mins') @Default(0) int totalDurationMins,
    List<LessonModel>? lessons,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  }) = _SectionModel;

  factory SectionModel.fromJson(Map<String, dynamic> json) =>
      _$SectionModelFromJson(json);
}

@freezed
abstract class LessonModel with _$LessonModel {
  const factory LessonModel({
    required String id,
    @JsonKey(name: 'section_id') String? sectionId,
    required String title,
    String? description,
    @JsonKey(name: 'display_order') @Default(0) int displayOrder,
    @JsonKey(name: 'duration_minutes') @Default(0) int durationMinutes,
    @JsonKey(name: 'is_preview') @Default(false) bool isPreview,
    @JsonKey(name: 'is_mandatory') @Default(true) bool isMandatory,
    // Server tính theo người xem (GET /courses/:id): not_enrolled | previous_incomplete
    @Default(false) bool locked,
    @JsonKey(name: 'lock_reason') String? lockReason,
    List<LessonContentModel>? contents,
    LessonProgressModel? progress,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  }) = _LessonModel;

  factory LessonModel.fromJson(Map<String, dynamic> json) =>
      _$LessonModelFromJson(json);
}

@freezed
abstract class LessonContentModel with _$LessonContentModel {
  const factory LessonContentModel({
    required String id,
    @JsonKey(name: 'lesson_id') String? lessonId,
    required String type,
    // Backend để title omitempty → null thành '' thay vì crash fromJson
    @JsonKey(readValue: _readContentTitle) required String title,
    @JsonKey(name: 'video_url') String? videoUrl,
    // URL HLS đã ký (tương đối, vd /api/hls/...); học viên chỉ nhận field này
    @JsonKey(name: 'video_hls_url') String? videoHlsUrl,
    @StringToIntConverter() @Default(0) int duration,
    @JsonKey(name: 'exercise_id') String? exerciseId,
    // Nội dung bài viết (HTML Tiptap) — chỉ có khi type = article
    @JsonKey(name: 'article_body') String? articleBody,
    @JsonKey(name: 'is_mandatory') @Default(true) bool isMandatory,
    @JsonKey(name: 'display_order') @Default(0) int displayOrder,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  }) = _LessonContentModel;

  factory LessonContentModel.fromJson(Map<String, dynamic> json) =>
      _$LessonContentModelFromJson(json);
}

@freezed
abstract class LessonProgressModel with _$LessonProgressModel {
  const factory LessonProgressModel({
    String? status,
    // GET /lessons/:id trả watched_pct (LessonProgressSummaryDTO), list cũ trả progress_percentage
    @StringToDoubleConverter()
    @JsonKey(name: 'progress_percentage', readValue: _readLessonProgressPct)
    @Default(0)
    double progressPercentage,
    @JsonKey(name: 'video_watched_seconds') @Default(0) int videoWatchedSeconds,
    // Vị trí xem dở (LessonProgressSummaryDTO) → "Xem tiếp từ mm:ss"
    @JsonKey(name: 'last_position_seconds') @Default(0) int lastPositionSeconds,
    @JsonKey(name: 'completed_at') DateTime? completedAt,
  }) = _LessonProgressModel;

  factory LessonProgressModel.fromJson(Map<String, dynamic> json) =>
      _$LessonProgressModelFromJson(json);
}

@freezed
abstract class TagModel with _$TagModel {
  const factory TagModel({
    required String id,
    required String name,
    String? slug,
    String? description,
  }) = _TagModel;

  factory TagModel.fromJson(Map<String, dynamic> json) =>
      _$TagModelFromJson(json);
}

Object? _readLessonProgressPct(Map<dynamic, dynamic> json, String key) =>
    json[key] ?? json['watched_pct'];

Object? _readContentTitle(Map<dynamic, dynamic> json, String key) =>
    json[key] ?? '';
