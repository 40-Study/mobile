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

/// Loại thẻ hành động mobile hỗ trợ; kind lạ (của giảng viên...) bị bỏ khi
/// parse. Wire khớp backend `ai_platform_tools_actions*.go`.
enum AiChatActionKind {
  openCourse('open_course'),
  openLesson('open_lesson'),
  messageTeacher('message_teacher'),

  /// Phụ huynh nhắn con đang liên kết.
  messageChild('message_child', student: false),

  /// Lời nhắn phụ huynh gửi giảng viên về một phiếu đánh giá buổi học.
  addEvaluationNote('add_evaluation_note', student: false),

  /// Mở tab Học phí của con.
  openTuition('open_tuition', student: false),

  /// Sự kiện lịch cá nhân (backend cho mọi vai, mobile học viên chưa hỗ trợ).
  createPersonalEvent('create_personal_event', student: false);

  const AiChatActionKind(this.wire, {this.student = true});

  final String wire;

  /// Màn AI học viên chỉ hiện các kind này.
  final bool student;

  static AiChatActionKind? fromWire(Object? raw) {
    for (final k in values) {
      if (k.wire == raw) return k;
    }
    return null;
  }
}

/// Lời nhắn phiếu đánh giá tối đa 500 ký tự (`aiEvaluationNoteMaxRunes`).
const aiEvaluationNoteMaxRunes = 500;

/// Thẻ hành động AI đề xuất (`AIChatAction`), backend đã kiểm đích hợp lệ.
/// Không dùng `href` (link web): mobile mở màn trong app theo [targetId].
class AiChatAction extends Equatable {
  const AiChatAction({
    required this.kind,
    required this.targetId,
    required this.label,
    this.text,
    this.recipientUserId,
    this.payload = const {},
  });

  final AiChatActionKind kind;
  final String targetId;
  final String label;

  /// Tin soạn sẵn (chỉ message_*).
  final String? text;
  final String? recipientUserId;

  /// Dữ liệu backend đã chuẩn hoá để gửi vào API sẵn có (vd sự kiện cá nhân:
  /// title, start_time, end_time, description; ghi chú: child_id,
  /// evaluation_id, note). Rỗng với kind không có payload.
  final Map<String, Object?> payload;

  /// Khoá nhận diện trong một câu trả lời. Backend bỏ trùng theo
  /// kind+target+payload: sự kiện cá nhân không có target nên thêm giờ bắt đầu.
  String get key => kind == AiChatActionKind.createPersonalEvent
      ? '${kind.wire}|$targetId|${payload['start_time']}|${payload['title']}'
      : '${kind.wire}|$targetId';

  String? _payloadStr(String k) {
    final v = payload[k];
    return v is String && v.trim().isNotEmpty ? v.trim() : null;
  }

  /// Con được nhắc tới (child_id của ghi chú, target của open_tuition/
  /// message_child).
  String? get childId => switch (kind) {
    AiChatActionKind.addEvaluationNote => _payloadStr('child_id'),
    AiChatActionKind.openTuition || AiChatActionKind.messageChild => targetId,
    _ => null,
  };

  /// Lời nhắn soạn sẵn của add_evaluation_note (payload.note, dự phòng text).
  String? get evaluationNote => _payloadStr('note') ?? text;

  String? get eventTitle => _payloadStr('title');
  DateTime? get eventStart =>
      DateTime.tryParse(_payloadStr('start_time') ?? '');
  DateTime? get eventEnd => DateTime.tryParse(_payloadStr('end_time') ?? '');
  String? get eventDescription => _payloadStr('description');

  static AiChatAction? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final kind = AiChatActionKind.fromWire(raw['kind']);
    final rawTarget = raw['target_id'];
    final label = raw['label'];
    if (kind == null || label is! String || label.trim().isEmpty) return null;
    // Sự kiện cá nhân không có đích (target_id rỗng), các kind khác bắt buộc
    final target = rawTarget is String ? rawTarget.trim() : '';
    if (target.isEmpty && kind != AiChatActionKind.createPersonalEvent) {
      return null;
    }
    final text = raw['text'];
    final recipient = raw['recipient_user_id'];
    final rawPayload = raw['payload'];
    final payload = rawPayload is Map
        ? <String, Object?>{
            for (final e in rawPayload.entries)
              if (e.key is String) e.key as String: e.value,
          }
        : <String, Object?>{};
    final action = AiChatAction(
      kind: kind,
      targetId: target,
      label: label.trim(),
      text: text is String ? text : null,
      recipientUserId: recipient is String ? recipient.trim() : null,
      payload: Map.unmodifiable(payload),
    );
    return action._valid ? action : null;
  }

  bool get _valid {
    bool has(String? v) => v != null && v.trim().isNotEmpty;
    switch (kind) {
      case AiChatActionKind.openCourse ||
          AiChatActionKind.openLesson ||
          AiChatActionKind.openTuition:
        return true;
      case AiChatActionKind.messageTeacher || AiChatActionKind.messageChild:
        return has(text) && has(recipientUserId);
      case AiChatActionKind.addEvaluationNote:
        // Backend: target_id là phiếu, payload.evaluation_id trùng target
        final note = evaluationNote;
        return has(childId) &&
            _payloadStr('evaluation_id') == targetId &&
            has(note) &&
            note!.trim().runes.length <= aiEvaluationNoteMaxRunes;
      case AiChatActionKind.createPersonalEvent:
        final start = eventStart;
        final end = eventEnd;
        return has(eventTitle) &&
            start != null &&
            end != null &&
            end.isAfter(start);
    }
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
  List<Object?> get props => [
    kind,
    targetId,
    label,
    text,
    recipientUserId,
    payload,
  ];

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
