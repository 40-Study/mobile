import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'groups_api_client.g.dart';

/// Nhóm học tập, cùng contract web `group.service.ts` (`group_routes.go`).
@RestApi()
abstract class GroupsApiClient {
  factory GroupsApiClient(Dio dio, {String baseUrl}) = _GroupsApiClient;

  /// OptionalAuth; `{data: {groups,total_count,page,limit}}`, không có SECRET
  @GET('/api/groups')
  Future<HttpResponse<dynamic>> listGroups({
    @Query('keyword') String? keyword,
    @Query('privacy') String? privacy,
    @Query('page') int? page,
    @Query('limit') int? limit,
  });

  @GET('/api/groups/me/joined')
  Future<HttpResponse<dynamic>> joinedGroups({
    @Query('page') int? page,
    @Query('limit') int? limit,
  });

  @GET('/api/groups/me/owned')
  Future<HttpResponse<dynamic>> ownedGroups({
    @Query('page') int? page,
    @Query('limit') int? limit,
  });

  /// OptionalAuth; 404 khi không có / SECRET mà không phải thành viên
  @GET('/api/groups/{slug}')
  Future<HttpResponse<dynamic>> getGroup(@Path('slug') String slug);

  /// Body `{message?}`; `{data: {status: joined|pending}}`
  @POST('/api/groups/{id}/join')
  Future<HttpResponse<dynamic>> join(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  /// OWNER → 400 "owner cannot leave..."
  @POST('/api/groups/{id}/leave')
  Future<HttpResponse<dynamic>> leave(@Path('id') String id);

  /// 403 người ngoài nhóm PRIVATE; `status=BANNED` chỉ OWNER/ADMIN
  @GET('/api/groups/{id}/members')
  Future<HttpResponse<dynamic>> members(
    @Path('id') String id, {
    @Query('page') int? page,
    @Query('limit') int? limit,
    @Query('status') String? status,
  });

  /// Body `CreateGroupRequest`; 201 `{data: group}`
  @POST('/api/groups')
  Future<HttpResponse<dynamic>> createGroup(@Body() Map<String, dynamic> body);

  /// OWNER/ADMIN; body chỉ field đổi
  @PUT('/api/groups/{id}')
  Future<HttpResponse<dynamic>> updateGroup(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  /// Chỉ OWNER
  @DELETE('/api/groups/{id}')
  Future<HttpResponse<dynamic>> deleteGroup(@Path('id') String id);

  /// OWNER/ADMIN/MODERATOR; body `{user_ids}`; 403 khi mọi người bị từ chối vì quan hệ
  @POST('/api/groups/{id}/members/invite')
  Future<HttpResponse<dynamic>> invite(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  /// OWNER/ADMIN; body `{role: ADMIN|MODERATOR|MEMBER}`
  @PUT('/api/groups/{id}/members/{userId}/role')
  Future<HttpResponse<dynamic>> updateRole(
    @Path('id') String id,
    @Path('userId') String userId,
    @Body() Map<String, dynamic> body,
  );

  @POST('/api/groups/{id}/members/{userId}/unban')
  Future<HttpResponse<dynamic>> unbanMember(
    @Path('id') String id,
    @Path('userId') String userId,
  );

  @DELETE('/api/groups/{id}/members/{userId}')
  Future<HttpResponse<dynamic>> removeMember(
    @Path('id') String id,
    @Path('userId') String userId,
  );

  @POST('/api/groups/{id}/members/{userId}/ban')
  Future<HttpResponse<dynamic>> banMember(
    @Path('id') String id,
    @Path('userId') String userId,
  );

  /// Chỉ OWNER/ADMIN/MODERATOR; chỉ yêu cầu PENDING
  @GET('/api/groups/{id}/requests')
  Future<HttpResponse<dynamic>> joinRequests(
    @Path('id') String id, {
    @Query('page') int? page,
    @Query('limit') int? limit,
  });

  @POST('/api/groups/{id}/requests/{requestId}/approve')
  Future<HttpResponse<dynamic>> approveRequest(
    @Path('id') String id,
    @Path('requestId') String requestId,
  );

  /// Body `{reason?}`
  @POST('/api/groups/{id}/requests/{requestId}/reject')
  Future<HttpResponse<dynamic>> rejectRequest(
    @Path('id') String id,
    @Path('requestId') String requestId,
    @Body() Map<String, dynamic> body,
  );

  /// Người xin tự huỷ yêu cầu đang chờ
  /// 404 GROUP_JOIN_REQUEST_NOT_FOUND khi không còn yêu cầu
  @DELETE('/api/groups/{id}/join-request')
  Future<HttpResponse<dynamic>> cancelJoinRequest(@Path('id') String id);
}
