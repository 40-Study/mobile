import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/features/student/data/messages/message_models.dart';
import 'package:study/features/student/data/messages/messages_api_client.dart';

/// Code backend khi DM bị chặn (403).
const conversationBlockedCode = 'ERR_CONVERSATION_BLOCKED';

/// Code backend khi không được mở DM mới (403).
const conversationNotAllowedCode = 'CONVERSATION_NOT_ALLOWED';

bool isConversationBlockedFailure(Failure f) =>
    f is ServerFailure && f.code == conversationBlockedCode;

/// Tin nhắn; không cache local (dữ liệu luôn theo server + realtime).
abstract class MessagesRepository {
  Future<ApiResult<PagedResult<Conversation>>> listConversations({
    int page = 1,
  });

  Future<ApiResult<Conversation>> getConversation(String id);

  /// Mở (hoặc lấy lại) DM 1-1 với [userId].
  Future<ApiResult<Conversation>> openDirect(String userId);

  Future<ApiResult<void>> markRead(String conversationId);

  Future<ApiResult<void>> setMuted(
    String conversationId, {
    required bool muted,
  });

  Future<ApiResult<void>> setPinned(
    String conversationId, {
    required bool pinned,
  });

  Future<ApiResult<PagedResult<ConversationMessage>>> listMessages(
    String conversationId, {
    int page = 1,
  });

  /// [attachmentIds]: `upload_id` đã upload; có tệp thì content rỗng được.
  Future<ApiResult<ConversationMessage>> sendMessage(
    String conversationId,
    String content, {
    List<String> attachmentIds = const [],
  });

  /// Tải 1 tệp ([path] trên máy) lên kho tạm; hợp lệ 24 giờ, gửi được 1 lần.
  Future<ApiResult<MessageUpload>> uploadAttachment(
    String path,
    String fileName, {
    CancelToken? cancelToken,
  });

  Future<ApiResult<ConversationMessage>> editMessage(
    String conversationId,
    String messageId,
    String content,
  );

  Future<ApiResult<void>> deleteMessage(
    String conversationId,
    String messageId,
  );

  Future<ApiResult<void>> setMessagePinned(
    String conversationId,
    String messageId, {
    required bool pinned,
  });

  Future<ApiResult<void>> setReaction(
    String conversationId,
    String messageId,
    String emoji, {
    required bool add,
  });

  Future<ApiResult<PagedResult<ConversationMessage>>> search(
    String query, {
    int page = 1,
  });

  Future<ApiResult<UnreadSummary>> unread();

  /// Id hội thoại vừa đánh dấu đã đọc thành công (list/badge cập nhật).
  Stream<String> get readMarks;
}

class MessagesRepositoryImpl implements MessagesRepository {
  MessagesRepositoryImpl(this._api);

  final MessagesApiClient _api;
  final _reads = StreamController<String>.broadcast();

  static const _notFound = ServerFailure(statusCode: 404);
  static const _invalid = UnknownFailure('Invalid message data');

  @override
  Stream<String> get readMarks => _reads.stream;

  @override
  Future<ApiResult<PagedResult<Conversation>>> listConversations({
    int page = 1,
  }) => _guard(() async {
    final res = await _api.listConversations(page: page, limit: 30);
    return _parse(
      res.data,
      (d) => PagedResult.tryParse(d, 'conversations', Conversation.tryParse),
    );
  });

  @override
  Future<ApiResult<Conversation>> getConversation(String id) =>
      _withId(id, () async {
        final res = await _api.getConversation(id);
        return _parse(res.data, Conversation.tryParse);
      });

  @override
  Future<ApiResult<Conversation>> openDirect(String userId) =>
      _withId(userId, () async {
        final res = await _api.createDirect({'user_id': userId.trim()});
        return _parse(res.data, Conversation.tryParse);
      });

  @override
  Future<ApiResult<void>> markRead(String conversationId) async {
    final result = await _void(
      conversationId,
      () => _api.markRead(conversationId),
    );
    if (result.isSuccess && !_reads.isClosed) _reads.add(conversationId);
    return result;
  }

  @override
  Future<ApiResult<void>> setMuted(
    String conversationId, {
    required bool muted,
  }) => _void(
    conversationId,
    () => muted ? _api.mute(conversationId) : _api.unmute(conversationId),
  );

  @override
  Future<ApiResult<void>> setPinned(
    String conversationId, {
    required bool pinned,
  }) => _void(
    conversationId,
    () => pinned
        ? _api.pinConversation(conversationId)
        : _api.unpinConversation(conversationId),
  );

  @override
  Future<ApiResult<PagedResult<ConversationMessage>>> listMessages(
    String conversationId, {
    int page = 1,
  }) => _withId(conversationId, () async {
    final res = await _api.listMessages(
      conversationId,
      page: page,
      limit: messagePageSize,
    );
    return _parse(
      res.data,
      (d) => PagedResult.tryParse(d, 'messages', ConversationMessage.tryParse),
    );
  });

