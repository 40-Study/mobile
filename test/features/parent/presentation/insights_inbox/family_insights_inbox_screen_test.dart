import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/bloc/insights_inbox/family_insights_inbox_bloc.dart';
import 'package:study/features/parent/bloc/insights_inbox/family_insights_inbox_event.dart';
import 'package:study/features/parent/bloc/insights_inbox/family_insights_inbox_state.dart';
import 'package:study/features/parent/data/models/models.dart';
import 'package:study/features/parent/presentation/insights_inbox/family_insights_inbox_screen.dart';
import 'package:study/features/parent/repository/family_insights_repository.dart';
import 'package:study/features/parent/repository/parent_home_repository.dart';

class _InsightsRepo extends Mock implements FamilyInsightsRepository {}

class _HomeRepo extends Mock implements ParentHomeRepository {}

FamilyInsightItem _insight({bool isPreview = true}) => FamilyInsightItem(
  id: 'i1',
  childId: 'c1',
  childName: 'An',
  className: '6A',
  subjectOrSkill: 'Toán',
  category: FamilyInsightCategory.breakthrough,
  timeAgoText: 'Hôm nay',
  title: 'Tiến bộ',
  description: 'Mô tả',
  actionLabel: 'Xem chi tiết',
  // Nút khen chỉ render trong streak section
  streakInfo: const InsightStreakInfo(currentDays: 3, activeDayLabels: ['T2']),
  isPreview: isPreview,
);

