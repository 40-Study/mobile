import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';
import 'package:study/features/parent/repository/parent_payment_repository_impl.dart';

import '../../../integration/student/support/student_it_harness.dart';

const _ordersPath = '/api/parent/children/:id/orders';

Map<String, Object?> _orderJson({
  String id = 'o1',
  String status = 'pending',
  String paymentState = 'pending',
  Object total = '1400000.00',
  String? expiresAt = '2099-01-01T00:00:00Z',
}) => {
  'id': id,
  'order_number': 'ORD-$id',
  'subtotal': '1500000',
  'discount_amount': '100000',
  'tax_amount': '50000',
  'total_amount': total,
  'currency': 'VND',
  'status': status,
  'payment_state': paymentState,
  'items': [
    {
      'id': 'i1',
      'course_id': 'c1',
      'course_name': 'Toán 10',
      'price': '1500000',
      'discount_amount': '100000',
      'final_price': '1400000',
      'class_id': null,
      'class_name': '10A1',
    },
  ],
  'created_at': '2026-11-20T03:00:00Z',
  'expires_at': ?expiresAt,
};

void main() {
  group('ParentPaymentRepositoryImpl', () {
    late FakeBackend backend;

    ParentPaymentRepositoryImpl repo({bool preview = false}) {
      final dio = fakeDio(backend);
      return ParentPaymentRepositoryImpl(
        apiClient: ParentHomeApiClient(dio),
        dio: dio,
        enablePreviewFallback: preview,
      );
    }

    setUp(() => backend = FakeBackend());

    test('getChildOrders should parse decimal strings and items', () async {
      backend.reply(
        'GET',
        _ordersPath,
        200,
        ok({
          'orders': [_orderJson(), 'broken'],
          'total_count': 1,
          'page': 1,
          'limit': 50,
          'total_pages': 1,
        }),
      );

      final result = await repo().getChildOrders('kid-1', childName: 'An');

      final page = result.valueOrNull!;
      expect(page.orders, hasLength(1));
      final order = page.orders.single;
      expect(order.totalAmount, 1400000);
      expect(order.discountAmount, 100000);
      expect(order.taxAmount, 50000);
      expect(order.childId, 'kid-1');
      expect(order.childName, 'An');
      expect(order.items.single.className, '10A1');
      expect(order.status, ParentOrderStatus.pending);
      expect(order.paymentState, ParentPaymentState.pending);
      final call = backend.callsTo('GET', _ordersPath).single;
      expect(call.uri.path, '/api/parent/children/kid-1/orders');
      expect(call.queryParameters['limit'], 50);
    });

    test('getChildOrders should send status filter', () async {
      backend.reply('GET', _ordersPath, 200, ok({'orders': <Object>[]}));

      await repo().getChildOrders('kid-1', status: ParentOrderStatus.completed);

      expect(
        backend.callsTo('GET', _ordersPath).single.queryParameters['status'],
        'completed',
      );
    });

    test('getChildOrders should keep 403 permission code', () async {
      backend.reply(
        'GET',
        _ordersPath,
        403,
        err(kChildPaymentPermissionDeniedCode),
      );

      final failure = (await repo().getChildOrders('kid-1')).errorOrNull;

      expect(failure, isA<ServerFailure>());
      expect((failure! as ServerFailure).statusCode, 403);
      expect(failure.code, kChildPaymentPermissionDeniedCode);
    });

    test('getChildOrders should fail on malformed body', () async {
      backend.reply('GET', _ordersPath, 200, ok({'items': 'x'}));

      final result = await repo().getChildOrders('kid-1');

      expect(result.errorOrNull, isA<UnknownFailure>());
    });

    test('getChildOrder should hit order detail endpoint', () async {
      backend.reply(
        'GET',
        '$_ordersPath/:orderId',
        200,
        ok(_orderJson(id: 'o9', status: 'completed', paymentState: 'success')),
      );

      final result = await repo().getChildOrder('kid-1', 'o9');

      expect(result.valueOrNull?.id, 'o9');
      expect(result.valueOrNull?.isPaid, isTrue);
    });

    test('getPaymentStatus should parse reconciling flags', () async {
      backend.reply(
        'GET',
        '$_ordersPath/:orderId/payment-status',
        200,
        ok({
          'order_id': 'o1',
          'status': 'processing',
          'amount': '1400000',
          'reconciling': true,
          'payment_state': 'unknown',
        }),
      );

      final status = (await repo().getPaymentStatus(
        'kid-1',
        'o1',
      )).valueOrNull!;

      expect(status.reconciling, isTrue);
      expect(status.paymentState, ParentPaymentState.unknown);
      expect(status.amount, 1400000);
    });

    test(
      'createPaymentIntent should send Idempotency-Key and bank_transfer',
      () async {
        backend.reply(
          'POST',
          '$_ordersPath/:orderId/payment-intent',
          200,
          ok({
            'order_id': 'o1',
            'payment_code': 'PAY1',
            'amount': '1400000.00',
            'currency': 'VND',
            'expired_at': '2026-12-02T09:00:00Z',
            'bank_transfer_info': {
              'bank_name': 'MB Bank',
              'account_number': '0801',
              'account_name': '40STUDY',
              'content': '40STUDY PAY1',
            },
          }),
        );

        final result = await repo().createPaymentIntent(
          'kid-1',
          'o1',
          idempotencyKey: 'key-1',
        );

        final intent = result.valueOrNull!;
        expect(intent.amount, 1400000);
        expect(intent.accountNumber, '0801');
        expect(intent.content, '40STUDY PAY1');
        final req = backend.requests.single;
        expect(
          req.uri.path,
          '/api/parent/children/kid-1/orders/o1/payment-intent',
        );
        expect(req.headers['Idempotency-Key'], 'key-1');
        expect(req.data, {'payment_method': 'bank_transfer'});
      },
    );

    test('createPaymentIntent should keep backend error code', () async {
      backend.reply(
        'POST',
        '$_ordersPath/:orderId/payment-intent',
        409,
        err('ERR_ORDER_EXPIRED'),
      );

      final result = await repo().createPaymentIntent(
        'kid-1',
        'o1',
        idempotencyKey: 'key-1',
      );

      final failure = result.errorOrNull;
      expect(failure, isA<ServerFailure>());
      expect((failure! as ServerFailure).code, 'ERR_ORDER_EXPIRED');
    });

    test('checkPayment should POST check-payment and parse status', () async {
      backend.reply(
        'POST',
        '$_ordersPath/:orderId/check-payment',
        200,
        ok({
          'order_id': 'o1',
          'status': 'completed',
          'payment_state': 'success',
          'amount': '1400000',
        }),
      );

      final result = await repo().checkPayment('kid-1', 'o1');

      expect(result.valueOrNull!.paymentState, ParentPaymentState.success);
      expect(backend.requests.single.method, 'POST');
    });

    test('getChildren should return failure when preview disabled', () async {
      backend.failNetwork('GET', '/api/me/children');

      final result = await repo().getChildren();

      expect(result.errorOrNull, isA<NetworkFailure>());
    });

    test(
      'getChildren should not invent children when preview disabled',
      () async {
        backend.reply('GET', '/api/me/children', 200, ok(<Object>[]));
        final r = repo();

        final result = await r.getChildren();

        expect(result.valueOrNull, isEmpty);
        expect(r.isDemoMode, isFalse);
      },
    );

    test('getChildren should use demo children only in preview', () async {
      backend.reply('GET', '/api/me/children', 200, ok(<Object>[]));
      final r = repo(preview: true);

      final children = (await r.getChildren()).valueOrNull!;
      final orders = await r.getChildOrders(children.first.id);

      expect(r.isDemoMode, isTrue);
      expect(orders.valueOrNull!.orders, isNotEmpty);
      // Demo không gọi API đơn
      expect(backend.callsTo('GET', _ordersPath), isEmpty);
    });

    test('should call real API for real child even in preview', () async {
      backend
        ..reply(
          'GET',
          '/api/me/children',
          200,
          ok([
            {'id': 'real-kid', 'full_name': 'An'},
          ]),
        )
        ..reply('GET', _ordersPath, 200, ok({'orders': <Object>[]}));
      final r = repo(preview: true);

      await r.getChildren();
      final orders = await r.getChildOrders('real-kid');

      expect(r.isDemoMode, isFalse);
      expect(orders.valueOrNull!.orders, isEmpty);
      expect(backend.callsTo('GET', _ordersPath), hasLength(1));
    });
  });

  group('ParentTuitionSummary', () {
    final now = DateTime(2026, 12);
    ParentChildOrder order(
      String id,
      ParentOrderStatus status,
      ParentPaymentState state, {
      double total = 100,
      DateTime? expiresAt,
    }) => ParentChildOrder(
      id: id,
      orderNumber: id,
      childId: 'k',
      status: status,
      paymentState: state,
      totalAmount: total,
      createdAt: now,
      expiresAt: expiresAt,
    );

    test('should split paid, pending and overdue orders', () {
      final summary = ParentTuitionSummary.fromOrders([
        order('a', ParentOrderStatus.completed, ParentPaymentState.success),
        order(
          'b',
          ParentOrderStatus.pending,
          ParentPaymentState.pending,
          total: 200,
          expiresAt: now.add(const Duration(hours: 1)),
        ),
        // pending nhưng đã qua hạn giữ chỗ → quá hạn
        order(
          'c',
          ParentOrderStatus.pending,
          ParentPaymentState.pending,
          total: 300,
          expiresAt: now.subtract(const Duration(hours: 1)),
        ),
        order('d', ParentOrderStatus.expired, ParentPaymentState.failed),
        order('e', ParentOrderStatus.cancelled, ParentPaymentState.failed),
        // Đang đối soát → vẫn là chờ thanh toán
        order(
          'g',
          ParentOrderStatus.processing,
          ParentPaymentState.unknown,
          total: 50,
        ),
        order('f', ParentOrderStatus.refunded, ParentPaymentState.success),
      ], now);

      expect(summary.paidCount, 1);
      expect(summary.paidAmount, 100);
      expect(summary.pendingCount, 2);
      expect(summary.pendingAmount, 250);
      expect(summary.reconcilingCount, 1);
      // Đơn expired coi như huỷ, chỉ pending quá hạn mới là "quá hạn"
      expect(summary.overdueCount, 1);
      expect(summary.overdueAmount, 300);
    });
  });
}
