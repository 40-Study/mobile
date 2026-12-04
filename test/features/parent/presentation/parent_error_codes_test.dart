import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/presentation/attendance/child_records_common.dart';
import 'package:study/features/parent/presentation/children/parent_link_messages.dart';
import 'package:study/features/parent/presentation/payment/checkout/parent_checkout_messages.dart';
import 'package:study/features/parent/repository/parent_payment_repository_impl.dart';
import 'package:study/l10n/app_localizations.dart';

import '../support/fake_parent_api.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('vi'));

  ServerFailure server(String code, {String? message, int status = 409}) =>
      ServerFailure(code: code, statusCode: status, message: message);

  test('ERR_CLASS_ARCHIVED should have its own absence message', () {
    expect(
      childRecordsFailureText(
        l10n,
        server('ERR_CLASS_ARCHIVED'),
        action: ChildRecordsAction.submit,
      ),
      l10n.parentP2ErrorClassArchived,
    );
  });

  test('absence codes from backend PR #245 should map to l10n', () {
    String text(String code, int status, ChildRecordsAction action) =>
        childRecordsFailureText(
          l10n,
          server(code, status: status, message: 'raw'),
          action: action,
        );
    expect(
      text('ERR_SESSION_ALREADY_STARTED', 422, ChildRecordsAction.submit),
      l10n.parentP2ErrorSessionStarted,
    );
    expect(
      text('ERR_ABSENCE_NOT_REQUESTER', 403, ChildRecordsAction.cancel),
      l10n.parentP2ErrorNotRequester,
    );
    expect(
      text('ERR_ABSENCE_CONFIRM_REQUIRED', 409, ChildRecordsAction.submit),
      l10n.parentP2ErrorConfirmRequired,
    );
    // Câu riêng, không rơi về câu chung
    for (final key in [
      l10n.parentP2ErrorSessionStarted,
      l10n.parentP2ErrorNotRequester,
      l10n.parentP2ErrorConfirmRequired,
    ]) {
      expect(key, isNot(l10n.parentP2ErrorSubmit));
      expect(key, isNot(l10n.parentP2ErrorCancel));
    }
  });

  test('ERR_IDEMPOTENCY_MISMATCH should have its own checkout message', () {
    expect(
      parentCheckoutFailureText(l10n, server('ERR_IDEMPOTENCY_MISMATCH')),
      l10n.parentBuyErrorIdempotencyMismatch,
    );
  });

  test('LINK_REQUEST_COOLDOWN should show when sending is allowed again', () {
    final failure = server(
      'LINK_REQUEST_COOLDOWN',
      message:
          'Con đã từ chối hoặc huỷ liên kết gần đây. '
          'Bạn có thể gửi lại yêu cầu sau 05/12/2026 14:30.',
    );
    expect(parentLinkCooldownRetryAt(failure), '05/12/2026 14:30');
    expect(
      l10n.parentLinkCooldownUntil('05/12/2026 14:30'),
      contains('05/12/2026 14:30'),
    );
    // Không có giờ → giữ câu cooldown chung
    expect(parentLinkCooldownRetryAt(server('LINK_REQUEST_COOLDOWN')), isNull);
  });

  test('receipt 409 should keep ERR_RECEIPT_NOT_AVAILABLE from byte body', () {
    final adapter = FakeParentAdapter(
      (_) => error(409, 'ERR_RECEIPT_NOT_AVAILABLE'),
    );
    final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = adapter;
    final repo = ParentPaymentRepositoryImpl(
      dio: dio,
      enablePreviewFallback: false,
    );

    expect(
      repo
          .getReceipt('c1', 'o1')
          .then((r) => (r.errorOrNull as ServerFailure?)?.code),
      completion('ERR_RECEIPT_NOT_AVAILABLE'),
    );
  });
}