  @override
  Future<ApiResult<ConversationMessage>> sendMessage(
    String conversationId,
    String content, {
    List<String> attachmentIds = const [],
  }) => _withId(conversationId, () async {
    final ids = attachmentIds.toSet().toList();
    // Có tệp: không gửi `type` để server tự đặt IMAGE/FILE; bỏ content rỗng
    final body = ids.isEmpty
        ? {'content': content, 'type': 'TEXT'}
        : {if (content.isNotEmpty) 'content': content, 'attachments': ids};
    final res = await _api.sendMessage(conversationId, body);
    return _parse(res.data, ConversationMessage.tryParse);
  });

  @override
  Future<ApiResult<MessageUpload>> uploadAttachment(
    String path,
    String fileName, {
    CancelToken? cancelToken,
  }) => _guard(() async {
    final file = await MultipartFile.fromFile(path, filename: fileName);
    final res = await _api.uploadAttachment(file, cancelToken: cancelToken);
    return _parse(res.data, MessageUpload.tryParse);
  });

  @override
  Future<ApiResult<ConversationMessage>> editMessage(
    String conversationId,
    String messageId,
    String content,
  ) => _withIds(conversationId, messageId, () async {
    final res = await _api.editMessage(conversationId, messageId, {
      'content': content,
    });
    return _parse(res.data, ConversationMessage.tryParse);
  });

  @override
  Future<ApiResult<void>> deleteMessage(
    String conversationId,
    String messageId,
  ) => _void(
    conversationId,
    messageId: messageId,
    () => _api.deleteMessage(conversationId, messageId),
  );

  @override
  Future<ApiResult<void>> setMessagePinned(
    String conversationId,
    String messageId, {
    required bool pinned,
  }) => _void(
    conversationId,
    messageId: messageId,
    () => pinned
        ? _api.pinMessage(conversationId, messageId)
        : _api.unpinMessage(conversationId, messageId),
  );

  @override
  Future<ApiResult<void>> setReaction(
    String conversationId,
    String messageId,
    String emoji, {
    required bool add,
  }) => _void(
    conversationId,
    messageId: messageId,
    () => add
        ? _api.addReaction(conversationId, messageId, {'emoji': emoji})
        // Mã hoá đúng 1 lần: Retrofit không encode, Dio giữ nguyên `%XX`
        : _api.removeReaction(
            conversationId,
            messageId,
            Uri.encodeComponent(emoji),
          ),
  );

  @override
  Future<ApiResult<PagedResult<ConversationMessage>>> search(
    String query, {
    int page = 1,
  }) async {
    if (query.trim().isEmpty) return const Result.failure(_notFound);
    return _guard(() async {
      final res = await _api.search(query: query.trim(), page: page, limit: 20);
      return _parse(
        res.data,
        (d) =>
            PagedResult.tryParse(d, 'messages', ConversationMessage.tryParse),
      );
    });
  }

  @override
  Future<ApiResult<UnreadSummary>> unread() => _guard(() async {
    final res = await _api.unread();
    return _parse(res.data, UnreadSummary.tryParse);
  });

  ApiResult<T> _parse<T>(Object? body, T? Function(Object?) parse) {
    final value = parse(body is Map ? body['data'] : null);
    if (value == null) return const Result.failure(_invalid);
    return Result.success(value);
  }

  // Id hội thoại/user đi vào path → phải là UUID (chặn id lạ từ deep link)
  Future<ApiResult<T>> _withId<T>(
    String id,
    Future<ApiResult<T>> Function() run,
  ) async {
    if (!isUuid(id)) return const Result.failure(_notFound);
    return _guard(run);
  }

  Future<ApiResult<T>> _withIds<T>(
    String conversationId,
    String messageId,
    Future<ApiResult<T>> Function() run,
  ) async {
    if (messageId.trim().isEmpty) return const Result.failure(_notFound);
    return _withId(conversationId, run);
  }

  Future<ApiResult<void>> _void(
    String conversationId,
    Future<Object?> Function() call, {
    String? messageId,
  }) {
    Future<ApiResult<void>> run() => _guard(() async {
      await call();
      return const Result.success(null);
    });
    return messageId == null
        ? _withId(conversationId, run)
        : _withIds(conversationId, messageId, run);
  }

  Future<ApiResult<T>> _guard<T>(Future<ApiResult<T>> Function() run) async {
    try {
      return await run();
    } on DioException catch (e) {
      // AuthInterceptor có thể đã gắn Failure vào error
      final mapped = e.error;
      if (mapped is Failure) return Result.failure(mapped);
      // 413 có thể do giới hạn body của server (không có `code`)
      if (e.response?.statusCode == 413) {
        return const Result.failure(
          ServerFailure(code: AttachmentErrorCodes.tooLarge, statusCode: 413),
        );
      }
      return Result.failure(DioErrorMapper.map(e));
    } on FileSystemException {
      return const Result.failure(
        ServerFailure(code: AttachmentErrorCodes.fileRequired),
      );
    } catch (_) {
      return const Result.failure(_invalid);
    }
  }
}
