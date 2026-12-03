import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:study/features/student/data/commerce/commerce_api_client.dart';
import 'package:study/features/student/data/commerce/commerce_repository.dart';

/// Adapter giả theo "METHOD path": trả (status, body), ghi lại request.
class RouteAdapter implements HttpClientAdapter {
  final routes = <String, (int, Object?)>{};

  /// Route động theo request (vd phân trang theo offset/limit)
  final handlers = <String, (int, Object?) Function(RequestOptions)>{};
  final requests = <RequestOptions>[];

  void on(String method, String path, Object? body, {int status = 200}) =>
      routes['$method $path'] = (status, body);

  RequestOptions last(String method, String path) =>
      requests.lastWhere((r) => r.method == method && r.uri.path == path);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final key = '${options.method} ${options.uri.path}';
    final route = handlers[key]?.call(options) ?? routes[key];
    return ResponseBody.fromString(
      jsonEncode(route?.$2 ?? {'message': 'not mocked'}),
      route?.$1 ?? 599,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

(CommerceRepository, RouteAdapter) commerceRepo() {
  final adapter = RouteAdapter();
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
    ..httpClientAdapter = adapter;
  return (CommerceRepository(CommerceApiClient(dio)), adapter);
}

// Shape thật theo dto.CartItemResponseDTO (backend cartDTO.go)
Map<String, Object?> cartItemJson({
  String courseId = 'c1',
  String title = 'Python cơ bản',
  num price = 1500000,
  num? discount = 1200000,
  String mode = 'cohort',
  String? classId,
  String? className,
}) => {
  'id': 'ci-$courseId',
  'course_id': courseId,
  'user_id': 'u1',
  'created_at': '2026-12-01T10:00:00Z',
  'class_id': classId,
  'class_name': className,
  'course': {
    'id': courseId,
    'title': title,
    'slug': 'python',
    'thumbnail_url': 'https://cdn.test/$courseId.png',
    'price': price,
    'discount_price': ?discount,
    'level': 'beginner',
    'delivery_mode': mode,
    'instructor_name': 'Thầy Huy',
    'total_duration_mins': 600,
    'total_lessons': 20,
    'average_rating': 4.8,
    'total_students': 1240,
  },
};

// model.Voucher (backend payment.go)
Map<String, Object?> voucherJson({
  String id = 'v1',
  String code = 'FX30-K7QM',
  String method = 'PERCENT',
  String unit = 'MONEY',
  num? percent = 30,
  num? money,
  num? maxMoney = 300000,
  num? minMoney,
  String? endDate = '2099-12-31T16:59:59Z',
  bool active = true,
}) => {
  'id': id,
  'code': code,
  'name': 'Giảm 30%',
  'description': '',
  'discount_unit': unit,
  'discount_method': method,
  'discount_percent': ?percent,
  'discount_amount_money': ?money,
  'max_discount_money': ?maxMoney,
  'min_purchase_money': ?minMoney,
  'accept_all_payment_methods': true,
  'payment_methods_accepted': null,
  'used_count': 3,
  'usage_limit': 0,
  'usage_per_user': 1,
  'can_stack': false,
  'end_date': ?endDate,
  'is_active': active,
  'holders_only': false,
  'first_order_only': false,
  'created_at': '2026-11-01T00:00:00Z',
  'updated_at': '2026-11-01T00:00:00Z',
};
