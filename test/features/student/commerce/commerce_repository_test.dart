import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/data/commerce/commerce_models.dart';
import 'package:study/features/student/data/commerce/commerce_repository.dart';

import 'commerce_fakes.dart';

void main() {
  group('CommerceRepository', () {
    test('should parse cart items with class and effective price', () async {
      final (repo, http) = commerceRepo();
      http.on('GET', '/api/cart/', {
        'message': 'Cart retrieved successfully',
        'data': {
          'items': [
            cartItemJson(classId: 'k1', className: 'PY-12'),
            cartItemJson(courseId: 'c2', mode: 'cohort', discount: null),
            cartItemJson(courseId: 'c3', mode: 'self_paced', price: 890000),
          ],
          'total': 3590000,
          'total_item': 3,
        },
      });
      final counts = <int>[];
      repo.cartCountChanges.listen(counts.add);

      final cart = (await repo.getCart()).valueOrNull!;
      await Future<void>.delayed(Duration.zero);

      expect(cart.items, hasLength(3));
      expect(cart.total, 3590000);
      expect(cart.items[0].className, 'PY-12');
      expect(cart.items[0].course.effectivePrice, 1200000);
      expect(cart.items[0].needsClass, isFalse);
      expect(cart.items[1].needsClass, isTrue);
      expect(cart.items[2].needsClass, isFalse);
      expect(counts, [3]);
    });

    test('should forget cart count on session reset', () async {
      final (repo, http) = commerceRepo();
      http.on('GET', '/api/cart/', {
        'data': {
          'items': [cartItemJson()],
          'total': 1200000,
          'total_item': 1,
        },
      });
      await repo.getCart();
      expect(repo.lastCartCount, 1);
      final counts = <int>[];
      repo.cartCountChanges.listen(counts.add);

      repo.resetSession();
      await Future<void>.delayed(Duration.zero);

      expect(repo.lastCartCount, isNull);
      expect(counts, [0]);
    });

    test(
      'should reset registered repository from clearCommerceSession',
      () async {
        final (repo, http) = commerceRepo();
        http.on('GET', '/api/cart/', {
          'data': {
            'items': [cartItemJson()],
            'total': 1200000,
            'total_item': 1,
          },
        });
        await repo.getCart();
        diContainer.registerSingleton<CommerceRepository>(repo);
        addTearDown(() => diContainer.unregister<CommerceRepository>());

        await clearCommerceSession();

        expect(repo.lastCartCount, isNull);
      },
    );

    test('should read empty cart when items is null', () async {
      final (repo, http) = commerceRepo();
      http.on('GET', '/api/cart/', {
        'data': {'items': null, 'total': 0, 'total_item': 0},
      });

      expect((await repo.getCart()).valueOrNull!.items, isEmpty);
    });

    test(
      'should treat normalized 409 ERR_CONFLICT already in cart as success',
      () async {
        final (repo, http) = commerceRepo();
        http
          ..on('POST', '/api/cart/', {
            'code': 'ERR_CONFLICT',
            'message': _conflictMessage,
            'error': 'course already in cart',
          }, status: 409)
          ..on('GET', '/api/cart/', {
            'data': {'items': <Object?>[], 'total': 0, 'total_item': 0},
          });

        expect((await repo.addToCart('c1')).isSuccess, isTrue);
      },
    );

    test('should flag normalized 409 already enrolled', () {
      const failure = ServerFailure(
        code: 'ERR_CONFLICT',
        message: _conflictMessage,
        statusCode: 409,
        detail: 'you are already enrolled in this course',
      );
      expect(isAlreadyEnrolled(failure), isTrue);
      expect(isAlreadyInCart(failure), isFalse);
    });

    test('should treat 409 already in cart as success', () async {
      final (repo, http) = commerceRepo();
      http
        ..on('POST', '/api/cart/', {
          'message': 'course already in cart',
        }, status: 409)
        ..on('GET', '/api/cart/', {
          'data': {'items': <Object?>[], 'total': 0, 'total_item': 0},
        });

      final result = await repo.addToCart('c1', classId: 'k1');

      expect(result.isSuccess, isTrue);
      expect(http.last('POST', '/api/cart/').data, {
        'course_id': 'c1',
        'class_id': 'k1',
      });
    });

    test('should keep class error code when add fails', () async {
      final (repo, http) = commerceRepo();
      http.on('POST', '/api/cart/', {
        'code': 'CLASS_FULL',
        'message': 'Lớp đã đủ chỗ',
        'course_id': 'c1',
      }, status: 409);

      final failure = (await repo.addToCart('c1', classId: 'k1')).errorOrNull;

      expect(failure, isA<ServerFailure>());
      expect(failure!.code, 'CLASS_FULL');
    });

    test('should send course_ids body when removing', () async {
      final (repo, http) = commerceRepo();
      http.on('DELETE', '/api/cart/', {'message': 'ok'});

      await repo.removeFromCart('c9');

      expect(http.last('DELETE', '/api/cart/').data, {
        'course_ids': ['c9'],
      });
    });

    test('should parse open classes from OpenClassDTO', () async {
      final (repo, http) = commerceRepo();
      http.on('GET', '/api/courses/c1/open-classes', {
        'data': [
          {
            'id': 'k1',
            'name': 'PY-12',
            'description': null,
            'start_date': '2026-12-09',
            'end_date': null,
            'max_students': 30,
            'student_count': 22,
            'seats_left': 8,
            'is_full': false,
            'organization_name': null,
            'teachers': [
              {'id': 't1', 'full_name': 'Cô Hà'},
            ],
            'schedules': [
              {
                'day_of_week': 2,
                'start_time': '19:00',
                'end_time': '20:30',
                'room': null,
                'effective_from': null,
                'effective_until': null,
              },
            ],
            'next_session': null,
            'is_member': false,
          },
          {
            'id': 'k2',
            'name': 'PY-09',
            'max_students': 20,
            'student_count': 20,
            'seats_left': 0,
            'is_full': true,
            'teachers': <Object?>[],
            'schedules': <Object?>[],
            'is_member': false,
          },
        ],
      });

      final classes = (await repo.openClasses('c1')).valueOrNull!;

      expect(classes.map((c) => c.id), ['k1', 'k2']);
      expect(classes[0].teachers, ['Cô Hà']);
      expect(classes[0].schedules.single.dayOfWeek, 2);
      expect(classes[0].startDate, DateTime(2026, 12, 9));
      expect(classes[0].selectable, isTrue);
      expect(classes[1].selectable, isFalse);
    });

    test('should parse saved vouchers including deleted voucher', () async {
      final (repo, http) = commerceRepo();
      http.on('GET', '/api/vouchers/me', {
        'vouchers': [
          {
            'id': 'uv1',
            'user_id': 'u1',
            'voucher_id': 'v1',
            'source': 'manual',
            'saved_at': '2026-12-01T00:00:00Z',
            'notes': '',
            'voucher': voucherJson(),
            'eligible': true,
            'ineligible_reason': '',
          },
          {
            'id': 'uv2',
            'user_id': 'u1',
            'voucher_id': 'v2',
            'source': 'manual',
            'saved_at': '2026-12-01T00:00:00Z',
            'notes': '',
            'eligible': false,
            'ineligible_reason': 'Mã không còn tồn tại',
          },
        ],
        'total_count': 2,
        'limit': 50,
        'offset': 0,
      });

      final page = (await repo.myVouchers()).valueOrNull!;

      expect(page.items[0].voucher!.code, 'FX30-K7QM');
      expect(page.items[0].ineligibleReason, isNull);
      expect(page.items[1].voucher, isNull);
      expect(page.items[1].ineligibleReason, 'Mã không còn tồn tại');
    });

    test(
      'should post order with class selections and idempotency key',
      () async {
        final (repo, http) = commerceRepo();
        http.on('POST', '/api/orders/', {
          'id': 'o1',
          'order_number': 'DH24120017',
          'subtotal': 2090000,
          'discount_amount': 300000,
          'tax_amount': 0,
          'total_amount': 1790000,
          'currency': 'VND',
          'status': 'pending',
          'items': <Object?>[],
          'created_at': '2026-12-02T12:00:00Z',
          'purchaser_id': 'u1',
          'beneficiary_user_id': 'u1',
        }, status: 201);

        final order = (await repo.createOrder(
          source: OrderSource.buyNow,
          courseIds: ['c1'],
          classSelections: [(courseId: 'c1', classId: 'k1')],
          idempotencyKey: 'key-1',
          couponCode: 'FX30-K7QM',
          note: '  ',
        )).valueOrNull!;

        expect(order, const CreatedOrder('o1', 'DH24120017', 1790000));
        expect(http.last('POST', '/api/orders/').data, {
          'source': 'buy_now',
          'course_ids': ['c1'],
          'class_selections': [
            {'course_id': 'c1', 'class_id': 'k1'},
          ],
          'coupon_code': 'FX30-K7QM',
          'idempotency_key': 'key-1',
        });
      },
    );
  });

  group('Voucher', () {
    test('should cap percent discount and floor like backend', () {
      final v = Voucher.parse(voucherJson());
      expect(v.discountFor(2090000), 300000);
      expect(v.discountFor(199999), 59999);
    });

    test('should clamp fixed discount to subtotal', () {
      final v = Voucher.parse(
        voucherJson(method: 'FIXED', percent: null, money: 50000),
      );
      expect(v.discountFor(30000), 30000);
    });

    test('should block min purchase, expired and point vouchers', () {
      final now = DateTime.utc(2026, 12, 3);
      expect(
        Voucher.parse(
          voucherJson(minMoney: 500000),
        ).blockAt(now, subtotal: 400000),
        VoucherBlock.minPurchase,
      );
      expect(
        Voucher.parse(
          voucherJson(endDate: '2026-11-30T00:00:00Z'),
        ).blockAt(now),
        VoucherBlock.expired,
      );
      expect(
        Voucher.parse(voucherJson(unit: 'POINT')).blockAt(now),
        VoucherBlock.pointUnit,
      );
      expect(Voucher.parse(voucherJson()).blockAt(now), isNull);
    });
  });
}

const _conflictMessage =
    'Thao tác xung đột với dữ liệu hiện có. Hãy tải lại rồi thử lại.';
