import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/presentation/payment/parent_payment_screen.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';
import 'package:study/features/parent/repository/parent_payment_repository_impl.dart';

class _Repo extends Mock implements ParentPaymentRepository {}

class _AuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

void main() {
  group('ParentPaymentScreen', () {
    late _AuthBloc authBloc;

    setUp(() {
      // Header cần AuthBloc
      authBloc = _AuthBloc();
      whenListen(
        authBloc,
        const Stream<AuthState>.empty(),
        initialState: AuthUnauthenticated(),
      );
    });

    Future<void> pumpScreen(
      WidgetTester tester,
      ParentPaymentRepository repo, {
      Locale locale = const Locale('vi'),
    }) async {
      await tester.pumpWidget(
        BlocProvider<AuthBloc>.value(
          value: authBloc,
          child: MaterialApp(
            locale: locale,
            supportedLocales: appSupportedLocales,
            localizationsDelegates: appLocalizationsDelegates,
            home: ParentPaymentScreen(repository: repo),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    _Repo realRepoWithChild() {
      final repo = _Repo();
      when(() => repo.isDemoMode).thenReturn(false);
      when(() => repo.isOnlinePaymentAvailable).thenReturn(false);
      when(repo.getChildren).thenAnswer(
        (_) async => [
          FamilyScopeChild.sample(id: 'c1', name: 'An', className: '6A'),
        ],
      );
      return repo;
    }

    testWidgets('should show unavailable state instead of all-paid', (
      tester,
    ) async {
      final repo = realRepoWithChild();
      when(
        () => repo.getPaymentSummary(
          childId: any(named: 'childId'),
          mockAllPaid: any(named: 'mockAllPaid'),
        ),
      ).thenThrow(const PaymentUnavailableException());

      await pumpScreen(tester, repo);

      expect(find.text('Thanh toán trực tuyến chưa khả dụng.'), findsOneWidget);
      expect(find.textContaining('Hoàn tất 100%'), findsNothing);
      expect(find.textContaining('Chưa có thông tin học phí'), findsNothing);
      expect(find.textContaining('DỮ LIỆU DEMO'), findsNothing);
      // Nút thanh toán bị khóa
      final payButton = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Thanh toán (chưa khả dụng)'),
      );
      expect(payButton.onPressed, isNull);
    });

    testWidgets('should render unavailable state in English for en locale', (
      tester,
    ) async {
      final repo = realRepoWithChild();
      when(
        () => repo.getPaymentSummary(
          childId: any(named: 'childId'),
          mockAllPaid: any(named: 'mockAllPaid'),
        ),
      ).thenThrow(const PaymentUnavailableException());

      await pumpScreen(tester, repo, locale: const Locale('en'));

      expect(find.text("Online payment isn't available yet."), findsOneWidget);
      expect(
        find.widgetWithText(FilledButton, 'Pay (unavailable)'),
        findsOneWidget,
      );
      expect(find.textContaining('chưa khả dụng'), findsNothing);
      expect(find.textContaining('học phí'), findsNothing);
    });

    testWidgets('should show retry error when invoice loading fails', (
      tester,
    ) async {
      final repo = realRepoWithChild();
      when(
        () => repo.getPaymentSummary(
          childId: any(named: 'childId'),
          mockAllPaid: any(named: 'mockAllPaid'),
        ),
      ).thenAnswer(
        (_) => ParentPaymentRepositoryImpl(
          enablePreviewFallback: true,
        ).getPaymentSummary(),
      );
      when(
        () => repo.getInvoices(
          childId: any(named: 'childId'),
          status: any(named: 'status'),
        ),
      ).thenThrow(DioException(requestOptions: RequestOptions()));

      await pumpScreen(tester, repo);

      expect(find.text('Không tải được dữ liệu học phí.'), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);
      expect(find.textContaining('Hoàn tất 100%'), findsNothing);
    });

    testWidgets('should label sample data as demo when preview enabled', (
      tester,
    ) async {
      final repo = ParentPaymentRepositoryImpl(enablePreviewFallback: true);

      await pumpScreen(tester, repo);

      expect(find.textContaining('DỮ LIỆU DEMO'), findsOneWidget);
    });
  });
}
