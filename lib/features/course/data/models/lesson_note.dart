import 'package:freezed_annotation/freezed_annotation.dart';

part 'lesson_note.freezed.dart';
part 'lesson_note.g.dart';

/// Giới hạn `content` theo backend `CreateNoteDTO` (max=2000).
const kLessonNoteMaxLength = 2000;

/// Backend (go validator) đếm theo rune, không theo UTF-16.
int lessonNoteLength(String content) => content.trim().runes.length;

bool isLessonNoteTooLong(String content) =>
    lessonNoteLength(content) > kLessonNoteMaxLength;

@freezed
abstract class LessonNote with _$LessonNote {
  const factory LessonNote({
    required String id,
    @JsonKey(name: 'lesson_id') String? lessonId,
    @JsonKey(name: 'lesson_title') String? lessonTitle,
    @JsonKey(name: 'section_id') String? sectionId,
    @JsonKey(name: 'section_title') String? sectionTitle,
    @JsonKey(name: 'course_id') String? courseId,
    @JsonKey(name: 'timestamp_seconds') @Default(0) int timestampSeconds,
    @Default('') String content,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  }) = _LessonNote;

  factory LessonNote.fromJson(Map<String, dynamic> json) =>
      _$LessonNoteFromJson(json);
}
