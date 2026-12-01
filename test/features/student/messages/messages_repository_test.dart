import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/messages/message_models.dart';
import 'package:study/features/student/data/messages/messages_api_client.dart';
import 'package:study/features/student/data/messages/messages_repository.dart';

import '../../../integration/student/support/student_it_harness.dart';
import 'messages_fixtures.dart';

void main() {
  group('MessagesRepositoryImpl', () {
    late FakeBackend backend;
    late MessagesRepositoryImpl repo;

    setUp(() {
      backend = FakeBackend();
      repo = MessagesRepositoryImpl(MessagesApiClient(fakeDio(backend)));
    });

    test(
      'should parse conversation page with last message and flags',
      () async {
        backend.reply(
          'GET',
          '/api/conversations',
          200,
          ok(
            pageJson('conversations', [
              conversationJson(
                lastMessage: messageJson(),
                unread: 3,
                pinned: true,
                muted: true,
              ),
            ], total: 45),
          ),
        );
        final page = (await repo.listConversations()).valueOrNull!;
        expect(backend.requests.single.queryParameters, {
          'page': 1,
          'limit': 30,
        });
        final c = page.items.single;
        expect(c.unreadCount, 3);
        expect(c.isPinned && c.isMuted, isTrue);
        expect(c.displayName(viewerId), 'Bạn Peer');
        expect(c.lastMessage!.content, 'Xin chào');
        expect(page.hasMore, isTrue);
      },
    );

    test('should send text message body and parse server message', () async {
      backend.reply(
        'POST',
        '/api/conversations/$convId/messages',
        201,
        ok(messageJson(id: 'm-9', senderId: viewerId, content: 'Hi')),
      );
      final msg = (await repo.sendMessage(convId, 'Hi')).valueOrNull!;
      expect(backend.requests.single.data, {'content': 'Hi', 'type': 'TEXT'});
      expect(msg.id, 'm-9');
      expect(msg.senderId, viewerId);
    });

    test('should map blocked 403 to failure with blocked code', () async {
      backend.reply(
        'POST',
        '/api/conversations/$convId/messages',
        403,
        err(conversationBlockedCode),
      );
      final f = (await repo.sendMessage(convId, 'Hi')).errorOrNull!;
      expect(isConversationBlockedFailure(f), isTrue);
    });

    test('should post user_id when opening direct conversation', () async {
      backend.reply(
        'POST',
        '/api/conversations/direct',
        201,
        ok(conversationJson(blocked: false)),
      );
      final c = (await repo.openDirect(peerId)).valueOrNull!;
      expect(backend.requests.single.data, {'user_id': peerId});
      expect(c.isBlocked, isFalse);
    });

    test('should emit readMarks only after successful markRead', () async {
      final marks = <String>[];
      final sub = repo.readMarks.listen(marks.add);
      backend
        ..reply(
          'POST',
          '/api/conversations/${convUuid('c-ok')}/read',
          200,
          ok(null),
        )
        ..reply(
          'POST',
          '/api/conversations/${convUuid('c-bad')}/read',
          404,
          err('X'),
        );
      await repo.markRead(convUuid('c-ok'));
      final bad = await repo.markRead(convUuid('c-bad'));
      await Future<void>.delayed(Duration.zero);
      expect(marks, [convUuid('c-ok')]);
      expect(bad.errorOrNull, isA<ServerFailure>());
      await sub.cancel();
    });

    test('should parse unread summary', () async {
      backend.reply(
        'GET',
        '/api/messages/unread',
        200,
        ok({
          'total_unread': 5,
          'conversations': [
            {'conversation_id': 'c-1', 'unread_count': 5},
          ],
        }),
      );
      final u = (await repo.unread()).valueOrNull!;
      expect(u, const UnreadSummary(total: 5, byConversation: {'c-1': 5}));
    });

    test('should send q when searching and reject blank query', () async {
      backend.reply(
        'GET',
        '/api/messages/search',
        200,
        ok(pageJson('messages', [messageJson()])),
      );
      final r = (await repo.search(' xin ')).valueOrNull!;
      expect(backend.requests.single.queryParameters['q'], 'xin');
      expect(r.items, hasLength(1));
      expect((await repo.search('  ')).isFailure, isTrue);
    });

    test('should call add and remove reaction endpoints', () async {
      backend
        ..reply(
          'POST',
          '/api/conversations/$convId/messages/m-1/reactions',
          200,
          ok(null),
        )
        ..on(
          'DELETE',
          '/api/conversations/$convId/messages/m-1/reactions/:e',
          (_) => (200, ok(null)),
        );
      expect(
        (await repo.setReaction(convId, 'm-1', '👍', add: true)).isSuccess,
        isTrue,
      );
      expect(backend.requests.first.data, {'emoji': '👍'});
      expect(
        (await repo.setReaction(convId, 'm-1', '👍', add: false)).isSuccess,
        isTrue,
      );
    });
  });

  group('ConversationMessage', () {
    test('should apply reaction idempotently per user', () {
      final m = ConversationMessage.tryParse(messageJson())!;
      final once = m.applyReaction('👍', 'u1', add: true);
      final twice = once.applyReaction('👍', 'u1', add: true);
      expect(twice.reactions.single.count, 1);
      final other = twice.applyReaction('👍', 'u2', add: true);
      expect(other.reactions.single.count, 2);
      final removed = other
          .applyReaction('👍', 'u1', add: false)
          .applyReaction('👍', 'u2', add: false);
      expect(removed.reactions, isEmpty);
    });
  });
}
