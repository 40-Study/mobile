import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/bloc/insights_inbox/family_insights_inbox_bloc.dart';
import 'package:study/features/parent/bloc/insights_inbox/family_insights_inbox_event.dart';
import 'package:study/features/parent/bloc/insights_inbox/family_insights_inbox_state.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/data/models/models.dart';
import 'package:study/features/parent/presentation/insights/open_parent_insights.dart';
import 'package:study/features/parent/presentation/insights/parent_insights_screen.dart';
import 'package:study/features/parent/presentation/insights/tabs/insights_weekly_tab.dart';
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
  streakInfo: const InsightStreakInfo(currentDays: 3, activeDayLabels: ['T2']),
  isPreview: isPreview,
);

const _realInsight = FamilyInsightItem(
  id: 'insight-c1-week',
  childId: 'c1',
  childName: 'An Nguyễn Hoàng Bảo Ngọc',
  className: '6A',
  subjectOrSkill: '',
  category: FamilyInsightCategory.attention,
  timeAgoText: '',
  title: '',
  description: 'Có 1 bài tập đã quá hạn.',
  period: FamilyInsightPeriod.week,
  metrics: [
    InsightMetric(
      kind: InsightMetricKind.averageScore,
      label: '',
      value: '80%',
      delta: '+10',
    ),
    InsightMetric(
      kind: InsightMetricKind.submittedCount,
      label: '',
      value: '3',
    ),
    InsightMetric(
      kind: InsightMetricKind.overdueCount,
      label: '',
      value: '1',
      isPositive: false,
    ),
    InsightMetric(
      kind: InsightMetricKind.attendanceRate,
      label: '',
      value: '—',
    ),
  ],
);

