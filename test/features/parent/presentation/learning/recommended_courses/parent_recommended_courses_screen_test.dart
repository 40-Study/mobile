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

    testWidgets('should drop unavailable filter and consultation blocks', (
      tester,
    ) async {
      await pump(tester);

      expect(find.text('Khoá học gợi ý'), findsOneWidget);
      // Bỏ placeholder "Chưa khả dụng": bộ lọc nâng cao, tư vấn, hotline
      expect(find.byIcon(Icons.tune_rounded), findsNothing);
      expect(find.textContaining('Chưa khả dụng'), findsNothing);
      expect(find.textContaining('Đăng ký'), findsNothing);
      // Dữ liệu preview vẫn gắn nhãn demo
      expect(find.textContaining('DỮ LIỆU DEMO'), findsOneWidget);
    });
  });
}
