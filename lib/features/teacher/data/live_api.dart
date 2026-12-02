import 'package:dio/dio.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/l10n/app_localizations.dart';

/// Một bản ghi của buổi live (GET /livestream/:id/recordings).
class TeacherLiveRecording {
  TeacherLiveRecording(this.json);
  final Map<String, dynamic> json;
  String get id => '${json['id'] ?? ''}';

  /// starting | active | stopping | completed | failed
  String get status => '${json['status'] ?? ''}';
  DateTime? get startedAt => DateTime.tryParse('${json['started_at']}');
  DateTime? get endedAt => DateTime.tryParse('${json['ended_at']}');
  int? get durationSeconds => (json['duration_seconds'] as num?)?.toInt();
  String? get playbackUrl {
    final url = json['playback_url'];
    return url is String && url.isNotEmpty ? url : null;
  }

  /// hosted = file MinIO (link ký sẵn), external = link nền tảng khác
  bool get external => json['source'] == 'external';
  int? get part => (json['part'] as num?)?.toInt();

  // Bản ghi đang mở theo BE (RecordingStatus.IsOpen)
  bool get open => const ['starting', 'active', 'stopping'].contains(status);
  bool get playable => status == 'completed' && playbackUrl != null;
}

class TeacherLiveRecordings {
  TeacherLiveRecordings(this.items, {required this.canManage});
  final List<TeacherLiveRecording> items;
  final bool canManage;

  /// Bản ghi đang chạy (nếu có) để hiện "Đang ghi hình".
  TeacherLiveRecording? get active {
    for (final r in items) {
      if (r.open) return r;
    }
    return null;
  }
}

Future<TeacherLiveRecordings> teacherLiveRecordings(
  TeacherApi api,
  String sessionId,
) async {
  final raw = await api.get('/livestream/$sessionId/recordings');
  final rows = teacherList(raw).map(TeacherLiveRecording.new).toList();
  return TeacherLiveRecordings(
    rows,
    canManage: raw is Map && raw['can_manage'] == true,
  );
}

/// POST /livestream/:id/recording/start|stop — chỉ host/GV lớp/GV khoá.
Future<void> teacherLiveRecordingToggle(
  TeacherApi api,
  String sessionId, {
  required bool start,
}) => api.post('/livestream/$sessionId/recording/${start ? 'start' : 'stop'}');

/// Thống kê buổi live: peak/total viewers, tin nhắn, thời gian xem TB.
class TeacherLiveAnalytics {
  TeacherLiveAnalytics(this.json);
  final Map<String, dynamic> json;
  int get peakViewers => (json['peak_viewers'] as num?)?.toInt() ?? 0;
  int get totalViewers => (json['total_viewers'] as num?)?.toInt() ?? 0;
  int get totalMessages => (json['total_messages'] as num?)?.toInt() ?? 0;
  int get avgWatchSeconds =>
      (json['avg_watch_time_secs'] as num?)?.toInt() ?? 0;
}

Future<TeacherLiveAnalytics> teacherLiveAnalytics(
  TeacherApi api,
  String sessionId,
) async => TeacherLiveAnalytics(
  teacherMap(await api.get('/analytics/livestream/$sessionId')),
);

/// Thời lượng dạng H:MM:SS hoặc MM:SS.
String teacherLiveDuration(int seconds) {
  final s = seconds < 0 ? 0 : seconds;
  final h = s ~/ 3600, m = (s % 3600) ~/ 60, sec = s % 60;
  String two(int v) => v.toString().padLeft(2, '0');
  return h > 0 ? '$h:${two(m)}:${two(sec)}' : '${two(m)}:${two(sec)}';
}

/// Lỗi ghi hình: BE trả 503 RECORDING_UNAVAILABLE khi chưa cấu hình egress.
String teacherLiveRecordingError(Object error, AppLocalizations l10n) {
  if (error is DioException) {
    final body = error.response?.data;
    final code = body is Map ? body['code'] ?? body['error'] : null;
    if (code == 'RECORDING_UNAVAILABLE') return l10n.teacherLiveRecUnavailable;
    if (code == 'RECORDING_ACTIVE') return l10n.teacherLiveRecAlreadyOn;
  }
  return teacherErrorMessage(error, l10n: l10n);
}
