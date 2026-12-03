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

  /// none | pending | done | failed (sao link ngoài về kho).
  String get importStatus => '${json['import_status'] ?? 'none'}';
  String? get importError {
    final value = json['import_error'];
    return value is String && value.isNotEmpty ? value : null;
  }

  /// Bản ghi thêm bằng link (kể cả đã nhập kho → source thành hosted).
  bool get addedByLink => external || importStatus != 'none';

  /// BE chỉ nhập được link ngoài chưa có file; đang nhập thì không gửi lại.
  bool get canImport =>
      external && (importStatus == 'none' || importStatus == 'failed');

  /// BE chỉ xoá bản ghi link ngoài và không xoá khi đang nhập.
  bool get canDelete => addedByLink && importStatus != 'pending';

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

/// POST /livestream/:id/recordings/external — buổi đã kết thúc, link http(s).
Future<void> teacherAddExternalRecording(
  TeacherApi api,
  String sessionId, {
  required String url,
  int? part,
}) => api.post(
  '/livestream/$sessionId/recordings/external',
  data: {'url': url.trim(), 'part': ?part},
);

/// Trả import_status (pending = đang sao ở nền, done = đã có sẵn).
Future<String> teacherImportRecording(
  TeacherApi api,
  String sessionId,
  String recordingId,
) async {
  final raw = await api.post(
    '/livestream/$sessionId/recordings/$recordingId/import',
  );
  return '${teacherMap(raw)['import_status'] ?? 'pending'}';
}

Future<void> teacherDeleteRecording(
  TeacherApi api,
  String sessionId,
  String recordingId,
) => api.delete('/livestream/$sessionId/recordings/$recordingId');

/// Một phiếu đánh giá AI của học viên (dto.SessionEvaluationDetailDTO).
class TeacherSessionEvaluation {
  TeacherSessionEvaluation(this.json);
  final Map<String, dynamic> json;
  String get id => '${json['id'] ?? ''}';
  String get studentName => '${json['student_name'] ?? ''}';
  int get overallScore => (json['overall_score'] as num?)?.round() ?? 0;

  /// low | medium | high
  String get riskLevel => '${json['risk_level'] ?? 'low'}';
  int get notifiedParentCount =>
      (json['notified_parent_count'] as num?)?.toInt() ?? 0;
  String get headline => '${json['headline'] ?? ''}';
  String get summary => '${json['summary'] ?? ''}';
  Map<String, dynamic> get analysis => teacherMap(json['ai_analysis']);
  List<String> listOf(String key) => [
    for (final v in (analysis[key] as List?) ?? const []) '$v',
  ];

  int get _riskRank => switch (riskLevel) {
    'high' => 0,
    'medium' => 1,
    _ => 2,
  };
}

/// Rủi ro cao lên trên, cùng mức thì điểm thấp trước.
List<TeacherSessionEvaluation> teacherSortEvaluations(
  Iterable<TeacherSessionEvaluation> rows,
) => rows.toList()
  ..sort((a, b) {
    final risk = a._riskRank.compareTo(b._riskRank);
    return risk != 0 ? risk : a.overallScore.compareTo(b.overallScore);
  });

/// POST /livestreams/:id/evaluate (đồng bộ). Phiếu đã có thì BE trả lại
/// không chấm lại; học viên có mặt quá ngắn không có phiếu.
Future<List<TeacherSessionEvaluation>> teacherEvaluateLive(
  TeacherApi api,
  String sessionId,
) async {
  final raw = await api.post('/livestreams/$sessionId/evaluate');
  return teacherSortEvaluations(
    teacherList(
      raw,
      keys: const ['evaluations'],
    ).map(TeacherSessionEvaluation.new),
  );
}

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
    if (code == 'RECORDING_LIMIT_REACHED') return l10n.teacherLiveRecLimit;
    if (code == 'RECORDING_IMPORT_BUSY') return l10n.teacherLiveRecImportBusy;
    if (code == 'RECORDING_IMPORT_PENDING') {
      return l10n.teacherLiveRecImportPendingError;
    }
  }
  return teacherErrorMessage(error, l10n: l10n);
}
