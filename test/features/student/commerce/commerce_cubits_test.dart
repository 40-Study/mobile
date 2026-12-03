import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/bloc/commerce/cart_cubit.dart';
import 'package:study/features/student/bloc/commerce/checkout_cubit.dart';
import 'package:study/features/student/bloc/commerce/voucher_hub_cubit.dart';
import 'package:study/features/student/data/commerce/commerce_models.dart';

import 'commerce_fakes.dart';

const _order = {
  'id': 'o1',
  'order_number': 'DH1',
  'total_amount': 900000,
  'items': <Object?>[],
};

void main() {
  group('CartCubit', () {
    test('should block checkout until cohort item has a class', () async {
      final (repo, http) = commerceRepo();
      http
        ..on('GET', '/api/cart/', {
          'data': {
            'items': [cartItemJson()],
            'total': 1200000,
            'total_item': 1,
          },
        })
        ..on('PUT', '/api/cart/c1/class', {
          'data': cartItemJson(classId: 'k1', className: 'PY-12'),
        });
      final cubit = CartCubit(repo);
      await cubit.load();
      expect(cubit.state.missingClass, 1);
      expect(cubit.state.canCheckout, isFalse);

      await cubit.setClass('c1', 'k1');

      expect(http.last('PUT', '/api/cart/c1/class').data, {'class_id': 'k1'});
      expect(cubit.state.items.single.className, 'PY-12');
      expect(cubit.state.canCheckout, isTrue);
      await cubit.close();
    });

    test('should drop item and recompute total after remove', () async {
      final (repo, http) = commerceRepo();
      http
        ..on('GET', '/api/cart/', {
          'data': {
            'items': [
              cartItemJson(mode: 'self_paced'),
              cartItemJson(courseId: 'c2', mode: 'self_paced', discount: null),
            ],
            'total': 2700000,
            'total_item': 2,
          },
        })
        ..on('DELETE', '/api/cart/', {'message': 'ok'});
      final cubit = CartCubit(repo);
      await cubit.load();

      await cubit.remove('c1');

      expect(cubit.state.items.map((i) => i.courseId), ['c2']);
      expect(cubit.state.total, 1500000);
      expect(cubit.state.notice, CartNotice.removed);
      await cubit.close();
    });
  });

  group('CheckoutCubit', () {
    const lines = [
      CheckoutLine(courseId: 'c1', title: 'A', price: 600000, classId: 'k1'),
      CheckoutLine(courseId: 'c2', title: 'B', price: 400000),
    ];

    test('should reject voucher below min purchase', () async {
      final (repo, http) = commerceRepo();
      http.on(
        'GET',
        '/api/vouchers/code/BIG',
        voucherJson(code: 'BIG', minMoney: 2000000),
      );
      final cubit = CheckoutCubit(repo, lines: lines, source: OrderSource.cart);

      await cubit.applyVoucher(' BIG ');

      expect(cubit.state.voucherCheck, VoucherCheck.invalid);
      expect(cubit.state.voucherBlock, VoucherBlock.minPurchase);
      expect(cubit.state.discount, 0);
      await cubit.close();
    });

    test('should apply voucher and send code with class selections', () async {
      final (repo, http) = commerceRepo();
      http
        ..on('GET', '/api/vouchers/code/FX30', voucherJson(code: 'FX30'))
        ..on('POST', '/api/orders/', _order, status: 201);
      final cubit = CheckoutCubit(
        repo,
        lines: lines,
        source: OrderSource.buyNow,
        newKey: () => 'k-1',
      );

      await cubit.applyVoucher('FX30');
      expect(cubit.state.discount, 300000);
      expect(cubit.state.total, 700000);
      await cubit.submit(note: 'hi');

      final body = http.last('POST', '/api/orders/').data as Map;
      expect(body['coupon_code'], 'FX30');
      expect(body['class_selections'], [
        {'course_id': 'c1', 'class_id': 'k1'},
      ]);
      expect(body['idempotency_key'], 'k-1');
      expect(cubit.state.order?.id, 'o1');
      await cubit.close();
    });

    test(
      'should reuse idempotency key unless backend hashed fields change',
      () async {
        final (repo, http) = commerceRepo();
        http
          ..on('POST', '/api/orders/', {
            'code': 'ERR_CREATE_ORDER',
            'message': 'x',
          }, status: 400)
          ..on('GET', '/api/vouchers/code/FX30', voucherJson(code: 'FX30'));
        var n = 0;
        final cubit = CheckoutCubit(
          repo,
          lines: lines,
          source: OrderSource.cart,
          newKey: () => 'key-${++n}',
        );

        await cubit.submit(note: 'a');
        expect(cubit.state.submitFailure?.code, 'ERR_CREATE_ORDER');
        await cubit.submit();
        // Ghi chú không nằm trong hash của backend → giữ key
        await cubit.submit(note: 'changed');
        await cubit.applyVoucher('FX30');
        await cubit.submit();

        final keys = http.requests
            .where((r) => r.uri.path == '/api/orders/')
            .map((r) => (r.data as Map)['idempotency_key'])
            .toList();
        expect(keys, ['key-1', 'key-1', 'key-1', 'key-2']);
        await cubit.close();
      },
    );
  });

  group('VoucherHubCubit', () {
    test('should mark public voucher saved after save', () async {
      final (repo, http) = commerceRepo();
      Map<String, Object?> page(List<Object?> items) => {
        'vouchers': items,
        'total_count': items.length,
        'limit': 50,
        'offset': 0,
      };
      http
        ..on('GET', '/api/vouchers/public', page([voucherJson()]))
        ..on('GET', '/api/vouchers/me', page([]))
        ..on('POST', '/api/vouchers/v1/save', {'id': 'uv1'}, status: 201);
      final cubit = VoucherHubCubit(repo);
      await cubit.load();
      expect(cubit.state.savedIds, isEmpty);

      http.on(
        'GET',
        '/api/vouchers/me',
        page([
          {
            'id': 'uv1',
            'voucher_id': 'v1',
            'voucher': voucherJson(),
            'eligible': true,
            'ineligible_reason': '',
          },
        ]),
      );
      await cubit.save('v1');

      expect(cubit.state.savedIds, {'v1'});
      expect(cubit.state.notice, VoucherHubNotice.saved);
      await cubit.close();
    });

    test('should load next pages by offset until total_count', () async {
      final (repo, http) = commerceRepo();
      Map<String, Object?> page(List<Object?> items, int total) => {
        'vouchers': items,
        'total_count': total,
        'limit': 50,
        'offset': 0,
      };
      Map<String, Object?> saved(String id) => {
        'id': 'u$id',
        'voucher_id': id,
        'voucher': voucherJson(id: id, code: 'C$id'),
        'eligible': true,
        'ineligible_reason': '',
      };
      http
        ..on(
          'GET',
          '/api/vouchers/public',
          page([voucherJson(id: 'a'), voucherJson(id: 'b')], 3),
        )
        ..on('GET', '/api/vouchers/me', page([saved('x')], 2));
      final cubit = VoucherHubCubit(repo);
      await cubit.load();
      expect(cubit.state.hasMore(VoucherHubTab.public), isTrue);
      expect(cubit.state.hasMore(VoucherHubTab.saved), isTrue);

      http
        ..on(
          'GET',
          '/api/vouchers/public',
          page([voucherJson(id: 'b'), voucherJson(id: 'c')], 3),
        )
        ..on('GET', '/api/vouchers/me', page([saved('y')], 2));
      await cubit.loadMore(VoucherHubTab.public);
      await cubit.loadMore(VoucherHubTab.saved);

      expect(cubit.state.publicVouchers.map((v) => v.id), ['a', 'b', 'c']);
      expect(cubit.state.saved.map((v) => v.voucherId), ['x', 'y']);
      expect(cubit.state.hasMore(VoucherHubTab.public), isFalse);
      expect(cubit.state.hasMore(VoucherHubTab.saved), isFalse);
      final offsets = http.requests
          .where((r) => r.uri.path == '/api/vouchers/public')
          .map((r) => r.uri.queryParameters['offset'])
          .toList();
      expect(offsets, ['0', '2']);
      expect(
        http.last('GET', '/api/vouchers/me').uri.queryParameters['offset'],
        '1',
      );

      // Đã hết trang thì không gọi thêm
      final before = http.requests.length;
      await cubit.loadMore(VoucherHubTab.public);
      expect(http.requests.length, before);
      await cubit.close();
    });
  });
}
