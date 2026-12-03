import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/parent/presentation/schedule/widgets/session_detail_dialogs.dart';

Widget _host(Widget child, {Locale locale = const Locale('vi')}) => MaterialApp(
  locale: locale,
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: Scaffold(body: child),
);

void main() {
  group('showShareSessionSheet', () {
    Future<String?> copySummary(WidgetTester tester, Locale locale) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => showShareSessionSheet(
                context,
                childName: 'Minh',
                subjectName: 'Math',
                timeRangeText: '18:00 - 19:30',
                startTime: DateTime(2026, 11, 27),
                roomOrPlatform: null,
                instructorName: 'Ms Lan',
              ),
              child: const Text('open'),
            ),
          ),
          locale: locale,
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      return copied;
    }

    testWidgets('should copy English weekday and labels on en', (tester) async {
      final copied = await copySummary(tester, const Locale('en'));

      expect(copied, contains('Friday, 27/11/2026'));
      expect(copied, contains("Minh's schedule"));
      expect(copied, isNot(contains('Thứ')));
      expect(find.text('Summary copied to clipboard.'), findsOneWidget);
    });

    testWidgets('should keep Vietnamese weekday on vi', (tester) async {
      final copied = await copySummary(tester, const Locale('vi'));

      expect(copied, contains('Thứ Sáu, 27/11/2026'));
    });

    testWidgets('should copy real summary to clipboard before confirming', (
      tester,
    ) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );

      await tester.pumpWidget(
        _host(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => showShareSessionSheet(
                context,
                childName: 'Minh',
                subjectName: 'Toán',
                timeRangeText: '18:00 - 19:30',
                startTime: DateTime(2026, 11, 27),
                roomOrPlatform: null,
                instructorName: 'Cô Lan',
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sao chép tóm tắt'));
      await tester.pumpAndSettle();

      expect(copied, contains('Lịch học của Minh'));
      expect(copied, contains('Giáo viên: Cô Lan'));
      expect(find.text('Đã sao chép tóm tắt vào bộ nhớ tạm.'), findsOneWidget);
    });
  });
}
