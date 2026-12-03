import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'account_api_client.g.dart';

@RestApi()
abstract class AccountApiClient {
  factory AccountApiClient(Dio dio, {String baseUrl}) = _AccountApiClient;

  /// Cài đặt riêng tư (UserPreferenceHandler.GetPrivacySettings)
  @GET('/api/preferences/privacy')
  Future<HttpResponse<dynamic>> getPrivacySettings();

  /// Chỉ gửi field đổi; server trả lại cả bộ đã lưu
  @PUT('/api/preferences/privacy')
  Future<HttpResponse<dynamic>> updatePrivacySettings(
    @Body() Map<String, dynamic> body,
  );
}
