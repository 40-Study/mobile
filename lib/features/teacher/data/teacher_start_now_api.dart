import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';

/// Thời lượng chọn nhanh (BE nhận 30..240, mặc định 60).
const teacherStartNowDurations = [30, 45, 60, 90, 120];
const teacherStartNowDefaultMinutes = 60;
const teacherStartNowTopicMax = 200;

/// Buổi BE trả về sau POST start-now.
class TeacherStartNowResult {
  const TeacherStartNowResult({
    required this.sessionId,
    required this.livestreamId,
    required this.alreadyRunning,
  });
  factory TeacherStartNowResult.fromJson(Map<String, dynamic> json) =>
      TeacherStartNowResult(
        sessionId: json['session_id']?.toString() ?? '',
        livestreamId: json['livestream_id']?.toString() ?? '',
        alreadyRunning: json['already_running'] == true,
      );
  final String sessionId;
  final String livestreamId;
  final bool alreadyRunning;
}

/// POST /classes/:id/sessions/start-now; gọi lặp an toàn (BE trả buổi đang chạy).
Future<TeacherStartNowResult> teacherStartClassNow(
  TeacherApi api,
  String classId, {
  required int durationMinutes,
  String topic = '',
  String? sessionId,
}) async {
  final body = <String, dynamic>{
    'duration_minutes': durationMinutes,
    if (sessionId != null) 'session_id': sessionId,
    if (topic.trim().isNotEmpty) 'topic': topic.trim(),
  };
  final result = TeacherStartNowResult.fromJson(
    teacherPayload(
      await api.post('/classes/$classId/sessions/start-now', data: body),
    ),
  );
  if (result.livestreamId.isEmpty) {
    throw FormatException(teacherL10n().teacherLiveJoinMissing);
  }
  return result;
}
