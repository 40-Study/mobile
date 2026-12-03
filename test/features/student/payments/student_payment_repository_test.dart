import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/payments/student_payment_models.dart';
import 'package:study/features/student/data/payments/student_payment_repository.dart';

class _Adapter implements HttpClientAdapter {
  final calls = <RequestOptions>[];
  (int, Object) Function(RequestOptions) respond = (_) => (200, {});

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls.add(options);
    final (status, data) = respond(options);
    return ResponseBody.fromString(
      jsonEncode(data),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('StudentPaymentRepositoryImpl', () {
    late _Adapter adapter;
    late StudentPaymentRepositoryImpl repo;

    setUp(() {
      adapter = _Adapter();
      repo = StudentPaymentRepositoryImpl(
        Dio(BaseOptions(baseUrl: 'https://api.test'))
          ..httpClientAdapter = adapter,
      );
    });

    test(
      'createPaymentIntent should send method and parse qr_content JSON',
      () async {
        // Shape dto.PaymentIntentResponse + generateQRContent (payment_service.go)
        adapter.respond = (_) => (
          200,
          {
            'order_id': 'o1',
            'payment_code': 'PAY123',
            'qr_content': jsonEncode({
              'bank': 'MB Bank',
              'account': '0801234',
              'amount': '1790000',
              'content': '40STUDY PAY123',
              'order': 'DH1',
            }),
            'amount': 1790000,
            'currency': 'VND',
            'expired_at': '2026-12-03T10:15:00Z',
          },
        );
        final result = await repo.createPaymentIntent('o1', 'qr_transfer');
        final intent = result.valueOrNull!;
        expect(adapter.calls.single.path, '/api/orders/o1/payment-intent');
        expect(adapter.calls.single.data, {'payment_method': 'qr_transfer'});
        expect(intent.paymentCode, 'PAY123');
        expect(intent.amount, 1790000);
        expect(intent.bankName, 'MB Bank');
        expect(intent.accountNumber, '0801234');
        expect(intent.content, '40STUDY PAY123');
        expect(intent.expiresAt, DateTime.utc(2026, 12, 3, 10, 15).toLocal());
      },
    );

    test('createPaymentIntent should parse bank_transfer_info', () async {
      adapter.respond = (_) => (
        200,
        {
          'payment_code': 'PAY9',
          'bank_transfer_info': {
            'bank_name': 'MB Bank',
            'account_number': '999',
            'account_name': 'CTCP 40Study',
            'content': '40STUDY PAY9',
          },
          'amount': '45000',
          'expired_at': '2026-12-03T10:15:00Z',
        },
      );
      final intent = (await repo.createPaymentIntent(
        'o1',
        'bank_transfer',
      )).valueOrNull!;
      expect(intent.accountName, 'CTCP 40Study');
      expect(intent.amount, 45000);
    });

    test('createPaymentIntent should keep backend error code', () async {
      adapter.respond = (_) =>
          (409, {'code': 'ERR_ORDER_EXPIRED', 'message': 'x'});
      final f = (await repo.createPaymentIntent(
        'o1',
        'qr_transfer',
      )).errorOrNull;
      expect(f, isA<ServerFailure>());
      expect(f!.code, 'ERR_ORDER_EXPIRED');
    });

    test('checkPayment should map status and flags', () async {
      adapter.respond = (_) => (
        200,
        {
          'order_id': 'o1',
          'status': 'processing',
          'amount': 1,
          'bank_unavailable': true,
        },
      );
      final check = (await repo.checkPayment('o1')).valueOrNull!;
      expect(adapter.calls.single.method, 'POST');
      expect(adapter.calls.single.path, '/api/orders/o1/check-payment');
      expect(check.outcome, StudentPaymentOutcome.waiting);
      expect(check.bankUnavailable, isTrue);
    });

    test(
      'myOrders should pass status filter and parse OrderListResponse',
      () async {
        adapter.respond = (_) => (
          200,
          {
            'orders': [
              {
                'id': 'o1',
                'order_number': 'DH1',
                'subtotal': 100,
                'discount_amount': 10,
                'tax_amount': 0,
                'total_amount': 90,
                'currency': 'VND',
                'status': 'completed',
                'items': [
                  {
                    'id': 'i1',
                    'course_id': 'c1',
                    'course_name': 'Python',
                    'price': 100,
                    'discount_amount': 10,
                    'final_price': 90,
                    'class_id': null,
                    'class_name': null,
                  },
                ],
                'created_at': '2026-12-02T12:02:00Z',
                'purchaser_id': 'u',
                'beneficiary_user_id': 'u',
              },
            ],
            'total_count': 1,
            'page': 1,
            'limit': 20,
            'total_pages': 2,
          },
        );
        final page = (await repo.myOrders(status: 'completed')).valueOrNull!;
        expect(adapter.calls.single.path, '/api/orders/me');
        expect(adapter.calls.single.queryParameters['status'], 'completed');
        expect(page.hasMore, isTrue);
        final order = page.orders.single;
        expect(order.status, StudentOrderStatus.completed);
        expect(order.totalAmount, 90);
        expect(order.items.single.className, isNull);
      },
    );

    test(
      'coinPackages should read data list and drop invalid packages',
      () async {
        adapter.respond = (_) => (
          200,
          {
            'message': 'ok',
            'data': [
              {
                'id': 'p1',
                'name': '500',
                'coin_amount': 500,
                'bonus_amount': 50,
                'total_coins': 550,
                'price': 45000,
                'currency': 'VND',
                'discount_percent': 10,
                'is_featured': true,
              },
              {'id': 'bad', 'coin_amount': 0, 'price': 1},
            ],
          },
        );
        final list = (await repo.coinPackages()).valueOrNull!;
        expect(list.single.totalCoins, 550);
        expect(list.single.originalPrice, 50000);
      },
    );

    test(
      'createCoinPurchase should send bank_transfer and parse intent',
      () async {
        adapter.respond = (_) => (
          201,
          {
            'data': {
              'bank_transfer_info': {
                'bank_name': 'MB',
                'account_number': '1',
                'account_name': 'A',
                'content': '40STUDY C1',
              },
              'id': 'cp1',
              'user_id': 'u',
              'coin_amount': 500,
              'bonus_amount': 50,
              'price': 45000,
              'currency': 'VND',
              'status': 'PENDING',
              'payment_reference': 'C1',
              'created_at': '2026-12-02T12:00:00Z',
            },
          },
        );
        final p = (await repo.createCoinPurchase('p1')).valueOrNull!;
        expect(adapter.calls.single.data, {
          'package_id': 'p1',
          'payment_method': 'bank_transfer',
        });
        expect(p.status, CoinPurchaseStatus.pending);
        expect(p.intent?.paymentCode, 'C1');
        expect(p.intent?.content, '40STUDY C1');
      },
    );

    test('sendCoinGift should return sender balance', () async {
      adapter.respond = (_) => (
        200,
        {
          'data': {
            'sender_balance': 1150,
            'receiver_balance': 10,
            'amount': 100,
          },
        },
      );
      final balance = await repo.sendCoinGift(
        receiverId: 'u2',
        amount: 100,
        message: '  ',
      );
      expect(balance.valueOrNull, 1150);
      expect(adapter.calls.single.data, {'receiver_id': 'u2', 'amount': 100});
    });

    test('createPaymentIntent should fail when amount is missing', () async {
      adapter.respond = (_) =>
          (200, {'payment_code': 'PAY1', 'expired_at': '2026-12-03T10:15:00Z'});
      final result = await repo.createPaymentIntent('o1', 'qr_transfer');
      expect(result.isFailure, isTrue);
    });

    test('coin purchase without price should have no intent', () {
      final p = CoinPurchase.tryParse({
        'id': 'cp',
        'status': 'PENDING',
        'payment_reference': 'C1',
        'created_at': '2026-12-02T12:00:00Z',
      });
      expect(p, isNotNull);
      expect(p!.intent, isNull);
    });

    test(
      'hasRecentGift should match SPEND_GIFT to receiver since time',
      () async {
        adapter.respond = (_) => (
          200,
          {
            'data': {
              'transactions': [
                {
                  'type': 'SPEND_GIFT',
                  'amount': -100,
                  'reference_id': 'u2',
                  'created_at': '2026-12-03T10:00:30Z',
                },
              ],
            },
          },
        );
        final hit = await repo.hasRecentGift(
          receiverId: 'u2',
          amount: 100,
          since: DateTime.utc(2026, 12, 3, 10),
        );
        final miss = await repo.hasRecentGift(
          receiverId: 'u2',
          amount: 100,
          since: DateTime.utc(2026, 12, 3, 10, 5),
        );
        expect(hit.valueOrNull, isTrue);
        expect(miss.valueOrNull, isFalse);
        expect(adapter.calls.first.path, '/api/coins/wallet/transactions');
      },
    );
  });
}
