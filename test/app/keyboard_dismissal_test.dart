import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/keyboard_dismissal.dart';

Future<void> _pump(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => AppKeyboardDismissal(child: child!),
      home: Scaffold(
        body: ListView(
          children: [
            const TextField(key: Key('first')),
            const TextField(key: Key('second')),
            TextFieldTapRegion(
              child: TextButton(
                onPressed: () {},
                child: const Text('Field tool'),
              ),
            ),
            Container(
              key: const Key('outside'),
              height: 200,
              color: Colors.transparent,
            ),
            const SizedBox(height: 1200),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

bool _focused(WidgetTester tester, String key) => tester
    .widget<EditableText>(
      find.descendant(
        of: find.byKey(Key(key)),
        matching: find.byType(EditableText),
      ),
    )
    .focusNode
    .hasFocus;

void main() {
  testWidgets('iPhone touch outside dismisses keyboard and preserves draft', (
    tester,
  ) async {
    await _pump(tester);
    await tester.enterText(find.byKey(const Key('first')), 'draft');
    await tester.pumpAndSettle();
    expect(_focused(tester, 'first'), isTrue);
    await tester.tap(find.byKey(const Key('outside')));
    await tester.pump();
    expect(_focused(tester, 'first'), isFalse);
    expect(tester.testTextInput.isVisible, isFalse);
    expect(find.text('draft'), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('switching fields and field tools keep keyboard available', (
    tester,
  ) async {
    await _pump(tester);
    await tester.tap(find.byKey(const Key('first')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('second')));
    await tester.pump();
    expect(_focused(tester, 'second'), isTrue);
    await tester.tap(find.text('Field tool'));
    await tester.pump();
    expect(_focused(tester, 'second'), isTrue);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('dragging list dismisses keyboard on iPhone', (tester) async {
    await _pump(tester);
    await tester.tap(find.byKey(const Key('first')));
    await tester.pump();
    expect(_focused(tester, 'first'), isTrue);
    final focus = tester
        .widget<EditableText>(
          find.descendant(
            of: find.byKey(const Key('first')),
            matching: find.byType(EditableText),
          ),
        )
        .focusNode;
    await tester.drag(find.byType(ListView), const Offset(0, -100));
    await tester.pumpAndSettle();
    expect(focus.hasFocus, isFalse);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
