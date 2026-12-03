import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:network_image_mock/network_image_mock.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/student/bloc/commerce/cart_cubit.dart';
import 'package:study/features/student/bloc/commerce/voucher_hub_cubit.dart';
import 'package:study/features/student/presentation/commerce/cart/cart_screen.dart';
import 'package:study/features/student/presentation/commerce/vouchers/voucher_hub_screen.dart';
import 'package:study/ui/components/components.dart';

import 'commerce_fakes.dart';

Widget _app(Widget child) => MaterialApp(
  locale: const Locale('vi'),
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: child,
);

void main() {
  group('CartScreen', () {
    testWidgets('should block checkout until a class is chosen', (
      tester,
    ) async {
      final (repo, http) = commerceRepo();
      http.on('GET', '/api/cart/', {
        'data': {
          'items': [
            cartItemJson(),
            cartItemJson(courseId: 'c2', mode: 'self_paced', title: 'Toán 9'),
          ],
          'total': 2700000,
          'total_item': 2,
        },
      });
      await mockNetworkImagesFor(() async {
        await tester.pumpWidget(
          _app(
            BlocProvider(
              create: (_) => CartCubit(repo)..load(),
              child: const CartScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
      });

      expect(find.text('Giỏ hàng (2)'), findsOneWidget);
      expect(find.text('Chưa chọn lớp'), findsOneWidget);
      expect(find.text('Tự học'), findsOneWidget);
      expect(find.text('Chọn lớp cho 1 khoá'), findsOneWidget);
      final button = tester.widget<AppButton>(
        find.byKey(const Key('cart_checkout')),
      );
      expect(button.onPressed, isNull);
    });
  });

  group('VoucherHubScreen', () {
    testWidgets('should show save on public and count on saved tab', (
      tester,
    ) async {
      final (repo, http) = commerceRepo();
      Map<String, Object?> page(List<Object?> items) => {
        'vouchers': items,
        'total_count': items.length,
        'limit': 50,
        'offset': 0,
      };
      http
        ..on(
          'GET',
          '/api/vouchers/public',
          page([voucherJson(), voucherJson(id: 'v2', code: 'NEW50')]),
        )
        ..on(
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
      await tester.pumpWidget(
        _app(
          BlocProvider(
            create: (_) => VoucherHubCubit(repo)..load(),
            child: const VoucherHubScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Đã lưu (1)'), findsOneWidget);
      expect(find.text('30%'), findsNWidgets(2));
      expect(find.text('tối đa 300K'), findsNWidgets(2));
      // v1 đã lưu, chỉ v2 còn nút Lưu
      expect(find.widgetWithText(AppButton, 'Lưu'), findsOneWidget);

      await tester.tap(find.text('Đã lưu (1)'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppButton, 'Dùng ngay'), findsOneWidget);
    });

    testWidgets('should append next page when tapping load more', (
      tester,
    ) async {
      final (repo, http) = commerceRepo();
      Map<String, Object?> page(List<Object?> items) => {
        'vouchers': items,
        'total_count': 2,
        'limit': 50,
        'offset': 0,
      };
      http
        ..on('GET', '/api/vouchers/public', page([voucherJson()]))
        ..on('GET', '/api/vouchers/me', {
          'vouchers': <Object?>[],
          'total_count': 0,
          'limit': 50,
          'offset': 0,
        });
      await tester.pumpWidget(
        _app(
          BlocProvider(
            create: (_) => VoucherHubCubit(repo)..load(),
            child: const VoucherHubScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('NEW50'), findsNothing);

      http.on(
        'GET',
        '/api/vouchers/public',
        page([voucherJson(id: 'v2', code: 'NEW50')]),
      );
      await tester.tap(find.byKey(const Key('voucher_public_more')));
      await tester.pumpAndSettle();

      expect(find.text('NEW50'), findsOneWidget);
      expect(find.byKey(const Key('voucher_public_more')), findsNothing);
    });
  });
}
