import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'friends_api_client.g.dart';

/// `/api/friends` (backend `friend_routes.go`). Mọi POST chung bucket 10/phút,
/// search bucket riêng 30/phút → 429.
@RestApi()
abstract class FriendsApiClient {
  factory FriendsApiClient(Dio dio, {String baseUrl}) = _FriendsApiClient;

  /// `{data: {friends,total_count,page,limit}}`
  @GET('/api/friends')
  Future<HttpResponse<dynamic>> listFriends({
    @Query('page') int? page,
    @Query('limit') int? limit,
    @Query('keyword') String? keyword,
  });

  @GET('/api/friends/summary')
  Future<HttpResponse<dynamic>> summary();

  /// direction: incoming | outgoing
  @GET('/api/friends/requests')
  Future<HttpResponse<dynamic>> listRequests({
    @Query('direction') String? direction,
    @Query('page') int? page,
    @Query('limit') int? limit,
  });

  /// Body `{user_id}`; 201 PENDING, 200 ACCEPTED (đối phương đã mời trước)
  @POST('/api/friends/requests')
  Future<HttpResponse<dynamic>> sendRequest(@Body() Map<String, dynamic> body);

  @POST('/api/friends/requests/{id}/accept')
  Future<HttpResponse<dynamic>> acceptRequest(@Path('id') String id);

  @POST('/api/friends/requests/{id}/decline')
  Future<HttpResponse<dynamic>> declineRequest(@Path('id') String id);

  @DELETE('/api/friends/requests/{id}')
  Future<HttpResponse<dynamic>> cancelRequest(@Path('id') String id);

  /// q ≥ 3 ký tự, tối đa 20 kết quả
  @GET('/api/friends/search')
  Future<HttpResponse<dynamic>> search(@Query('q') String q);

  @GET('/api/friends/relationship/{userId}')
  Future<HttpResponse<dynamic>> relationship(@Path('userId') String userId);

  @GET('/api/friends/blocks')
  Future<HttpResponse<dynamic>> listBlocks({
    @Query('page') int? page,
    @Query('limit') int? limit,
  });

  /// Body `{user_id}`; chặn kèm xoá bạn + huỷ lời mời 2 chiều
  @POST('/api/friends/blocks')
  Future<HttpResponse<dynamic>> block(@Body() Map<String, dynamic> body);

  @DELETE('/api/friends/blocks/{userId}')
  Future<HttpResponse<dynamic>> unblock(@Path('userId') String userId);

  @DELETE('/api/friends/{userId}')
  Future<HttpResponse<dynamic>> unfriend(@Path('userId') String userId);
}
