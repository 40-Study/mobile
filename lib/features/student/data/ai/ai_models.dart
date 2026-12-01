import 'package:equatable/equatable.dart';
import 'package:study/core/error/failures.dart';

/// Giới hạn của backend (`validateChat`), đếm theo rune.
const aiMessageMaxRunes = 4000;
const aiContextMaxRunes = 8000;

/// Body `/ai/chat` và `/ai/chat/stream`. Lịch sử hội thoại giữ ở server theo
/// [sessionId] (contract C2 không có field history).
class AiChatRequest extends Equatable {
  const AiChatRequest({required this.message, this.sessionId, this.context});

  final String message;
  final String? sessionId;
  final String? context;

  Map<String, dynamic> toJson() => {
    'message': message,
    if (sessionId != null && sessionId!.isNotEmpty) 'session_id': sessionId,
    if (context != null && context!.isNotEmpty) 'context': context,
  };

  @override
  List<Object?> get props => [message, sessionId, context];

  // Không log nội dung câu hỏi
  @override
  String toString() => 'AiChatRequest(session: ${sessionId != null})';
}

class AiChatReply extends Equatable {
  const AiChatReply({required this.response, this.sessionId});

  final String response;
  final String? sessionId;

  static AiChatReply? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final response = raw['response'];
    if (response is! String) return null;
    final session = raw['session_id'];
    return AiChatReply(
      response: response,
      sessionId: session is String && session.isNotEmpty ? session : null,
    );
  }

  @override
  List<Object?> get props => [response, sessionId];
}

class AiHealth extends Equatable {
  const AiHealth({required this.healthy});

  final bool healthy;

  static AiHealth? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final healthy = raw['healthy'];
    if (healthy is! bool) return null;
    return AiHealth(healthy: healthy);
  }

  @override
  List<Object?> get props => [healthy];
}

/// Event đã map từ SSE của `/ai/chat/stream`.
sealed class AiStreamEvent extends Equatable {
  const AiStreamEvent();
}

final class AiStreamChunk extends AiStreamEvent {
  const AiStreamChunk(this.text);

  final String text;

  @override
  List<Object?> get props => [text];
}

/// Event cuối (`is_final` hoặc `[DONE]`); [sessionId] để gửi lại lượt sau.
final class AiStreamDone extends AiStreamEvent {
  const AiStreamDone([this.sessionId]);

  final String? sessionId;

  @override
  List<Object?> get props => [sessionId];
}

final class AiStreamFailed extends AiStreamEvent {
  const AiStreamFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

/// Luồng đã mở (HTTP 200 text/event-stream).
class AiChatStream {
  const AiChatStream({required this.events, this.sessionId});

  /// Header `X-AI-Session-Id`, có ngay cả khi luồng đứt trước event cuối.
  final String? sessionId;
  final Stream<AiStreamEvent> events;
}
