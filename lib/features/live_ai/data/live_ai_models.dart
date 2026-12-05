import 'package:equatable/equatable.dart';

/// Giới hạn của backend: `study_assist_qa.go` (studyAskMaxQuestionRunes,
/// studyContextMaxMaterials) và `open_design_document.go`
/// (MaxTeachingFileBytes).
const liveAiQuestionMaxRunes = 2000;
const liveAiMaterialsMaxRunes = 12000;
const liveAiFileMaxBytes = 3 * 1024 * 1024;

/// Đuôi tệp backend đọc được chữ (ExtractTeachingDocument).
const liveAiFileExtensions = ['pdf', 'docx', 'pptx', 'txt', 'md'];

/// Mã lỗi riêng của hỏi đáp live, gắn vào `ServerFailure.code`.
abstract final class LiveAiErrorCodes {
  static const hostOnly = 'STUDY_HOST_ONLY';
  static const teacherOnly = 'STUDY_TEACHER_ONLY';
  static const busy = 'STUDY_BUSY';

  /// Backend trả 400 `{message}` không có mã khi tệp không đọc được chữ.
  static const fileUnreadable = 'LIVE_AI_FILE_UNREADABLE';
}

/// Ngữ cảnh AI đang dùng (`context` trong POST /study-assist/status).
class LiveAiContextInfo extends Equatable {
  const LiveAiContextInfo({
    this.segmentCount = 0,
    this.hasMaterials = false,
    this.lastEnd = 0,
  });

  final int segmentCount;
  final bool hasMaterials;

  /// Giây cuối của đoạn lời giảng mới nhất.
  final double lastEnd;

  bool get hasTranscript => segmentCount > 0;
  bool get isEmpty => !hasTranscript && !hasMaterials;

  static LiveAiContextInfo fromJson(Object? raw) {
    if (raw is! Map) return const LiveAiContextInfo();
    final count = raw['segment_count'];
    final end = raw['last_end'];
    return LiveAiContextInfo(
      segmentCount: count is num ? count.toInt() : 0,
      hasMaterials: raw['has_materials'] == true,
      lastEnd: end is num ? end.toDouble() : 0,
    );
  }

  @override
  List<Object?> get props => [segmentCount, hasMaterials, lastEnd];
}

/// Kết quả POST /study-assist/status; chỉ lấy phần mobile dùng (không
/// lấy ticket quiz vì mobile không làm quiz bật lên).
class LiveAiStatus extends Equatable {
  const LiveAiStatus({
    this.context = const LiveAiContextInfo(),
    this.summary = const [],
  });

  final LiveAiContextInfo context;

  /// Ý chính bài giảng (`pool.summary`), có khi giáo viên tạo bộ câu hỏi
  /// trên web.
  final List<String> summary;

  static LiveAiStatus fromJson(Object? raw) {
    if (raw is! Map) return const LiveAiStatus();
    final pool = raw['pool'];
    final summary = pool is Map && pool['summary'] is List
        ? [
            for (final s in pool['summary'] as List)
              if (s is String && s.trim().isNotEmpty) s.trim(),
          ]
        : const <String>[];
    return LiveAiStatus(
      context: LiveAiContextInfo.fromJson(raw['context']),
      summary: summary,
    );
  }

  @override
  List<Object?> get props => [context, summary];
}

/// Chữ lấy ra từ tệp học liệu (POST /study-assist/document).
class LiveAiDocument extends Equatable {
  const LiveAiDocument({required this.name, required this.text});

  final String name;
  final String text;

  static LiveAiDocument? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final name = raw['name'];
    final text = raw['text'];
    if (text is! String) return null;
    return LiveAiDocument(name: name is String ? name : '', text: text);
  }

  @override
  List<Object?> get props => [name, text];
}

/// Mốc giây → `mm:ss` hoặc `h:mm:ss`, như formatStudyTimestamp của backend.
String liveAiTimestamp(double seconds) {
  final total = seconds.isFinite && seconds > 0 ? seconds.floor() : 0;
  final h = total ~/ 3600;
  final m = (total % 3600) ~/ 60;
  final s = total % 60;
  String two(int v) => v.toString().padLeft(2, '0');
  return h > 0 ? '$h:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
}
