import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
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
    this.actions = const [],
    this.sentActions = const {},
  });

  final int id;
  final AiMessageRole role;
  final String text;
  final AiMessageStatus status;
  final Failure? failure;

  /// Thẻ hành động của câu trả lời (chỉ gắn khi đã xong).
  final List<AiChatAction> actions;

  /// [AiChatAction.key] đã nhắn xong trong phiên, không cho gửi lại.
  final Set<String> sentActions;

  bool get isUser => role == AiMessageRole.user;

  /// Thẻ chỉ hiện khi câu trả lời đã xong (không lúc đang stream).
  List<AiChatAction> get visibleActions =>
      status == AiMessageStatus.done ? actions : const [];

  AiChatMessage copyWith({
    String? text,
    AiMessageStatus? status,
    Failure? failure,
    List<AiChatAction>? actions,
    Set<String>? sentActions,
  }) => AiChatMessage(
    id: id,
    role: role,
    text: text ?? this.text,
    status: status ?? this.status,
    failure: failure,
    actions: actions ?? this.actions,
    sentActions: sentActions ?? this.sentActions,
  );

  @override
  List<Object?> get props => [
    id,
    role,
    text,
    status,
    failure,
    actions,
    sentActions,
  ];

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

  bool get _hasId => lessonId != null && lessonId!.trim().isNotEmpty;

  /// `page` gửi backend: đang ở trang bài học này.
  AiChatPage? get page => _hasId ? AiChatPage.lesson(lessonId!.trim()) : null;

  /// `attachments` gửi backend: gắn chính bài học (chip trên ô nhập).
  List<AiChatAttachment> get attachments => _hasId
      ? [AiChatAttachment(kind: 'lesson', id: lessonId!.trim())]
      : const [];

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
