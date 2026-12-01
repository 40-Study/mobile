import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/ai/ai_models.dart';

enum AiMessageRole { user, assistant }

enum AiMessageStatus { streaming, done, stopped, failed }

/// unknown = chưa kiểm tra hoặc kiểm tra lỗi mạng (không chặn gửi).
enum AiHealthStatus { unknown, checking, healthy, down }

@immutable
class AiChatMessage extends Equatable {
  const AiChatMessage({
    required this.id,
    required this.role,
    required this.text,
    this.status = AiMessageStatus.done,
    this.failure,
  });

  final int id;
  final AiMessageRole role;
  final String text;
  final AiMessageStatus status;
  final Failure? failure;

  bool get isUser => role == AiMessageRole.user;

  AiChatMessage copyWith({
    String? text,
    AiMessageStatus? status,
    Failure? failure,
  }) => AiChatMessage(
    id: id,
    role: role,
    text: text ?? this.text,
    status: status ?? this.status,
    failure: failure,
  );

  @override
  List<Object?> get props => [id, role, text, status, failure];

  @override
  String toString() => 'AiChatMessage($id, $role, $status)';
}

/// Ngữ cảnh bài học khi mở từ màn bài học.
@immutable
class AiLessonContext extends Equatable {
  const AiLessonContext({required this.title, this.lessonId, this.summary});

  final String? lessonId;
  final String title;
  final String? summary;

  /// Chuỗi `context` gửi backend, cắt theo giới hạn 8000 rune.
  String toPrompt() {
    final buffer = StringBuffer('Học sinh đang hỏi về bài học "$title".');
    final text = summary?.trim();
    if (text != null && text.isNotEmpty) {
      buffer
        ..write('\nNội dung bài học (tóm tắt):\n')
        ..write(text);
    }
    final out = buffer.toString();
    final runes = out.runes;
    if (runes.length <= aiContextMaxRunes) return out;
    return String.fromCharCodes(runes.take(aiContextMaxRunes));
  }

  @override
  List<Object?> get props => [lessonId, title, summary];
}

@immutable
class AiAssistantState extends Equatable {
  const AiAssistantState({
    this.messages = const [],
    this.sessionId,
    this.lesson,
    this.contextEnabled = true,
    this.isResponding = false,
    this.health = AiHealthStatus.unknown,
  });

  final List<AiChatMessage> messages;
  final String? sessionId;
  final AiLessonContext? lesson;
  final bool contextEnabled;
  final bool isResponding;
  final AiHealthStatus health;

  bool get hasLessonContext => lesson != null && contextEnabled;

  bool get canSend => !isResponding && health != AiHealthStatus.down;

  AiAssistantState copyWith({
    List<AiChatMessage>? messages,
    String? Function()? sessionId,
    bool? contextEnabled,
    bool? isResponding,
    AiHealthStatus? health,
  }) => AiAssistantState(
    messages: messages != null ? List.unmodifiable(messages) : this.messages,
    sessionId: sessionId != null ? sessionId() : this.sessionId,
    lesson: lesson,
    contextEnabled: contextEnabled ?? this.contextEnabled,
    isResponding: isResponding ?? this.isResponding,
    health: health ?? this.health,
  );

  @override
  List<Object?> get props => [
    messages,
    sessionId,
    lesson,
    contextEnabled,
    isResponding,
    health,
  ];

  // Redact: BlocObserver không log nội dung hội thoại
  @override
  String toString() =>
      'AiAssistantState(messages: ${messages.length}, '
      'responding: $isResponding, health: $health)';
}
