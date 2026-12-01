import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'messages_api_client.g.dart';

/// Tin nhắn 1-1 + nhóm (`message_routes.go`); envelope `{message, data}`.
@RestApi()
abstract class MessagesApiClient {
  factory MessagesApiClient(Dio dio, {String baseUrl}) = _MessagesApiClient;

  /// `{conversations, total_count, page, limit}`, mới nhất trước
  @GET('/api/conversations')
  Future<HttpResponse<dynamic>> listConversations({
    @Query('page') int? page,
    @Query('limit') int? limit,
  });

  /// Body `{user_id}`; 403 CONVERSATION_NOT_ALLOWED khi không có quan hệ hợp lệ
  @POST('/api/conversations/direct')
  Future<HttpResponse<dynamic>> createDirect(@Body() Map<String, dynamic> body);

  /// Có `is_blocked` với DM; 404 khi không còn là participant
  @GET('/api/conversations/{id}')
  Future<HttpResponse<dynamic>> getConversation(@Path('id') String id);

  @POST('/api/conversations/{id}/read')
  Future<HttpResponse<dynamic>> markRead(@Path('id') String id);

  @POST('/api/conversations/{id}/mute')
  Future<HttpResponse<dynamic>> mute(@Path('id') String id);

  @POST('/api/conversations/{id}/unmute')
  Future<HttpResponse<dynamic>> unmute(@Path('id') String id);

  @POST('/api/conversations/{id}/pin')
  Future<HttpResponse<dynamic>> pinConversation(@Path('id') String id);

  @POST('/api/conversations/{id}/unpin')
  Future<HttpResponse<dynamic>> unpinConversation(@Path('id') String id);

  /// `{messages, total_count, page, limit}`, created_at DESC
  @GET('/api/conversations/{id}/messages')
  Future<HttpResponse<dynamic>> listMessages(
    @Path('id') String id, {
    @Query('page') int? page,
    @Query('limit') int? limit,
  });

  /// multipart `file` (≤ 4 MB) → 201 `{upload_id, file_name, mime_type, ...}`;
  /// 400 ATTACHMENT_FILE_REQUIRED/ATTACHMENT_TYPE_NOT_ALLOWED, 413 ATTACHMENT_TOO_LARGE
  @POST('/api/attachments/upload')
  @MultiPart()
  Future<HttpResponse<dynamic>> uploadAttachment(
    @Part(name: 'file') MultipartFile file, {
    @CancelRequest() CancelToken? cancelToken,
  });

  /// Body `{content, type}` hoặc `{content?, attachments: [upload_id]}`;
  /// 403 ERR_CONVERSATION_BLOCKED khi DM bị chặn
  @POST('/api/conversations/{id}/messages')
  Future<HttpResponse<dynamic>> sendMessage(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @PUT('/api/conversations/{id}/messages/{messageId}')
  Future<HttpResponse<dynamic>> editMessage(
    @Path('id') String id,
    @Path('messageId') String messageId,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/api/conversations/{id}/messages/{messageId}')
  Future<HttpResponse<dynamic>> deleteMessage(
    @Path('id') String id,
    @Path('messageId') String messageId,
  );

  @POST('/api/conversations/{id}/messages/{messageId}/pin')
  Future<HttpResponse<dynamic>> pinMessage(
    @Path('id') String id,
    @Path('messageId') String messageId,
  );

  @POST('/api/conversations/{id}/messages/{messageId}/unpin')
  Future<HttpResponse<dynamic>> unpinMessage(
    @Path('id') String id,
    @Path('messageId') String messageId,
  );

  /// Body `{emoji}`
  @POST('/api/conversations/{id}/messages/{messageId}/reactions')
  Future<HttpResponse<dynamic>> addReaction(
    @Path('id') String id,
    @Path('messageId') String messageId,
    @Body() Map<String, dynamic> body,
  );

  /// [emoji] đã `Uri.encodeComponent`: Retrofit chèn thô vào path
  @DELETE('/api/conversations/{id}/messages/{messageId}/reactions/{emoji}')
  Future<HttpResponse<dynamic>> removeReaction(
    @Path('id') String id,
    @Path('messageId') String messageId,
    @Path('emoji') String emoji,
  );

  /// `q` bắt buộc; kết quả dạng MessageListResponse
  @GET('/api/messages/search')
  Future<HttpResponse<dynamic>> search({
    @Query('q') required String query,
    @Query('page') int? page,
    @Query('limit') int? limit,
  });

  /// `{total_unread, conversations: [{conversation_id, unread_count}]}`
  @GET('/api/messages/unread')
  Future<HttpResponse<dynamic>> unread();
}
