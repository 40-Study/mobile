import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'parent_invitation_api_client.g.dart';

/// Lời mời phụ huynh do con gửi (`/invitations/*`, phía phụ huynh).
@RestApi()
abstract class ParentInvitationApiClient {
  factory ParentInvitationApiClient(Dio dio, {String baseUrl}) =
      _ParentInvitationApiClient;

  @GET('/api/invitations/pending')
  Future<HttpResponse<dynamic>> getPending();

  /// body: {"action": "accept" | "reject"}
  @POST('/api/invitations/{id}/respond')
  Future<HttpResponse<dynamic>> respond(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );
}
