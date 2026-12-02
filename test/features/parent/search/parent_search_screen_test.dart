import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_cubit.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/presentation/learning/class_detail/parent_class_detail_screen.dart';
import 'package:study/features/parent/presentation/payment/order_detail/parent_order_detail_screen.dart';
import 'package:study/features/parent/presentation/search/parent_search_screen.dart';
import 'package:study/features/student/data/search_history_storage.dart';

import 'parent_search_test_data.dart';

void main() {
  group('ParentSearchScreen', () {
    late MockParentLearningRepository learning;
    late MockParentPaymentRepository payment;
    late SharedPreferences prefs;
    late ParentChildScopeCubit scope;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      learning = MockParentLearningRepository();
      payment = MockParentPaymentRepository();
      stubParentData(learning, payment);
      when(
        () => learning.getClassDetail(any(), childId: any(named: 'childId')),
      ).thenAnswer((_) async => null);
      when(() => payment.isDemoMode).thenReturn(false);
      // Màn chi tiết đơn tải lại đơn: treo ở trạng thái tải
      when(
        () => payment.getChildOrder(
          any(),
          any(),
          childName: any(named: 'childName'),
        ),
      ).thenAnswer((_) => Completer<ApiResult<ParentChildOrder>>().future);
      scope = ParentChildScopeCubit()
        ..childrenLoaded([minh, huy])
        ..childSelected('c1');
    });

    tearDown(() => scope.close());

    Future<void> pump(WidgetTester tester) async {
      await tester.pumpWidget(
        BlocProvider.value(
          value: scope,
          child: MaterialApp(
            locale: const Locale('vi'),
            supportedLocales: appSupportedLocales,
            localizationsDelegates: appLocalizationsDelegates,
            home: ParentSearchScreen(
              learningRepository: learning,
              paymentRepository: payment,
              historyStorage: SearchHistoryStorage(prefs),
              debounce: Duration.zero,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> search(WidgetTester tester, String q) async {
      await tester.enterText(find.byKey(const Key('parent_search_field')), q);
      await tester.pump();
      await tester.pumpAndSettle();
    }

    testWidgets('should group results by kind with child name', (tester) async {
      await pump(tester);
      await search(tester, 'toan');

      expect(find.text('Lớp'), findsWidgets);
      expect(find.text('Toán 9A'), findsOneWidget);
      expect(find.text('Minh Anh · Thầy Minh'), findsOneWidget);
      expect(find.text('Hình học tuần 12'), findsOneWidget);
      expect(find.text('Luyện thi vào 10 – Toán'), findsOneWidget);
    });

    testWidgets('should filter by chip', (tester) async {
      await pump(tester);
      await search(tester, 'toan');
      await tester.tap(find.byKey(const Key('parent_search_filter_courses')));
      await tester.pumpAndSettle();

      expect(find.text('Toán 9A'), findsNothing);
      expect(find.text('Luyện thi vào 10 – Toán'), findsOneWidget);
    });

    testWidgets('should show empty state when nothing matches', (tester) async {
      await pump(tester);
      await search(tester, 'Hoá học');

      expect(find.text('Không có kết quả'), findsOneWidget);
    });

    testWidgets('should show recent searches and clear them', (tester) async {
      await pump(tester);
      await tester.enterText(
        find.byKey(const Key('parent_search_field')),
        'DH2412',
      );
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(find.text('DH24120017'), findsOneWidget);

      await tester.tap(find.byKey(const Key('parent_search_clear_query')));
      await tester.pumpAndSettle();
      expect(find.text('Gần đây'), findsOneWidget);
      expect(find.text('DH2412'), findsOneWidget);

      await tester.tap(find.byKey(const Key('parent_search_clear_recent')));
      await tester.pumpAndSettle();
      expect(find.text('Gần đây'), findsNothing);
      expect(find.text('DH2412'), findsNothing);
    });

    testWidgets('should rerun a recent search when tapped', (tester) async {
      await pump(tester);
      await tester.enterText(
        find.byKey(const Key('parent_search_field')),
        'tiếng',
      );
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('parent_search_clear_query')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('tiếng'));
      await tester.pumpAndSettle();
      expect(find.text('Tiếng Anh 6'), findsOneWidget);
    });

    testWidgets('should select the child and open class detail', (
      tester,
    ) async {
      await pump(tester);
      await search(tester, 'tiếng anh');
      await tester.tap(find.text('Tiếng Anh 6'));
      await tester.pumpAndSettle();

      expect(scope.state.selectedChildId, 'c2');
      final screen = tester.widget<ParentClassDetailScreen>(
        find.byType(ParentClassDetailScreen),
      );
      expect(screen.classId, 'k2');
      expect(screen.childId, 'c2');
    });

    testWidgets('should open order detail from order row', (tester) async {
      await pump(tester);
      await search(tester, 'DH2412');
      await tester.tap(find.text('DH24120017'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(
        tester
            .widget<ParentOrderDetailScreen>(
              find.byType(ParentOrderDetailScreen),
            )
            .order
            .id,
        'o1',
      );
    });
  });
}
