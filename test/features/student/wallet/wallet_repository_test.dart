import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/wallet/wallet_models.dart';
import 'package:study/features/student/data/wallet/wallet_repository.dart';

void main() {
  group('WalletRepository', () {
    late Dio dio;
    late WalletRepository repository;
    late List<RequestOptions> requests;
    Object? body;
    var status = 200;
    setUp(() {
      requests = [];
      status = 200;
      dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requests.add(options);
            if (status == 0) {
              handler.reject(
                DioException(
                  requestOptions: options,
                  type: DioExceptionType.connectionError,
                ),
              );
            } else if (status >= 400) {
              handler.reject(
                DioException(
                  requestOptions: options,
                  type: DioExceptionType.badResponse,
                  response: Response(
                    requestOptions: options,
                    data: body,
                    statusCode: status,
                  ),
                ),
              );
            } else {
              handler.resolve(
                Response(
                  requestOptions: options,
                  data: body,
                  statusCode: status,
                ),
              );
            }
          },
        ),
      );
      repository = WalletRepository(WalletApi(dio));
    });
    tearDown(() => dio.close());
    test('should use wallet envelope and exact balance', () async {
      body = {
        'data': {'balance': 123},
      };
      expect((await repository.balance()).valueOrNull, 123);
      expect(requests.single.path, '/api/coins/wallet');
    });
    test('should map paged transactions and skip malformed items', () async {
      body = {
        'data': {
          'transactions': [
            {'id': 'tx1', 'amount': -20, 'created_at': '2026-11-01T10:00:00Z'},
            {'id': 'broken'},
          ],
          'total_count': 22,
          'limit': 20,
        },
      };
      final page = (await repository.transactions(2)).valueOrNull!;
      expect(page.items.single.amount, -20);
      expect(page.total, 22);
      expect(requests.single.path, '/api/coins/wallet/transactions');
      expect(requests.single.queryParameters, {'page': 2, 'limit': 20});
    });
    test('should read reward list and send idempotent POST', () async {
      body = {
        'data': [
          {'id': 'r1', 'title': 'Gift', 'coin_cost': 50, 'stock': null},
          {'coin_cost': 'bad'},
        ],
      };
      expect((await repository.rewards()).valueOrNull!.single.cost, 50);
      expect(requests.last.path, '/api/coins/rewards');
      body = {
        'data': {'coin_balance': 7},
      };
      expect((await repository.redeem('r1', 'retry-key')).valueOrNull, 7);
      expect(requests.last.path, '/api/coins/rewards/r1/redeem');
      expect(requests.last.method, 'POST');
      expect(requests.last.headers['Idempotency-Key'], 'retry-key');
    });
    test('should keep a deleted voucher row with the server reason', () {
      final voucher = MyVoucher.tryParse({
        'id': 'uv1',
        'voucher': null,
        'eligible': false,
        'ineligible_reason': 'Mã giảm giá không còn tồn tại',
      })!;
      expect(voucher.code, isEmpty);
      expect(voucher.ineligibleReason, 'Mã giảm giá không còn tồn tại');
      expect(voucher.statusAt(DateTime(2026)), MyVoucherStatus.unavailable);
    });

    test('should read personal vouchers without admin lookups', () async {
      body = {
        'vouchers': [
          voucherJson(),
          {'id': 'missing'},
        ],
        'total_count': 21,
        'limit': 20,
      };
      final result = (await repository.vouchers(20)).valueOrNull!;
      expect(result.items.first.code, 'SAVE10');
      expect(result.items.first.discount, 10);
      // Dòng voucher gốc đã xoá vẫn giữ (không ẩn im lặng), không có mã
      expect(result.items, hasLength(2));
      expect(result.items.last.code, isEmpty);
      expect(requests.single.path, '/api/vouchers/me');
      expect(requests.single.queryParameters, {'offset': 20, 'limit': 20});
    });
    for (final code in [401, 404, 0, 409]) {
      test('should map HTTP/network error $code safely', () async {
        status = code;
        body = {
          'code': 'INSUFFICIENT_COINS',
          'message': 'private backend detail',
        };
        final failure = (await repository.redeem('r', 'k')).errorOrNull;
        if (code == 401) {
          expect(failure, isA<UnauthorizedFailure>());
        } else if (code == 0) {
          expect(failure, isA<NetworkFailure>());
        } else {
          expect(
            failure,
            isA<ServerFailure>().having((e) => e.statusCode, 'status', code),
          );
        }
        if (code == 409) expect(failure!.code, 'INSUFFICIENT_COINS');
      });
    }
    test(
      'should reject malformed page metadata instead of inventing totals',
      () async {
        body = {'vouchers': <Object?>[], 'total_count': 'bad', 'limit': 20};
        expect(
          (await repository.vouchers(0)).errorOrNull,
          isA<UnknownFailure>(),
        );
      },
    );
    test('should derive expired and server-ineligible voucher status', () {
      final json = voucherJson();
      final voucher = MyVoucher.tryParse(json)!;
      expect(voucher.statusAt(DateTime.utc(2026)), MyVoucherStatus.active);
      expect(voucher.statusAt(DateTime.utc(2028)), MyVoucherStatus.expired);
      json['eligible'] = false;
      expect(
        MyVoucher.tryParse(json)!.statusAt(DateTime.utc(2026)),
        MyVoucherStatus.unavailable,
      );
    });
  });
}

Map<String, dynamic> voucherJson() => {
  'id': 'uv1',
  'eligible': true,
  'voucher': {
    'code': 'SAVE10',
    'is_active': true,
    'discount_method': 'PERCENT',
    'discount_unit': 'MONEY',
    'discount_percent': '10',
    'end_date': '2027-12-31T00:00:00Z',
  },
};