void main() {
  group('InsightsWeeklyTab', () {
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
      Size size = const Size(1080, 4000),
      double textScale = 1,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      when(
        () => insightsRepo.getInsights(childId: any(named: 'childId')),
      ).thenAnswer((_) async => ApiResult.success([item]));
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: const ParentInsightsScreen(
            initialTab: ParentInsightsTab.weekly,
            childId: 'c1',
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    for (final width in [320.0, 1024.0]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('should lay out 4 metrics at ${width.toInt()}px x$scale', (
          tester,
        ) async {
          await pump(
            tester,
            _realInsight,
            size: Size(width, 3000),
            textScale: scale,
          );
          expect(tester.takeException(), isNull);
          expect(find.textContaining('Bài quá hạn'), findsOneWidget);
        });
      }
    }

    testWidgets('should render parent strings in English for en locale', (
      tester,
    ) async {
      await pump(tester, _insight(), locale: const Locale('en'));

      expect(find.text('Breakthrough progress'), findsOneWidget);
      expect(find.text('Weekly'), findsOneWidget);
      expect(find.text('Tiến bộ vượt bậc'), findsNothing);
    });

    // Không có API gửi động viên => ẩn hẳn nút, kể cả dữ liệu demo
    for (final isPreview in [true, false]) {
      testWidgets('should hide encouragement button (preview=$isPreview)', (
        tester,
      ) async {
        await pump(tester, _insight(isPreview: isPreview));

        expect(find.textContaining('lời khen'), findsNothing);
        expect(find.byIcon(Icons.favorite_rounded), findsNothing);
      });
    }

    testWidgets('should render 4 real metrics with child name', (tester) async {
      await pump(
        tester,
        const FamilyInsightItem(
          id: 'insight-c1-week',
          childId: 'c1',
          childName: 'An',
          className: '6A',
          subjectOrSkill: '',
          category: FamilyInsightCategory.attention,
          timeAgoText: '',
          title: '',
          description: 'Có 1 bài tập đã quá hạn.',
          period: FamilyInsightPeriod.week,
          metrics: [
            InsightMetric(
              kind: InsightMetricKind.averageScore,
              label: '',
              value: '80%',
              delta: '+10',
            ),
            InsightMetric(
              kind: InsightMetricKind.submittedCount,
              label: '',
              value: '3',
            ),
            InsightMetric(
              kind: InsightMetricKind.overdueCount,
              label: '',
              value: '1',
              isPositive: false,
            ),
            InsightMetric(
              kind: InsightMetricKind.attendanceRate,
              label: '',
              value: '—',
            ),
          ],
        ),
      );

      // Chỉ nhận xét của con đang chọn → không lặp tên con/lớp
      expect(find.text('An • 6A'), findsNothing);
      expect(find.textContaining('Điểm TB'), findsOneWidget);
      expect(find.textContaining('Bài đã nộp'), findsOneWidget);
      expect(find.textContaining('Bài quá hạn'), findsOneWidget);
      expect(find.textContaining('Chuyên cần'), findsOneWidget);
      expect(find.text('Có 1 bài tập đã quá hạn.'), findsOneWidget);
      expect(find.text('7 ngày gần nhất'), findsOneWidget);
    });

    testWidgets('should show load fallback for unavailable inbox', (
      tester,
    ) async {
      when(
        () => insightsRepo.getInsights(),
      ).thenAnswer((_) async => const ApiResult.failure(ServerFailure()));
      await tester.pumpWidget(
        const MaterialApp(
          locale: Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: ParentInsightsScreen(
            initialTab: ParentInsightsTab.weekly,
            childId: 'c1',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Không thể tải phân tích học tập'), findsOneWidget);
      expect(find.text('Vui lòng thử lại.'), findsOneWidget);
    });

    testWidgets('should show network message for NetworkFailure', (
      tester,
    ) async {
      when(
        () => insightsRepo.getInsights(),
      ).thenAnswer((_) async => const ApiResult.failure(NetworkFailure()));
      await tester.pumpWidget(
        const MaterialApp(
          locale: Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: ParentInsightsScreen(
            initialTab: ParentInsightsTab.weekly,
            childId: 'c1',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Vui lòng thử lại.'), findsNothing);
      expect(find.text('Không thể tải phân tích học tập'), findsOneWidget);
    });

    testWidgets('should retain cards and show refresh fallback on failure', (
      tester,
    ) async {
      await pump(tester, _insight());
      final refresh = Completer<ApiResult<List<FamilyInsightItem>>>();
      when(() => insightsRepo.getInsights()).thenAnswer((_) => refresh.future);
      final bloc =
          tester.element(find.text('Mô tả')).read<FamilyInsightsInboxBloc>()
            ..add(const FamilyInsightsInboxRefreshed());
      await tester.pump();
      expect((bloc.state as FamilyInsightsInboxSuccess).isRefreshing, isTrue);
      expect(find.text('Mô tả'), findsOneWidget);
      expect(
        find.text('Không thể làm mới hộp thư. Vui lòng thử lại.'),
        findsNothing,
      );

      refresh.complete(const ApiResult.failure(ServerFailure()));
      await tester.pumpAndSettle();

      expect((bloc.state as FamilyInsightsInboxSuccess).isRefreshing, isFalse);
      expect(find.text('Mô tả'), findsOneWidget);
      expect(
        find.text('Không thể làm mới hộp thư. Vui lòng thử lại.'),
        findsOneWidget,
      );
    });

    // Chưa có màn đích → ẩn link, không hiện placeholder "Chưa khả dụng"
    testWidgets('should hide insight action link without destination', (
      tester,
    ) async {
      await pump(tester, _insight());

      expect(find.textContaining('Xem chi tiết'), findsNothing);
      expect(find.textContaining('Chưa khả dụng'), findsNothing);
    });

    testWidgets('should show only insights of the selected child', (
      tester,
    ) async {
      when(homeRepo.getChildren).thenAnswer(
        (_) async => [
          FamilyScopeChild.sample(id: 'c1', name: 'An', className: '6A'),
          FamilyScopeChild.sample(id: 'c2', name: 'Bình', className: '8B'),
        ],
      );
      when(
        () => insightsRepo.getInsights(childId: any(named: 'childId')),
      ).thenAnswer(
        (_) async => ApiResult.success([
          _insight(isPreview: false),
          const FamilyInsightItem(
            id: 'i2',
            childId: 'c2',
            childName: 'Bình',
            className: '8B',
            subjectOrSkill: 'Văn',
            category: FamilyInsightCategory.attention,
            timeAgoText: 'Hôm qua',
            title: 'Cần chú ý',
            description: 'Của con khác',
          ),
        ]),
      );
      await tester.pumpWidget(
        const MaterialApp(
          locale: Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: ParentInsightsScreen(
            initialTab: ParentInsightsTab.weekly,
            childId: 'c1',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Mô tả'), findsOneWidget);
      expect(find.text('Của con khác'), findsNothing);
      expect(find.byType(InsightWeeklyEntry), findsOneWidget);
    });
  });

  group('insightRangeText', () {
    // Backend trả [from, to) theo nửa đêm VN dưới dạng UTC (17:00Z)
    test('should use VN calendar days regardless of device timezone', () {
      expect(
        insightRangeText(
          DateTime.utc(2026, 11, 22, 17),
          DateTime.utc(2026, 11, 29, 17),
        ),
        '23/11 – 29/11',
      );
    });

    test('should give same result for equivalent local instant', () {
      final from = DateTime.utc(2026, 11, 22, 17);
      final to = DateTime.utc(2026, 11, 29, 17);
      expect(
        insightRangeText(from.toLocal(), to.toLocal()),
        insightRangeText(from, to),
      );
    });
  });
}