void main() {
  group('FamilyInsightsInboxScreen', () {
    late _InsightsRepo insightsRepo;
    late _HomeRepo homeRepo;

    setUp(() async {
      await diContainer.reset();
      insightsRepo = _InsightsRepo();
      homeRepo = _HomeRepo();
      when(homeRepo.getChildren).thenAnswer(
        (_) async => [
          FamilyScopeChild.sample(id: 'c1', name: 'An', className: '6A'),
        ],
      );
      diContainer
        ..registerSingleton<FamilyInsightsRepository>(insightsRepo)
        ..registerSingleton<ParentHomeRepository>(homeRepo);
    });

    tearDown(diContainer.reset);

    Future<void> pump(
      WidgetTester tester,
      FamilyInsightItem item, {
      Locale locale = const Locale('vi'),
    }) async {
      tester.view.physicalSize = const Size(1080, 4000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      when(
        () => insightsRepo.getInsights(childId: any(named: 'childId')),
      ).thenAnswer((_) async => [item]);
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: const FamilyInsightsInboxScreen(),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('should render parent strings in English for en locale', (
      tester,
    ) async {
      await pump(tester, _insight(), locale: const Locale('en'));

      expect(find.text('Breakthrough progress'), findsOneWidget);
      expect(find.text('Simulate praise for An'), findsOneWidget);
      expect(find.text('Tiến bộ vượt bậc'), findsNothing);
      expect(find.textContaining('Mô phỏng lời khen'), findsNothing);
    });

    testWidgets('should wait for repository before showing success', (
      tester,
    ) async {
      final completer = Completer<void>();
      when(
        () => insightsRepo.sendEncouragement('i1'),
      ).thenAnswer((_) => completer.future);
      await pump(tester, _insight());

      await tester.tap(find.textContaining('Mô phỏng lời khen cho An'));
      await tester.pump();

      expect(find.textContaining('Đã gửi lời khen'), findsNothing);
      expect(find.text('Đang mô phỏng lời khen...'), findsOneWidget);

      completer.complete();
      await tester.pumpAndSettle();

      expect(find.textContaining('Đã gửi lời khen'), findsNothing);
      expect(find.text('Đã mô phỏng lời khen'), findsNWidgets(2));
    });

    for (final completesDuringRefresh in [true, false]) {
      testWidgets(
        'should keep mutation across refresh (during=$completesDuringRefresh)',
        (tester) async {
          final send = Completer<void>();
          final refresh = Completer<List<FamilyInsightItem>>();
          when(
            () => insightsRepo.sendEncouragement('i1'),
          ).thenAnswer((_) => send.future);
          await pump(tester, _insight());
          final simulate = find.text('Mô phỏng lời khen cho An');
          final bloc = tester.element(simulate).read<FamilyInsightsInboxBloc>();
          when(
            () => insightsRepo.getInsights(),
          ).thenAnswer((_) => refresh.future);

          await tester.tap(simulate);
          await tester.pump();
          bloc.add(const FamilyInsightsInboxRefreshed());
          await tester.pump();

          if (completesDuringRefresh) {
            send.complete();
            await tester.pump();
          }

          // Stale snapshot chưa có kết quả simulation.
          refresh.complete([_insight()]);
          await tester.pump();

          if (!completesDuringRefresh) {
            expect(find.text('Đang mô phỏng lời khen...'), findsOneWidget);
            bloc.add(const FamilyInsightsInboxSendEncouraged('i1'));
            await tester.pump();
            send.complete();
          }

          await tester.pumpAndSettle();
          expect(
            find.widgetWithText(OutlinedButton, 'Đã mô phỏng lời khen'),
            findsOneWidget,
          );
          verify(() => insightsRepo.sendEncouragement('i1')).called(1);
        },
      );
    }

    testWidgets('should show failure instead of success when repo throws', (
      tester,
    ) async {
      when(
        () => insightsRepo.sendEncouragement('i1'),
      ).thenThrow(UnsupportedError('x'));
      await pump(tester, _insight());

      final simulate = find.text('Mô phỏng lời khen cho An');
      final bloc = tester.element(simulate).read<FamilyInsightsInboxBloc>();
      await tester.tap(simulate);
      await tester.pumpAndSettle();
      expect(
        (bloc.state as FamilyInsightsInboxSuccess).encourageFailure,
        isA<Failure>(),
      );

      expect(find.textContaining('Đã gửi lời khen'), findsNothing);
      expect(
        find.text('Tính năng gửi lời khen chưa khả dụng.'),
        findsOneWidget,
      );
      expect(find.text('Đã gửi lời khích lệ'), findsNothing);
    });

    testWidgets('should show load fallback for unavailable inbox', (
      tester,
    ) async {
      when(() => insightsRepo.getInsights()).thenThrow(UnsupportedError('x'));
      await tester.pumpWidget(
        const MaterialApp(
          locale: Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: FamilyInsightsInboxScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Không thể tải phân tích học tập'), findsOneWidget);
      expect(find.text('Vui lòng thử lại.'), findsOneWidget);
      expect(find.text('Tính năng gửi lời khen chưa khả dụng.'), findsNothing);
    });

    testWidgets('should retain cards and show refresh fallback on failure', (
      tester,
    ) async {
      await pump(tester, _insight());
      final refresh = Completer<List<FamilyInsightItem>>();
      when(() => insightsRepo.getInsights()).thenAnswer((_) => refresh.future);
      final bloc =
          tester
              .element(find.text('Mô phỏng lời khen cho An'))
              .read<FamilyInsightsInboxBloc>()
            ..add(const FamilyInsightsInboxRefreshed());
      await tester.pump();
      expect((bloc.state as FamilyInsightsInboxSuccess).isRefreshing, isTrue);
      expect(find.text('Mô phỏng lời khen cho An'), findsOneWidget);
      expect(
        find.text('Không thể làm mới hộp thư. Vui lòng thử lại.'),
        findsNothing,
      );

      refresh.completeError(UnsupportedError('x'));
      await tester.pumpAndSettle();

      expect((bloc.state as FamilyInsightsInboxSuccess).isRefreshing, isFalse);
      expect(find.text('Mô phỏng lời khen cho An'), findsOneWidget);
      expect(
        find.text('Không thể làm mới hộp thư. Vui lòng thử lại.'),
        findsOneWidget,
      );
      expect(find.text('Tính năng gửi lời khen chưa khả dụng.'), findsNothing);
    });

    testWidgets('should disable encourage for non-preview insight', (
      tester,
    ) async {
      await pump(tester, _insight(isPreview: false));

      final button = find.widgetWithText(
        FilledButton,
        'Gửi lời khen An (Chưa khả dụng)',
      );
      expect(button, findsOneWidget);
      expect(tester.widget<FilledButton>(button).onPressed, isNull);

      await tester.tap(button);
      await tester.pumpAndSettle();
      verifyNever(() => insightsRepo.sendEncouragement(any()));
      expect(find.textContaining('Đã gửi lời khen'), findsNothing);
    });

    testWidgets('should not fake opening insight action link', (tester) async {
      await pump(tester, _insight());

      await tester.tap(find.text('Xem chi tiết (Chưa khả dụng)'));
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsNothing);
    });
  });
}
