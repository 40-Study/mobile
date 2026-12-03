import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'commerce_api_client.g.dart';

/// Giỏ hàng, voucher, tạo đơn của học viên (backend `cart_router.go`,
/// `voucher_router.go`, `order_router.go`, `open_classes_router.go`).
@RestApi()
abstract class CommerceApiClient {
  factory CommerceApiClient(Dio dio, {String baseUrl}) = _CommerceApiClient;

  /// `{data: {items, total, total_item}}`
  @GET('/api/cart/')
  Future<HttpResponse<dynamic>> getCart();

  /// Body `{course_id, class_id?}`; 201 `{data: CartItem}`
  @POST('/api/cart/')
  Future<HttpResponse<dynamic>> addToCart(@Body() Map<String, dynamic> body);

  /// Body `{course_ids: [...]}`
  @DELETE('/api/cart/')
  Future<HttpResponse<dynamic>> removeFromCart(
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/api/cart/clear')
  Future<HttpResponse<dynamic>> clearCart();

  /// Body `{class_id}`; null = bỏ chọn lớp
  @PUT('/api/cart/{courseId}/class')
  Future<HttpResponse<dynamic>> setCartClass(
    @Path('courseId') String courseId,
    @Body() Map<String, dynamic> body,
  );

  /// `{data: [OpenClassDTO]}`
  @GET('/api/courses/{courseId}/open-classes')
  Future<HttpResponse<dynamic>> openClasses(@Path('courseId') String courseId);

  /// `{vouchers, total_count, limit, offset}` (không bọc `data`)
  @GET('/api/vouchers/public')
  Future<HttpResponse<dynamic>> publicVouchers({
    @Query('limit') int? limit,
    @Query('offset') int? offset,
  });

  /// `{vouchers: [UserVoucherView], total_count, limit, offset}`
  @GET('/api/vouchers/me')
  Future<HttpResponse<dynamic>> myVouchers({
    @Query('limit') int? limit,
    @Query('offset') int? offset,
  });

  /// Voucher thô (không bọc `data`); 404 khi không có / dành riêng
  @GET('/api/vouchers/code/{code}')
  Future<HttpResponse<dynamic>> voucherByCode(@Path('code') String code);

  @POST('/api/vouchers/{id}/save')
  Future<HttpResponse<dynamic>> saveVoucher(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/api/vouchers/{id}/save')
  Future<HttpResponse<dynamic>> unsaveVoucher(@Path('id') String id);

  /// 201 OrderResponse (không bọc `data`)
  @POST('/api/orders/')
  Future<HttpResponse<dynamic>> createOrder(@Body() Map<String, dynamic> body);
}
