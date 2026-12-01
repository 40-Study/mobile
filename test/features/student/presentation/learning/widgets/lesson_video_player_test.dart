import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/student/presentation/learning/widgets/lesson_video_player.dart';

void main() {
  group('LessonVideoPlayer', () {
    Future<void> pump(
      WidgetTester tester, {
      String? url,
      Locale locale = const Locale('vi'),
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: Scaffold(
            body: LessonVideoPlayer(videoUrl: url, allowSampleVideo: false),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('should show error and retry instead of sample video (vi)', (
      tester,
    ) async {
      // Không có DI/plugin trong test → init lỗi như URL hỏng
      await pump(tester, url: '/api/lessons/l1/video.m3u8');

      expect(find.text('Không thể tải video'), findsOneWidget);
      expect(find.byKey(const Key('lesson_video_retry')), findsOneWidget);
      expect(find.text('VIDEO MẪU (DEMO)'), findsNothing);
    });

    testWidgets('should report load error to parent once', (tester) async {
      var errors = 0;
      await tester.pumpWidget(
        MaterialApp(
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: Scaffold(
            body: LessonVideoPlayer(
              videoUrl: 'https://minio.test/r.mp4',
              allowSampleVideo: false,
              attachAuth: false,
              onLoadError: () => errors++,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(errors, 1);
    });

    testWidgets('should localize error in English', (tester) async {
      await pump(tester, url: '/x.m3u8', locale: const Locale('en'));

      expect(find.text('Cannot load video'), findsOneWidget);
    });

    testWidgets('should render nothing without lesson video', (tester) async {
      await pump(tester);

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byKey(const Key('lesson_video_retry')), findsNothing);
    });
  });
}
