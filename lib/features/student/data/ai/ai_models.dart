import 'package:equatable/equatable.dart';
import 'package:study/core/error/failures.dart';

/// Giới hạn của backend (`validateChat`), đếm theo rune.
const aiMessageMaxRunes = 4000;
const aiContextMaxRunes = 8000;

/// Số đính kèm tối đa mỗi câu hỏi (`AIChatMaxAttachments`).
const aiChatMaxAttachments = 5;

/// Màn đang mở khi hỏi (`AIChatPage`): chỉ là bối cảnh, không cấp quyền.
class AiChatPage extends Equatable {
  const AiChatPage({required this.kind, required this.path, this.id});

  /// Trang bài học; backend nhận id là uuid bài học.
  factory AiChatPage.lesson(String lessonId) =>
      AiChatPage(kind: 'lesson', id: lessonId, path: '/lessons/$lessonId');

  /// home | course | lesson | video | live_session | schedule | ... | other.
  final String kind;
  final String? id;
  final String path;

  Map<String, dynamic> toJson() => {
    'kind': kind,
    if (id != null && id!.isNotEmpty) 'id': id,
    'path': path,
  };

  @override
  List<Object?> get props => [kind, id, path];
}

/// Đối tượng gắn vào câu hỏi (`AIChatAttachment`); backend kiểm quyền từng cái.
class AiChatAttachment extends Equatable {
  const AiChatAttachment({required this.kind, required this.id});

  /// course | lesson | video | session | child | class.
  final String kind;
  final String id;

  Map<String, dynamic> toJson() => {'kind': kind, 'id': id};

  @override
  List<Object?> get props => [kind, id];
}

/// Loại thẻ hành động mobile học viên hỗ trợ; `message_child` (phụ huynh)
/// và kind lạ bị bỏ khi parse.
enum AiChatActionKind {
  openCourse('open_course'),
  openLesson('open_lesson'),
  messageTeacher('message_teacher');

  const AiChatActionKind(this.wire);

  final String wire;

  static AiChatActionKind? fromWire(Object? raw) {
    for (final k in values) {
      if (k.wire == raw) return k;
    }
    return null;
  }
}

/// Thẻ hành động AI đề xuất (`AIChatAction`), backend đã kiểm đích hợp lệ.
/// Không dùng `href` (link web): mobile mở màn trong app theo [targetId].
class AiChatAction extends Equatable {
  const AiChatAction({
    required this.kind,
    required this.targetId,
    required this.label,
    this.text,
    this.recipientUserId,
  });

  final AiChatActionKind kind;
  final String targetId;
  final String label;

  /// Tin soạn sẵn (chỉ message_*).
  final String? text;
  final String? recipientUserId;

  /// Khoá nhận diện trong một câu trả lời (backend bỏ trùng theo kind+target).
  String get key => '${kind.wire}|$targetId';

  static AiChatAction? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final kind = AiChatActionKind.fromWire(raw['kind']);
    final target = raw['target_id'];
    final label = raw['label'];
    if (kind == null || target is! String || label is! String) return null;
    if (target.trim().isEmpty || label.trim().isEmpty) return null;
    final text = raw['text'];
    final recipient = raw['recipient_user_id'];
    if (kind == AiChatActionKind.messageTeacher &&
        (text is! String ||
            text.trim().isEmpty ||
            recipient is! String ||
            recipient.trim().isEmpty)) {
      return null;
    }
    return AiChatAction(
      kind: kind,
      targetId: target.trim(),
      label: label.trim(),
      text: text is String ? text : null,
      recipientUserId: recipient is String ? recipient.trim() : null,
    );
  }

  /// Parse mảng `actions`; phần tử hỏng/kind lạ bị bỏ, trùng key giữ cái đầu.
  static List<AiChatAction> parseList(Object? raw) {
    if (raw is! List) return const [];
    final seen = <String>{};
    final out = <AiChatAction>[];
    for (final item in raw) {
      final action = tryParse(item);
      if (action != null && seen.add(action.key)) out.add(action);
    }
    return List.unmodifiable(out);
  }

  @override
  List<Object?> get props => [kind, targetId, label, text, recipientUserId];

  // Không log tin soạn sẵn
  @override
  String toString() => 'AiChatAction(${kind.wire})';
}

/// Body `/ai/chat` và `/ai/chat/stream`. Lịch sử hội thoại giữ ở server theo
/// [sessionId] (contract C2 không có field history).
class AiChatRequest extends Equatable {
  const AiChatRequest({
    required this.message,
    this.sessionId,
    this.context,
    this.page,
    this.attachments = const [],
  });

  final String message;
  final String? sessionId;
  final String? context;
  final AiChatPage? page;
  final List<AiChatAttachment> attachments;

  Map<String, dynamic> toJson() => {
    'message': message,
    if (sessionId != null && sessionId!.isNotEmpty) 'session_id': sessionId,
    if (context != null && context!.isNotEmpty) 'context': context,
    if (page != null) 'page': page!.toJson(),
    if (attachments.isNotEmpty)
      'attachments': [
        for (final a in attachments.take(aiChatMaxAttachments)) a.toJson(),
      ],
  };

  AiChatRequest copyWith({String? sessionId}) => AiChatRequest(
    message: message,
    sessionId: sessionId ?? this.sessionId,
    context: context,
    page: page,
    attachments: attachments,
  );

  @override
  List<Object?> get props => [message, sessionId, context, page, attachments];

  // Không log nội dung câu hỏi
  @override
  String toString() => 'AiChatRequest(session: ${sessionId != null})';
}

class AiChatReply extends Equatable {
  const AiChatReply({
    required this.response,
    this.sessionId,
    this.actions = const [],
  });

  final String response;
  final String? sessionId;
  final List<AiChatAction> actions;

  static AiChatReply? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final response = raw['response'];
    if (response is! String) return null;
    final session = raw['session_id'];
    return AiChatReply(
      response: response,
      sessionId: session is String && session.isNotEmpty ? session : null,
      actions: AiChatAction.parseList(raw['actions']),
    );
  }

  @override
  List<Object?> get props => [response, sessionId, actions];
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

/// Event cuối (`is_final` hoặc `[DONE]`); [sessionId] để gửi lại lượt sau,
/// [actions] chỉ có ở event cuối.
final class AiStreamDone extends AiStreamEvent {
  const AiStreamDone([this.sessionId, this.actions = const []]);

  final String? sessionId;
  final List<AiChatAction> actions;

  @override
  List<Object?> get props => [sessionId, actions];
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
