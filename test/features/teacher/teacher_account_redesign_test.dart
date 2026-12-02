import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/teacher/data/stats_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/earnings/teacher_earnings_screen.dart';
import 'package:study/features/teacher/presentation/earnings/teacher_money_visibility.dart';
import 'package:study/features/teacher/presentation/earnings/teacher_wallet_detail_screen.dart';

// Ví giả: ghi lại request để kiểm endpoint huỷ
class _WalletApi extends TeacherApi {
  _WalletApi({this.open = false}) : super(dio: Dio());
  final bool open;
  final posts = <String>[];
  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    if (path == '/wallet/teacher/withdrawals') {
      return {
        'data': {
          'items': [
            {
              'id': 'w1',
              'amount': '200000',
              'status': 'pending',
              'created_at': '2026-12-02T08:00:00Z',
            },
          ],
        },
      };
    }
    if (path == '/wallet/teacher/transactions') {
      return {
        'data': {
          'transactions': [
            {
              'order_number': 'DH1',
              'course_name': 'Toán 9',
              'amount': '840000',
              'type': 'income',
              'created_at': '2026-12-01T08:00:00Z',
            },
          ],
        },
      };
    }
    return {
      'data': {
        'available_balance': '4850000',
        'total_earnings': '18400000',
        'total_paid_out': '13550000',
        'pending_withdrawal': open ? '200000' : '0',
        'min_withdrawal_amount': '100000',
        'has_open_withdrawal': open,
        'bank_name': 'Vietcombank',
        'bank_account_number': '0123456789',
        'bank_account_name': 'NGUYEN VAN AN',
      },
    };
  }

  @override
  Future<dynamic> post(String path, {dynamic data}) async {
    posts.add(path);
    return {'data': true};
  }
}

Widget _app(Widget home) => MaterialApp(
  locale: const Locale('vi'),
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: home,
);

void main() {
  tearDown(TeacherMoneyVisibility.reset);

  group('TeacherEarningsScreen', () {
    testWidgets('should hide every amount by default and reveal on eye', (
      tester,
    ) async {
      await tester.pumpWidget(_app(TeacherEarningsScreen(api: _WalletApi())));
      await tester.pumpAndSettle();
      expect(find.textContaining('4.850.000'), findsNothing);
      expect(find.textContaining('840.000'), findsNothing);
      // Mức tối thiểu không phải số tiền riêng → luôn hiện
      expect(find.textContaining('100.000'), findsOneWidget);

      await tester.tap(find.byKey(const Key('teacher_money_eye')));
      await tester.pumpAndSettle();
      expect(find.text('4.850.000 ₫'), findsOneWidget);
      expect(find.textContaining('840.000'), findsOneWidget);
    });

    testWidgets('should block new withdrawal while a request is open', (
      tester,
    ) async {
      final api = _WalletApi(open: true);
      await tester.pumpWidget(_app(TeacherEarningsScreen(api: api)));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('teacher_earnings_withdraw')), findsNothing);
      expect(find.text('Có yêu cầu đang xử lý'), findsOneWidget);

      await tester.tap(find.byKey(const Key('teacher_earnings_cancel_open')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Huỷ yêu cầu'));
      await tester.pumpAndSettle();
      expect(api.posts, ['/wallet/teacher/withdrawals/w1/cancel']);
    });
  });

  group('TeacherWalletDetailScreen', () {
    testWidgets('should show cancel only for pending withdrawal', (
      tester,
    ) async {
      Widget detail(String status) => _app(
        TeacherWalletDetailScreen(
          api: _WalletApi(),
          withdrawal: true,
          row: {
            'id': 'w1',
            'amount': '300000',
            'status': status,
            'rejection_reason': 'Sai tên chủ tài khoản',
          },
        ),
      );
      await tester.pumpWidget(detail('pending'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('teacher_wallet_cancel_request')),
        findsOneWidget,
      );

      await tester.pumpWidget(detail('rejected'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('teacher_wallet_cancel_request')),
        findsNothing,
      );
      expect(find.textContaining('Sai tên chủ tài khoản'), findsOneWidget);
    });
  });

  group('TeacherQuizStats', () {
    test('mostWrong should sort by wrong rate and skip unanswered', () {
      const stats = TeacherQuizStats(
        title: 'Quiz',
        totalAttempts: 3,
        averageScore: 7,
        passRate: 80,
        questions: [
          TeacherQuestionStat(
            index: 1,
            content: 'a',
            attempts: 3,
            wrongRate: .2,
            firstTryCorrectRate: .8,
          ),
          TeacherQuestionStat(
            index: 2,
            content: 'b',
            attempts: 0,
            wrongRate: 0,
            firstTryCorrectRate: 0,
          ),
          TeacherQuestionStat(
            index: 3,
            content: 'c',
            attempts: 3,
            wrongRate: .6,
            firstTryCorrectRate: .3,
          ),
        ],
      );
      expect(stats.mostWrong.map((q) => q.index), [3, 1]);
    });
  });
}
