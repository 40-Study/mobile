import 'package:freezed_annotation/freezed_annotation.dart';

part 'teacher_contest_input.freezed.dart';

/// Input tạo/sửa cuộc thi — POST /contests | PUT /contests/:id.
/// [initial]: bản cuộc thi đang sửa (null khi tạo) để giữ các trường mobile
/// không sửa (banner, khoá học, chứng chỉ, giải thưởng) vì BE ghi đè cả
/// trường rỗng.
@freezed
abstract class TeacherContestInput with _$TeacherContestInput {
  const TeacherContestInput._();

  const factory TeacherContestInput({
    required String title,
    required String description,
    required String quizId,
    required DateTime start,
    required DateTime end,
    required int durationMinutes,
    required int maxParticipants,
    required bool isPublic,
    Map<String, dynamic>? initial,
  }) = _TeacherContestInput;

  /// Id cuộc thi đang sửa; null = tạo mới.
  String? get contestId => initial == null ? null : '${initial!['id']}';

  /// Payload BE (viết tay, không fromJson).
  Map<String, dynamic> toMap() {
    final old = initial;
    return {
      'title': title.trim(),
      'description': description.trim(),
      'quiz_id': quizId,
      'start_time': start.toUtc().toIso8601String(),
      'end_time': end.toUtc().toIso8601String(),
      'duration_minutes': durationMinutes,
      'max_participants': maxParticipants,
      'is_public': isPublic,
      // Giữ banner cũ: backend update ghi đè cả field rỗng
      if ('${old?['banner_url'] ?? ''}'.isNotEmpty)
        'banner_url': old!['banner_url'],
      if (old?['course_id'] != null) 'course_id': old!['course_id'],
      if (old?['certificate_min_percentage'] != null)
        'certificate_min_percentage': old!['certificate_min_percentage'],
      if (old?['prizes'] != null)
        'prizes': (old!['prizes'] as List)
            .map(
              (p) => {
                'rank_from': p['rank_from'],
                'rank_to': p['rank_to'],
                'grant_certificate': p['grant_certificate'],
                'voucher_id': p['voucher']?['id'],
              },
            )
            .toList(),
    };
  }
}
