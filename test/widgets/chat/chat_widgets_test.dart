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

  group('ChatComposer attachments', () {
    testWidgets(
      'should block send while uploading and send blank text with ready file',
      (tester) async {
        final sent = <String>[];
        final removed = <String>[];
        var attached = 0;
        var uploading = true;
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
                      onAttach: () => attached++,
                      onRemoveAttachment: removed.add,
                      attachments: [
                        ChatComposerAttachment(
                          id: 'k1',
                          name: 'de-cuong.pdf',
                          sizeBytes: 1536,
                          uploading: uploading,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        );
        expect(find.text('de-cuong.pdf'), findsOneWidget);
        expect(find.text('Đang tải lên…'), findsOneWidget);
        await tester.tap(find.byIcon(Icons.send));
        expect(sent, isEmpty);

        setOuter(() => uploading = false);
        await tester.pump();
        expect(find.text('1.5 KB'), findsOneWidget);
        await tester.tap(find.byIcon(Icons.send));
        expect(sent, ['']);

        await tester.tap(find.byKey(const Key('chat-attach')));
        expect(attached, 1);
        await tester.tap(find.byTooltip('Bỏ tệp de-cuong.pdf'));
        expect(removed, ['k1']);
      },
    );
  });

  group('ChatBubble attachments', () {
    testWidgets('should show file name, size and open on tap', (tester) async {
      final tapped = <String>[];
      await tester.pumpWidget(
        studentApp(
          Scaffold(
            body: ChatBubble(
              text: '',
              isMine: false,
              attachments: const [
                ChatAttachmentView(
                  id: 'f1',
                  name: 'bai-tap.pdf',
                  sizeBytes: 3 * 1024 * 1024,
                ),
                ChatAttachmentView(id: 'i1', name: 'anh.png', isImage: true),
              ],
              onAttachmentTap: tapped.add,
            ),
          ),
        ),
      );
      expect(find.text('bai-tap.pdf'), findsOneWidget);
      expect(find.text('3.0 MB'), findsOneWidget);
      // Ảnh chưa có link → ô giữ chỗ, vẫn chạm được để lấy link
      expect(find.byIcon(Icons.image_outlined), findsOneWidget);
      await tester.tap(find.text('bai-tap.pdf'));
      await tester.tap(find.bySemanticsLabel('anh.png'));
      expect(tapped, ['f1', 'i1']);
    });
  });

  group('ChatBubble image errors', () {
    testWidgets('should report broken thumbnail and show custom failed text', (
      tester,
    ) async {
      final errors = <String>[];
      await tester.pumpWidget(
        studentApp(
          Scaffold(
            body: ChatBubble(
              text: '',
              isMine: true,
              status: ChatBubbleStatus.failed,
              failedText: 'Tệp không còn',
              attachments: [
                ChatAttachmentView(
                  id: 'i1',
                  name: 'a.png',
                  isImage: true,
                  imageUrl: Uri.parse('https://img.example.com/expired.png'),
                ),
              ],
              onImageError: errors.add,
            ),
          ),
        ),
      );
      // flutter_test trả HTTP 400 cho mọi ảnh mạng → errorBuilder chạy
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
      expect(errors, contains('i1'));
      expect(find.text('Tệp không còn'), findsOneWidget);
    });
  });
}
