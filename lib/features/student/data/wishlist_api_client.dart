import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'wishlist_api_client.g.dart';

/// Wishlist khóa học của user hiện tại, cùng contract với web (`/api/wishlist`).
@RestApi()
abstract class WishlistApiClient {
  factory WishlistApiClient(Dio dio, {String baseUrl}) = _WishlistApiClient;

  /// `{data: {items: [...], total_item}}`, chỉ khóa còn published
  @GET('/api/wishlist')
  Future<HttpResponse<dynamic>> getWishlist();

  /// `{data: {course_ids: [...] | null}}`
  @GET('/api/wishlist/ids')
  Future<HttpResponse<dynamic>> getWishlistIds();

  /// Body `{course_id}`; idempotent (201 lần đầu, 200 khi đã có)
  @POST('/api/wishlist')
  Future<HttpResponse<dynamic>> addToWishlist(
    @Body() Map<String, dynamic> body,
  );

  /// Idempotent, 200 kể cả khi chưa có trong wishlist
  @DELETE('/api/wishlist/{courseId}')
  Future<HttpResponse<dynamic>> removeFromWishlist(
    @Path('courseId') String courseId,
  );
}
