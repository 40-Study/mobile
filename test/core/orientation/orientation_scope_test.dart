import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/orientation/orientation_scope.dart';

void main() {
  group('OrientationScope', () {
    late List<List<String>> calls;

    setUp(() {
      calls = [];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'SystemChrome.setPreferredOrientations') {
              calls.add((call.arguments as List).cast<String>());
            }
            return null;
          });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    const portrait = ['DeviceOrientation.portraitUp'];
    const all = [
      'DeviceOrientation.portraitUp',
      'DeviceOrientation.landscapeLeft',
      'DeviceOrientation.landscapeRight',
    ];

    testWidgets('should allow landscape in room, portrait when covered and '
        'after pop', (tester) async {
      final nav = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(navigatorKey: nav, home: const Text('home')),
      );
      nav.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => const OrientationScope(child: Text('room')),
        ),
      );
      await tester.pumpAndSettle();
      expect(calls, [all]);

      // Màn khác đè lên → dọc; pop màn đó → cho xoay lại
      nav.currentState!.push(
        MaterialPageRoute<void>(builder: (_) => const Text('other')),
      );
      await tester.pumpAndSettle();
      expect(calls.last, portrait);
      nav.currentState!.pop();
      await tester.pumpAndSettle();
      expect(calls.last, all);

      // Pop phòng → trả dọc ngay khi bắt đầu pop
      nav.currentState!.pop();
      await tester.pump();
      expect(calls.last, portrait);
      await tester.pumpAndSettle();
      expect(find.text('home'), findsOneWidget);
      expect(calls.last, portrait);
    });
  });
}
