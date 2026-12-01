import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/widgets/chat/chat.dart';

import '../../integration/student/support/student_it_harness.dart';

void main() {
  group('groupChatByDay', () {
    test('should insert day markers and mark first of sender group', () {
      final items = [
        (DateTime(2026, 11, 29, 9), 'a'),
        (DateTime(2026, 11, 30, 8), 'a'),
        (DateTime(2026, 11, 30, 8, 1), 'a'),
        (DateTime(2026, 11, 30, 8, 2), 'b'),
      ];
      final out = groupChatByDay<(DateTime, String)>(
        items,
        timeOf: (i) => i.$1,
        senderOf: (i) => i.$2,
      );
      expect(out.whereType<ChatDayEntry<(DateTime, String)>>(), hasLength(2));
      final firsts = out
          .whereType<ChatItemEntry<(DateTime, String)>>()
          .map((e) => e.firstOfGroup)
          .toList();
      // Ngày mới luôn bắt đầu nhóm mới
      expect(firsts, [true, true, false, true]);
    });
  });

  group('ChatDraftStore', () {
    test('should drop blank drafts and clear all', () {
      final store = ChatDraftStore()
        ..write('c1', 'nháp')
        ..write('c2', '   ');
      expect(store.read('c1'), 'nháp');
      expect(store.read('c2'), '');
      store.clearAll();
      expect(store.read('c1'), '');
    });
  });

  group('ChatComposer', () {
    testWidgets('should send trimmed text, clear and hide when disabled', (
      tester,
    ) async {
      final sent = <String>[];
      var enabled = true;
      late StateSetter setOuter;
      await tester.pumpWidget(
        studentApp(
          Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                setOuter = setState;
                return Align(
                  alignment: Alignment.bottomCenter,
                  child: ChatComposer(
                    onSend: sent.add,
                    initialText: 'nháp cũ',
                    enabled: enabled,
                    disabledText: 'Bị khoá',
                  ),
                );
              },
            ),
          ),
        ),
      );
      expect(find.text('nháp cũ'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '  xin chào  ');
      await tester.pump();
      await tester.tap(find.byIcon(Icons.send));
      await tester.pump();
      expect(sent, ['xin chào']);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );
      // Ô trống → không gửi
      await tester.tap(find.byIcon(Icons.send));
      expect(sent, hasLength(1));
      setOuter(() => enabled = false);
      await tester.pump();
      expect(find.byType(TextField), findsNothing);
      expect(find.text('Bị khoá'), findsOneWidget);
    });
  });

  group('ChatBubble', () {
    testWidgets('should show failed state and call retry on tap', (
      tester,
    ) async {
      var retried = 0;
      await tester.pumpWidget(
        studentApp(
          Scaffold(
            body: ChatBubble(
              text: 'Tin lỗi',
              isMine: true,
              status: ChatBubbleStatus.failed,
              reactions: const [ChatReactionChip(emoji: '👍', count: 2)],
              onRetry: () => retried++,
            ),
          ),
        ),
      );
      expect(find.text('👍 2'), findsOneWidget);
      expect(find.text('Chưa gửi được. Chạm để gửi lại'), findsOneWidget);
      await tester.tap(find.text('Tin lỗi'));
      expect(retried, 1);
    });
  });
}
