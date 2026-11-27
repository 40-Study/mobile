import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:retrofit/retrofit.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';
import 'package:study/features/parent/repository/parent_payment_repository_impl.dart';

class _Api extends Mock implements ParentHomeApiClient {}

HttpResponse<dynamic> _childrenResponse(List<Map<String, dynamic>> items) {
  final body = {'data': items};
  return HttpResponse<dynamic>(
    body,
    Response<dynamic>(requestOptions: RequestOptions(), data: body),
  );
}

void main() {
  group('ParentPaymentRepositoryImpl', () {
    late _Api api;

    setUp(() {
      api = _Api();
      when(
        () => api.getChildren(),
      ).thenThrow(DioException(requestOptions: RequestOptions()));
    });

    ParentPaymentRepositoryImpl repoWith({required bool preview}) =>
        ParentPaymentRepositoryImpl(
          apiClient: api,
          enablePreviewFallback: preview,
        );

    group('preview disabled', () {
      late ParentPaymentRepositoryImpl repo;

      setUp(() => repo = repoWith(preview: false));

      test('getChildren should rethrow API error', () {
        expect(repo.getChildren(), throwsA(isA<DioException>()));
      });

      test('should report online payment unavailable and not demo', () {
        expect(repo.isOnlinePaymentAvailable, isFalse);
        expect(repo.isDemoMode, isFalse);
      });

      test('submitPayment should throw PaymentUnavailableException', () {
        expect(
          repo.submitPayment(
            invoiceId: 'inv',
            method: PaymentMethodType.vietQr,
            idempotencyKey: 'k',
          ),
          throwsA(isA<PaymentUnavailableException>()),
        );
      });

      test('getPaymentSummary should throw PaymentUnavailableException', () {
        expect(
          repo.getPaymentSummary(childId: 'real-child'),
          throwsA(isA<PaymentUnavailableException>()),
        );
      });

      test('getInvoices should throw instead of returning sample invoices', () {
        expect(
          repo.getInvoices(childId: ParentPaymentRepositoryImpl.studentMinhId),
          throwsA(isA<PaymentUnavailableException>()),
        );
      });

      test('getInvoiceDetail should throw instead of sample invoice', () {
        expect(
          repo.getInvoiceDetail('inv-minh-toan-6'),
          throwsA(isA<PaymentUnavailableException>()),
        );
      });

      test('checkPaymentStatus should throw PaymentUnavailableException', () {
        expect(
          repo.checkPaymentStatus('TXN-1'),
          throwsA(isA<PaymentUnavailableException>()),
        );
      });

      test('getPaymentHistory should throw instead of sample receipts', () {
        expect(
          repo.getPaymentHistory(),
          throwsA(isA<PaymentUnavailableException>()),
        );
      });
    });

    group('preview enabled', () {
      late ParentPaymentRepositoryImpl repo;

      setUp(() => repo = repoWith(preview: true));

      test('getChildren should merge mock children', () async {
        final ids = (await repo.getChildren()).map((c) => c.id);
        expect(ids, contains(ParentPaymentRepositoryImpl.studentMinhId));
      });

      test('should flag data as demo', () {
        expect(repo.isDemoMode, isTrue);
      });

      test(
        'submitPayment should return demo pending without receipt',
        () async {
          final result = await repo.submitPayment(
            invoiceId: 'inv-minh-ly-7',
            method: PaymentMethodType.vietQr,
            idempotencyKey: 'k-1',
          );

          expect(result.isDemo, isTrue);
          expect(result.status, isNot(PaymentTransactionStatus.success));
          expect(result.receiptPdfUrl, isNull);
          expect(
            result.transactionId,
            startsWith(ParentPaymentRepositoryImpl.demoTransactionPrefix),
          );
          expect(result.idempotencyKey, 'k-1');
          expect(result.amount, 1100000.0);
        },
      );

      test('checkPaymentStatus should not report success', () async {
        final result = await repo.checkPaymentStatus('DEMO-1');

        expect(result.isDemo, isTrue);
        expect(result.status, isNot(PaymentTransactionStatus.success));
      });

      test('getInvoiceDetail should return null for unknown id', () async {
        expect(await repo.getInvoiceDetail('real-invoice-id'), isNull);
      });

      test('getPaymentSummary should throw for real child, not all-paid', () {
        expect(
          repo.getPaymentSummary(childId: 'real-child'),
          throwsA(isA<PaymentUnavailableException>()),
        );
      });

      test('getInvoices should throw for real child, not empty list', () {
        expect(
          repo.getInvoices(childId: 'real-child'),
          throwsA(isA<PaymentUnavailableException>()),
        );
      });

      test(
        'getPaymentSummary for all should throw when real children exist',
        () async {
          when(() => api.getChildren()).thenAnswer(
            (_) async => _childrenResponse([
              {'id': 'real-child', 'full_name': 'An'},
            ]),
          );

          final children = await repo.getChildren();
          expect(children.map((c) => c.id), ['real-child']);
          expect(
            repo.getPaymentSummary(),
            throwsA(isA<PaymentUnavailableException>()),
          );
        },
      );
    });
  });
}
