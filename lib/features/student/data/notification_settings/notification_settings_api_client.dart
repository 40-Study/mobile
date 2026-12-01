import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'notification_settings_api_client.g.dart';

/// `/api/notifications/settings` (backend `notification_router.go`).
@RestApi()
abstract class NotificationSettingsApiClient {
  factory NotificationSettingsApiClient(Dio dio, {String baseUrl}) =
      _NotificationSettingsApiClient;

  /// `{data: NotificationSettingsResponseDTO}`; chưa lưu lần nào → mặc định
  @GET('/api/notifications/settings')
  Future<HttpResponse<dynamic>> getSettings();

  /// Body partial (field nào không gửi thì giữ nguyên), trả lại đủ settings
  @PUT('/api/notifications/settings')
  Future<HttpResponse<dynamic>> updateSettings(
    @Body() Map<String, dynamic> body,
  );
}
