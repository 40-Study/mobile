import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/messages/message_models.dart';

enum ConversationChatStatus { initial, loading, success, failure }

/// Tệp đã chọn ở ô nhập, chờ gửi kèm tin.
@immutable
class PendingAttachment extends Equatable {
  const PendingAttachment({
    required this.key,
    required this.fileName,
    required this.fileSize,
    this.uploadId,
  });

  /// Khoá phía client (ổn định khi đang tải).
  final String key;
  final String fileName;
  final int fileSize;

  /// Có khi đã tải lên xong; null = đang tải.
  final String? uploadId;

  bool get isUploading => uploadId == null;

  bool get isImage => MessageAttachment(id: key, fileName: fileName).isImage;

  @override
  List<Object?> get props => [key, fileName, fileSize, uploadId];
}

@immutable
class ConversationChatState extends Equatable {
  const ConversationChatState({
    this.status = ConversationChatStatus.initial,
    this.conversation,
    this.messages = const [],
    this.failure,
    this.page = 0,
    this.hasMore = false,
    this.loadingOlder = false,
    this.isBlocked = false,
    this.typingNames = const {},
    this.busyIds = const {},
    this.actionFailure,
    this.actionSerial = 0,
    this.pendingAttachments = const [],
    this.openingAttachmentId,
  });

  final ConversationChatStatus status;
  final Conversation? conversation;

  /// Cũ → mới; tin đang gửi/lỗi (local) nằm cuối.
  final List<ConversationMessage> messages;
  final Failure? failure;
  final int page;
  final bool hasMore;
  final bool loadingOlder;

  /// DM bị chặn ở bất kỳ chiều nào → khoá ô nhập (M5).
  final bool isBlocked;

  /// userId → tên người đang nhập.
  final Map<String, String> typingNames;

  /// Tin đang sửa/xoá/ghim → chặn bấm lặp.
  final Set<String> busyIds;
  final Failure? actionFailure;
  final int actionSerial;

  /// Tệp chờ gửi (đang tải hoặc đã tải xong).
  final List<PendingAttachment> pendingAttachments;

  /// Tệp đang lấy link/mở → chặn bấm lặp.
  final String? openingAttachmentId;

  bool get uploadingAttachments => pendingAttachments.any((a) => a.isUploading);

  /// Tin ghim mới nhất trong phần đã tải.
  ConversationMessage? get pinnedMessage {
    for (final m in messages.reversed) {
      if (m.isPinned && !m.isLocal) return m;
    }
    return null;
  }

  ConversationChatState copyWith({
    ConversationChatStatus? status,
    Conversation? Function()? conversation,
    List<ConversationMessage>? messages,
    Failure? Function()? failure,
    int? page,
    bool? hasMore,
    bool? loadingOlder,
    bool? isBlocked,
    Map<String, String>? typingNames,
    Set<String>? busyIds,
    Failure? Function()? actionFailure,
    int? actionSerial,
    List<PendingAttachment>? pendingAttachments,
    String? Function()? openingAttachmentId,
  }) => ConversationChatState(
    status: status ?? this.status,
    conversation: conversation != null ? conversation() : this.conversation,
    messages: messages != null ? List.unmodifiable(messages) : this.messages,
    failure: failure != null ? failure() : this.failure,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    loadingOlder: loadingOlder ?? this.loadingOlder,
    isBlocked: isBlocked ?? this.isBlocked,
    typingNames: typingNames != null
        ? Map.unmodifiable(typingNames)
        : this.typingNames,
    busyIds: busyIds != null ? Set.unmodifiable(busyIds) : this.busyIds,
    actionFailure: actionFailure != null ? actionFailure() : this.actionFailure,
    actionSerial: actionSerial ?? this.actionSerial,
    pendingAttachments: pendingAttachments != null
        ? List.unmodifiable(pendingAttachments)
        : this.pendingAttachments,
    openingAttachmentId: openingAttachmentId != null
        ? openingAttachmentId()
        : this.openingAttachmentId,
  );

  @override
  List<Object?> get props => [
    status,
    conversation,
    List.of(messages),
    failure,
    page,
    hasMore,
    loadingOlder,
    isBlocked,
    Map.of(typingNames),
    Set.of(busyIds),
    actionFailure,
    actionSerial,
    List.of(pendingAttachments),
    openingAttachmentId,
  ];
}

/// Gộp tin server: chống trùng theo id, sắp theo thời gian, tin local giữ ở cuối.
List<ConversationMessage> mergeMessages(
  Iterable<ConversationMessage> existing,
  Iterable<ConversationMessage> incoming,
) {
  final byId = <String, ConversationMessage>{};
  final locals = <ConversationMessage>[];
  for (final m in existing) {
    if (m.isLocal) {
      locals.add(m);
    } else {
      byId[m.id] = m;
    }
  }
  for (final m in incoming) {
    if (!m.isLocal) byId[m.id] = m;
  }
  final epoch = DateTime.fromMillisecondsSinceEpoch(0);
  final server = byId.values.toList()
    ..sort((a, b) {
      final t = (a.createdAt ?? epoch).compareTo(b.createdAt ?? epoch);
      return t != 0 ? t : a.id.compareTo(b.id);
    });
  return [...server, ...locals];
}
