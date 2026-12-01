import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/presentation/learning/recommended_courses/parent_recommended_courses_screen.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';
import 'package:study/features/parent/repository/parent_learning_repository_impl.dart';

void main() {
  group('ParentRecommendedCoursesScreen', () {
    setUp(() async {
      await diContainer.reset();
      // Bật preview để có danh sách demo + khối tư vấn
      diContainer.registerSingleton<ParentLearningRepository>(
        ParentLearningRepositoryImpl(enablePreviewFallback: true),
      );
    });

    tearDown(diContainer.reset);

    Future<void> pump(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 6000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        const MaterialApp(
          locale: Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: ParentRecommendedCoursesScreen(
            childId: ParentLearningRepositoryImpl.studentMinhId,
            childName: 'Minh',
            className: '10A1',
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('should disable advanced filter without fake notice', (
      tester,
    ) async {
      await pump(tester);

      final filter = find.widgetWithIcon(IconButton, Icons.tune_rounded);
      expect(tester.widget<IconButton>(filter).onPressed, isNull);
      expect(
        tester.widget<IconButton>(filter).tooltip,
        'Bộ lọc nâng cao (Chưa khả dụng)',
      );
      await tester.tap(filter, warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('should not claim consultation booked or hotline calling', (
      tester,
    ) async {
      await pump(tester);

      final book = find.text('Tư vấn lộ trình (Chưa khả dụng)');
      expect(book, findsOneWidget);
      expect(find.byTooltip('Gọi Hotline (Chưa khả dụng)'), findsOneWidget);

      await tester.tap(book, warnIfMissed: false);
      await tester.tap(find.byIcon(Icons.phone_outlined), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(find.textContaining('Đã đặt lịch tư vấn'), findsNothing);
      expect(find.textContaining('Đang kết nối Hotline'), findsNothing);
    });
  });
}
