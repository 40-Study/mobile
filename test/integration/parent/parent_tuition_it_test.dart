// IT: Retrofit/Dio thật + repository + cubit + màn Học phí; backend giả ở HTTP.
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';
import 'package:study/features/parent/presentation/payment/parent_payment_screen.dart';
import 'package:study/features/parent/repository/parent_payment_repository_impl.dart';

import '../student/support/student_it_harness.dart';

class _AuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

const _orders = '/api/parent/children/:id/orders';
final _now = DateTime(2026, 12, 1, 9);

// List dọc đang hiện (màn có thêm hàng chip cuộn ngang)
final _vertical = find.byWidgetPredicate(
  (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
);

Map<String, Object?> _order(
  String id,
  String course, {
  required String status,
  required String state,
  String? expiresAt,
  String? paidAt,
}) => {
  'id': id,
  'order_number': 'ORD-$id',
  'subtotal': '1500000',
  'discount_amount': '100000',
  'total_amount': '1400000',
  'currency': 'VND',
  'status': status,
  'payment_state': state,
  'items': [
    {
      'id': 'it-$id',
      'course_id': 'c',
      'course_name': course,
      'price': '1500000',
      'discount_amount': '100000',
      'final_price': '1400000',
      'class_id': null,
      'class_name': 'Lớp Toán tối thứ 3 nhóm nâng cao',
    },
  ],
  'created_at': '2026-11-30T02:00:00Z',
  'expires_at': ?expiresAt,
  'paid_at': ?paidAt,
};

void main() {
  late FakeBackend backend;
  late _AuthBloc auth;

  setUp(() {
    backend = FakeBackend()
      ..reply(
        'GET',
        '/api/me/children',
        200,
        ok([
          {'id': 'kid-1', 'full_name': 'Nguyễn Văn An'},
          {'id': 'kid-2', 'full_name': 'Trần Thị Bình'},
        ]),
      )
      ..on(
        'GET',
        _orders,
        (r) => r.uri.path.contains('kid-2')
            ? (403, err('ERR_CHILD_PERMISSION_DENIED'))
            : r.queryParameters['page'] == 2
            ? (
                200,
                ok({
                  'orders': [
                    _order(
                      'old1',
                      'Hoá học 9',
                      status: 'cancelled',
                      state: 'failed',
                    ),
                  ],
                  'page': 2,
                  'total_pages': 2,
                }),
              )
            : (
                200,
                ok({
                  'orders': [
                    _order(
                      'p1',
                      'Toán nâng cao lớp 10 — luyện đề thi học kỳ',
                      status: 'processing',
                      state: 'pending',
                      expiresAt: '2026-12-02T09:00:00Z',
                    ),
                    _order(
                      'd1',
                      'Vật lý 10',
                      status: 'completed',
                      state: 'success',
                      paidAt: '2026-11-25T02:00:00Z',
                    ),
                  ],
                  'total_count': 3,
                  'page': 1,
                  'limit': 50,
                  'total_pages': 2,
                }),
              ),
      )
      ..on(
        'GET',
        '$_orders/:orderId',
        (r) => r.uri.path.endsWith('/d1')
            ? (
                200,
                ok(
                  _order(
                    'd1',
                    'Vật lý 10',
                    status: 'completed',
                    state: 'success',
                    paidAt: '2026-11-25T02:00:00Z',
                  ),
                ),
              )
            : (
                200,
                ok(
                  _order(
                    'p1',
                    'Toán nâng cao lớp 10 — luyện đề thi học kỳ',
                    status: 'processing',
                    state: 'pending',
                    expiresAt: '2026-12-02T09:00:00Z',
                  ),
                ),
              ),
      )
      ..reply(
        'GET',
        '$_orders/:orderId/payment-status',
        200,
        ok({
          'order_id': 'p1',
          'status': 'processing',
          'amount': '1400000',
          'reconciling': true,
          'payment_state': 'pending',
        }),
      )
      ..on('POST', '$_orders/:orderId/payment-intent', (r) {
        // Thiếu Idempotency-Key thì backend chặn như route thật
        if ((r.headers['Idempotency-Key'] as String?)?.isEmpty ?? true) {
          return (400, err('ERR_IDEMPOTENCY_KEY_REQUIRED'));
        }
        return (
          200,
          ok({
            'order_id': 'p1',
            'payment_code': 'PAY261201090000abcd1234',
            'amount': '1400000',
            'currency': 'VND',
            'expired_at': '2026-12-02T09:00:00Z',
            'bank_transfer_info': {
              'bank_name': 'MB Bank',
              'account_number': '0801234567890',
              'account_name': 'CTCP GIAO DUC 40STUDY',
              'content': '40STUDY PAY261201090000abcd1234',
            },
          }),
        );
      })
      ..reply(
        'POST',
        '$_orders/:orderId/check-payment',
        200,
        ok({
          'order_id': 'p1',
          'status': 'processing',
          'amount': '1400000',
          'payment_state': 'pending',
        }),
      );
    auth = _AuthBloc();
    whenListen(
      auth,
      const Stream<AuthState>.empty(),
      initialState: AuthUnauthenticated(),
    );
  });

  Widget app({
    Locale locale = const Locale('vi'),
    ThemeMode mode = ThemeMode.light,
  }) {
    final dio = fakeDio(backend);
    return BlocProvider<AuthBloc>.value(
      value: auth,
      child: studentApp(
        ParentPaymentScreen(
          repository: ParentPaymentRepositoryImpl(
            apiClient: ParentHomeApiClient(dio),
            dio: dio,
            enablePreviewFallback: false,
          ),
          clock: () => _now,
        ),
        locale: locale,
        themeMode: mode,
      ),
    );
  }

  // Cuộn list chính tới item rồi tap
  Future<void> tapInList(WidgetTester tester, String text) async {
    await tester.dragUntilVisible(
      find.text(text),
      _vertical.first,
      const Offset(0, -200),
    );
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  group('ParentPaymentScreen IT', () {
    testWidgets('should load real orders and pay in app with VietQR', (
      tester,
    ) async {
      setViewport(tester, const Size(390, 844));
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      // Tất cả con: kid-2 chặn quyền, kid-1 có đơn thật
      expect(
        find.text('Trần Thị Bình chưa bật quyền Học phí.'),
        findsOneWidget,
      );
      // v7: vùng đầu 3 số thay mục "Chờ thanh toán"
      expect(find.text('Đơn chờ'), findsOneWidget);
      expect(find.text('Thanh toán trên web'), findsNothing);

      await tapInList(tester, 'Vật lý 10');
      expect(find.text('ORD-d1'), findsOneWidget);
      expect(find.text('Tải biên lai'), findsOneWidget);
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();

      await tapInList(tester, 'Toán nâng cao lớp 10 — luyện đề thi học kỳ');
      expect(find.text('Đã chuyển thì đừng chuyển lại.'), findsOneWidget);
      await tester.tap(find.text('Mở lại mã QR'));
      await tester.pumpAndSettle();

      final intent = backend.callsTo(
        'POST',
        '$_orders/:orderId/payment-intent',
      );
      expect(intent, hasLength(1));
      expect(intent.single.headers['Idempotency-Key'], isNotEmpty);
      expect(intent.single.data, {'payment_method': 'bank_transfer'});
      expect(find.byKey(const Key('parent_payment_qr_image')), findsOneWidget);
      expect(find.text('40STUDY PAY261201090000abcd1234'), findsOneWidget);

      await tester.tap(find.text('Tôi đã chuyển khoản'));
      await tester.pumpAndSettle();
      expect(
        backend.callsTo('POST', '$_orders/:orderId/check-payment'),
        hasLength(1),
      );
      expect(find.textContaining('Chưa thấy giao dịch'), findsOneWidget);
      // Không poll: chưa tới 15s thì không gọi payment-status thêm
      final statusCalls = backend
          .callsTo('GET', '$_orders/:orderId/payment-status')
          .length;
      await tester.pump(const Duration(seconds: 10));
      expect(
        backend.callsTo('GET', '$_orders/:orderId/payment-status'),
        hasLength(statusCalls),
      );
      expectNoRenderErrors(tester);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('should page all orders beyond first page', (tester) async {
      setViewport(tester, const Size(390, 844));
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      await tapInList(tester, 'Lịch sử');
      expect(find.text('Hoá học 9'), findsNothing);
      await tester.scrollUntilVisible(
        find.text('Xem thêm'),
        200,
        scrollable: _vertical,
      );
      await tester.tap(find.text('Xem thêm'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Hoá học 9'),
        200,
        scrollable: _vertical,
      );
      expect(find.text('Hoá học 9'), findsOneWidget);
      final pages = backend
          .callsTo('GET', _orders)
          .map((r) => r.queryParameters['page'])
          .toList();
      expect(pages, contains(2));
      // kid-2 chặn quyền nên không gọi trong "Tất cả đơn"
      expect(
        backend
            .callsTo('GET', _orders)
            .where((r) => r.uri.path.contains('kid-2')),
        hasLength(1),
      );
      expectNoRenderErrors(tester);
    });

    testWidgets('should render without overflow across layouts', (
      tester,
    ) async {
      for (final width in [320.0, 390.0, 768.0, 1024.0]) {
        for (final scale in [1.0, 2.0]) {
          for (final mode in [ThemeMode.light, ThemeMode.dark]) {
            for (final locale in [const Locale('vi'), const Locale('en')]) {
              setViewport(tester, Size(width, 900), textScale: scale);
              await tester.pumpWidget(app(locale: locale, mode: mode));
              await tester.pumpAndSettle();
              expectNoRenderErrors(tester);

              await tapInList(tester, 'Vật lý 10');
              expectNoRenderErrors(tester);
              tester.state<NavigatorState>(find.byType(Navigator).first).pop();
              await tester.pumpAndSettle();
              // Reset cây widget giữa các tổ hợp
              await tester.pumpWidget(const SizedBox());
            }
          }
        }
      }
    });
  });
}
