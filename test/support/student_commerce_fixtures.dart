import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/student/bloc/commerce/cart_cubit.dart';
import 'package:study/features/student/bloc/commerce/checkout_cubit.dart';
import 'package:study/features/student/bloc/commerce/voucher_hub_cubit.dart';
import 'package:study/features/student/data/commerce/commerce_api_client.dart';
import 'package:study/features/student/data/commerce/commerce_models.dart';
import 'package:study/features/student/data/commerce/commerce_repository.dart';
import 'package:study/features/student/presentation/commerce/cart/cart_screen.dart';
import 'package:study/features/student/presentation/commerce/checkout/order_confirm_screen.dart';
import 'package:study/features/student/presentation/commerce/vouchers/voucher_hub_screen.dart';
import 'package:study/features/student/presentation/learning/course_detail/lesson_trial_screen.dart';

// Dữ liệu fixture theo shape backend (cartDTO.go, payment.go)
const _course = {
  'id': 'course-1',
  'title': 'Lập trình Python cơ bản',
  'slug': 'python',
  'price': 1500000,
  'discount_price': 1200000,
  'level': 'beginner',
  'delivery_mode': 'cohort',
  'instructor_name': 'Thầy Huy',
  'total_duration_mins': 600,
  'total_lessons': 20,
  'average_rating': 4.8,
  'total_students': 1240,
};

const _voucher = {
  'id': 'v1',
  'code': 'FX30-K7QM',
  'name': 'Giảm 30%',
  'discount_unit': 'MONEY',
  'discount_method': 'PERCENT',
  'discount_percent': 30,
  'max_discount_money': 300000,
  'used_count': 0,
  'usage_limit': 0,
  'is_active': true,
  'first_order_only': false,
};

final _routes = <String, Object?>{
  'GET /api/cart/': {
    'data': {
      'items': [
        {
          'id': 'ci1',
          'course_id': 'course-1',
          'user_id': 'u1',
          'created_at': '2026-12-01T00:00:00Z',
          'class_id': null,
          'class_name': null,
          'course': _course,
        },
      ],
      'total': 1200000,
      'total_item': 1,
    },
  },
  'GET /api/vouchers/public': {
    'vouchers': [_voucher],
    'total_count': 1,
    'limit': 50,
    'offset': 0,
  },
  'GET /api/vouchers/me': {
    'vouchers': [
      {
        'id': 'uv1',
        'voucher_id': 'v1',
        'voucher': _voucher,
        'eligible': true,
        'ineligible_reason': '',
      },
    ],
    'total_count': 1,
    'limit': 50,
    'offset': 0,
  },
};

class _FixtureAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final body = _routes['${options.method} ${options.uri.path}'];
    return ResponseBody.fromString(
      jsonEncode(body ?? {'message': 'not found'}),
      body == null ? 404 : 200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// Repo giỏ hàng/voucher chạy trên adapter giả (không gọi mạng).
CommerceRepository createFixtureCommerceRepository() => CommerceRepository(
  CommerceApiClient(
    Dio(BaseOptions(baseUrl: 'https://fixture.test'))
      ..httpClientAdapter = _FixtureAdapter(),
  ),
);

List<BlocProvider> studentCommerceProviders(CommerceRepository repo) => [
  BlocProvider<CartCubit>(create: (_) => CartCubit(repo)..load()),
  BlocProvider<CheckoutCubit>(
    create: (_) => CheckoutCubit(
      repo,
      source: OrderSource.cart,
      lines: const [
        CheckoutLine(
          courseId: 'course-1',
          title: 'Lập trình Python cơ bản',
          price: 1200000,
          oldPrice: 1500000,
          classId: 'k1',
          className: 'PY-12',
        ),
      ],
    ),
  ),
  BlocProvider<VoucherHubCubit>(create: (_) => VoucherHubCubit(repo)..load()),
];

List<Widget> studentCommerceScreens() => const [
  CartScreen(),
  OrderConfirmScreen(),
  VoucherHubScreen(),
  LessonTrialScreen(
    lesson: LessonModel(
      id: 'l1',
      title: 'Python là gì?',
      isPreview: true,
      contents: [
        LessonContentModel(
          id: 'lc1',
          type: 'article',
          title: '',
          articleBody: '<p>Xin chào</p>',
        ),
      ],
    ),
  ),
];
