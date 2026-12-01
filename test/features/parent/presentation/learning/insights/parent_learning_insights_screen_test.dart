import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/presentation/learning/insights/parent_learning_insights_screen.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';
import 'package:study/features/parent/repository/parent_learning_repository_impl.dart';

void main() {
  group('ParentLearningInsightsScreen', () {
    setUp(() async {
      await diContainer.reset();
      // Bật preview để có báo cáo demo hiển thị các nút hành động
      diContainer.registerSingleton<ParentLearningRepository>(
        ParentLearningRepositoryImpl(enablePreviewFallback: true),
      );
    });

    tearDown(diContainer.reset);

    Future<void> pump(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 4000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        const MaterialApp(
          locale: Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: ParentLearningInsightsScreen(
            childId: ParentLearningRepositoryImpl.studentMinhId,
            childName: 'Minh',
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('should disable share and PDF export without fake notice', (
      tester,
    ) async {
      await pump(tester);

      for (final tooltip in [
        'Chia sẻ báo cáo (Chưa khả dụng)',
        'Tải báo cáo PDF (Chưa khả dụng)',
      ]) {
        final button = find.widgetWithIcon(
          IconButton,
          tooltip.startsWith('Chia')
              ? Icons.share_outlined
              : Icons.file_download_outlined,
        );
        expect(tester.widget<IconButton>(button).onPressed, isNull);
        expect(tester.widget<IconButton>(button).tooltip, tooltip);
        await tester.tap(button, warnIfMissed: false);
        await tester.pumpAndSettle();
      }

      expect(find.textContaining('Đã sao chép'), findsNothing);
      expect(find.textContaining('Đang xuất'), findsNothing);
    });

    testWidgets('should not claim teacher request or appointment was made', (
      tester,
    ) async {
      await pump(tester);

      await tester.tap(find.text('Nhắn GVCN'));
      await tester.pumpAndSettle();

      final request = find.text(
        'Xin bài tập củng cố cá nhân hoá (Chưa khả dụng)',
      );
      final meeting = find.text(
        'Hẹn trao đổi trực tiếp 15 phút (Chưa khả dụng)',
      );
      expect(request, findsOneWidget);
      expect(meeting, findsOneWidget);

      await tester.tap(request, warnIfMissed: false);
      await tester.tap(meeting, warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(find.textContaining('Đã gửi yêu cầu'), findsNothing);
      expect(find.textContaining('Đã tạo lịch hẹn'), findsNothing);
    });
  });
}
