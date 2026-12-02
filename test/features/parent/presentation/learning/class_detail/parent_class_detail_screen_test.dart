import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/presentation/learning/class_detail/parent_class_detail_screen.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';
import 'package:study/features/parent/repository/parent_learning_repository_impl.dart';

void main() {
  group('ParentClassDetailScreen', () {
    setUp(() async {
      await diContainer.reset();
      // Bật preview để có chi tiết lớp demo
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
          home: ParentClassDetailScreen(
            childId: ParentLearningRepositoryImpl.studentMinhId,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('should drop unavailable share and rules actions', (
      tester,
    ) async {
      await pump(tester);

      // Thiết kế mới bỏ hẳn "Chia sẻ lớp" / "Quy chế lớp" (chưa khả dụng)
      expect(find.byIcon(Icons.share_outlined), findsNothing);
      expect(find.byIcon(Icons.info_outline_rounded), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('should disable message teacher for preview data', (
      tester,
    ) async {
      await pump(tester);

      final message = find.widgetWithText(
        TextButton,
        'Nhắn tin (Chưa khả dụng)',
      );
      expect(tester.widget<TextButton>(message).onPressed, isNull);
      await tester.tap(message, warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(find.textContaining('Mở hội thoại'), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
    });
  });
}
