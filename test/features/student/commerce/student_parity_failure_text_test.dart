import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/models/quiz_model.dart';
import 'package:study/features/student/data/models/quiz_progress.dart';
import 'package:study/features/student/presentation/commerce/cart/commerce_ui.dart';
import 'package:study/features/student/presentation/learning/lesson_detail/widgets/lesson_exercise_section.dart';
import 'package:study/features/student/presentation/wallet/coins/coin_gift_screen.dart';
import 'package:study/l10n/app_localizations.dart';

// Mã lỗi backend #234 (order_service.go, coin_service.go) → câu riêng
void main() {
  final vi = lookupAppLocalizations(const Locale('vi'));

  group('commerceFailureText voucher codes', () {
    String text(String code) => commerceFailureText(
      vi,
      ServerFailure(code: code, statusCode: 400, message: 'invalid coupon'),
    );

    test('should map each coupon rejection code to its own text', () {
      expect(text('ERR_VOUCHER_NOT_FOUND'), vi.studentCheckoutVoucherNotFound);
      expect(text('ERR_VOUCHER_INACTIVE'), vi.studentCheckoutVoucherInactive);
      expect(
        text('ERR_VOUCHER_NOT_STARTED'),
        vi.studentCheckoutVoucherNotStarted,
      );
      expect(text('ERR_VOUCHER_EXPIRED'), vi.studentCheckoutVoucherExpired);
      expect(
        text('ERR_VOUCHER_MIN_PURCHASE'),
        vi.studentCheckoutVoucherMinNotMet,
      );
      expect(
        text('ERR_VOUCHER_PAYMENT_METHOD'),
        vi.studentCheckoutVoucherPaymentMethod,
      );
      expect(text('ERR_VOUCHER_USAGE_LIMIT'), vi.studentCheckoutVoucherUsedUp);
      expect(
        text('ERR_VOUCHER_USER_LIMIT'),
        vi.studentCheckoutVoucherUserLimit,
      );
      expect(
        text('ERR_VOUCHER_NOT_MONEY_UNIT'),
        vi.studentCheckoutVoucherPoints,
      );
      expect(
        text('ERR_VOUCHER_NOT_APPLICABLE'),
        vi.studentCheckoutVoucherNotApplicable,
      );
      expect(text('ERR_COUPON_INVALID'), vi.studentCheckoutVoucherInvalid);
    });

    test('should map 409 ERR_ALREADY_ENROLLED by code', () {
      expect(
        commerceFailureText(
          vi,
          const ServerFailure(code: 'ERR_ALREADY_ENROLLED', statusCode: 409),
        ),
        vi.studentCartAlreadyEnrolled,
      );
    });
  });

  group('coinGiftFailureText', () {
    test('should map gift error codes', () {
      expect(
        coinGiftFailureText(
          vi,
          const ServerFailure(code: 'ERR_GIFT_SELF', statusCode: 400),
        ),
        vi.studentCoinGiftSelf,
      );
      expect(
        coinGiftFailureText(
          vi,
          const ServerFailure(code: 'ERR_GIFT_INVALID_AMOUNT', statusCode: 400),
        ),
        vi.studentCoinGiftInvalidAmount,
      );
      expect(
        coinGiftFailureText(
          vi,
          const ServerFailure(
            code: 'ERR_INSUFFICIENT_BALANCE',
            statusCode: 400,
          ),
        ),
        vi.studentCoinGiftNotEnough,
      );
      expect(
        coinGiftFailureText(
          vi,
          const ServerFailure(code: 'ERR_NOT_FOUND', statusCode: 404),
        ),
        vi.studentCoinGiftReceiverNotFound,
      );
      expect(
        coinGiftFailureText(vi, const ServerFailure(statusCode: 500)),
        vi.studentCoinGiftFailed,
      );
    });

    test('should read code, not status or message', () {
      // 404 không mã (route sai) không phải "không tìm thấy người nhận"
      expect(
        coinGiftFailureText(
          vi,
          const ServerFailure(
            statusCode: 404,
            message: 'Không tìm thấy người nhận',
          ),
        ),
        vi.studentCoinGiftFailed,
      );
      expect(
        coinGiftFailureText(
          vi,
          const ServerFailure(
            code: 'ERR_GIFT_SELF',
            statusCode: 400,
            message: 'insufficient balance',
          ),
        ),
        vi.studentCoinGiftSelf,
      );
    });
  });

  group('voucherLookupFailureText', () {
    test('should map 404 ERR_NOT_FOUND to voucher not found', () {
      expect(
        voucherLookupFailureText(
          vi,
          const ServerFailure(code: 'ERR_NOT_FOUND', statusCode: 404),
        ),
        vi.studentCheckoutVoucherNotFound,
      );
    });

    test('should map first-order-only code', () {
      expect(
        voucherLookupFailureText(
          vi,
          const ServerFailure(
            code: 'VOUCHER_FIRST_ORDER_ONLY',
            statusCode: 409,
          ),
        ),
        vi.studentCheckoutVoucherFirstOrder,
      );
    });

    test('should not treat 404 without code as voucher not found', () {
      expect(
        voucherLookupFailureText(
          vi,
          const ServerFailure(
            statusCode: 404,
            message: 'Không tìm thấy voucher.',
          ),
        ),
        vi.errorUnknown,
      );
    });
  });

  group('quizAttemptsLeft', () {
    QuizAttemptSummary attempt(String id, QuizAttemptMode mode) =>
        QuizAttemptSummary(
          id: id,
          mode: mode,
          percentage: 40,
          isPassed: false,
          completedAt: DateTime(2026, 12, 1),
        );

    test('should read max_attempts and treat null as unlimited', () {
      final limited = QuizModel.fromJson({
        'id': 'q1',
        'title': 'Quiz',
        'max_attempts': 3,
      });
      final unlimited = QuizModel.fromJson({'id': 'q2', 'title': 'Quiz'});

      expect(limited.maxAttempts, 3);
      expect(unlimited.maxAttempts, isNull);
      expect(quizAttemptsLeft(unlimited, null), isNull);
      expect(quizAttemptsLeft(limited, null), 3);
    });

    test('should count only official attempts', () {
      const quiz = QuizModel(id: 'q1', title: 'Quiz', maxAttempts: 3);
      final progress = QuizProgress(
        quizId: 'q1',
        attempts: [
          attempt('a1', QuizAttemptMode.official),
          attempt('a2', QuizAttemptMode.practice),
          attempt('a3', QuizAttemptMode.official),
        ],
        isVerified: true,
      );

      expect(quizAttemptsLeft(quiz, progress), 1);
      expect(vi.studentQuizAttemptsLeft(1), 'Còn 1 lượt');
    });

    test('should not go below zero', () {
      const quiz = QuizModel(id: 'q1', title: 'Quiz', maxAttempts: 1);
      final progress = QuizProgress(
        quizId: 'q1',
        attempts: [
          attempt('a1', QuizAttemptMode.official),
          attempt('a2', QuizAttemptMode.official),
        ],
        isVerified: true,
      );

      expect(quizAttemptsLeft(quiz, progress), 0);
    });
  });
}
