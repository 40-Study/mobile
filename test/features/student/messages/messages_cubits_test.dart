import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/bloc/messages/conversation_chat_cubit.dart';
import 'package:study/features/student/bloc/messages/conversation_list_cubit.dart';
import 'package:study/features/student/bloc/messages/message_search_cubit.dart';
import 'package:study/features/student/bloc/messages/messages_unread_cubit.dart';
import 'package:study/features/student/data/messages/message_models.dart';
import 'package:study/features/student/data/messages/messages_api_client.dart';
import 'package:study/features/student/data/messages/messages_realtime.dart';
import 'package:study/features/student/data/messages/messages_repository.dart';

import '../../../integration/student/support/student_it_harness.dart';
import 'messages_fixtures.dart';

Future<void> _settle([int ms = 20]) =>
    Future<void>.delayed(Duration(milliseconds: ms));

void main() {
  late FakeBackend backend;
  late MessagesRepositoryImpl repo;
  late FakeRealtimeClient client;
  late MessagesRealtime realtime;

  setUp(() {
    backend = FakeBackend();
    repo = MessagesRepositoryImpl(MessagesApiClient(fakeDio(backend)));
    client = FakeRealtimeClient();
    realtime = MessagesRealtime(client);
  });

  tearDown(() => client.dispose());

  group('ConversationChatCubit', () {
    late List<Map<String, Object?>> serverMessages;

    ConversationChatCubit build() => ConversationChatCubit(
      repo,
      realtime,
      conversationId: convId,
      viewerId: viewerId,
      typingThrottle: const Duration(seconds: 3),
      readDebounce: const Duration(milliseconds: 5),
    );

    setUp(() {
      serverMessages = [
        messageJson(id: 'm-2', createdAt: '2026-11-30T08:02:00Z'),
        messageJson(id: 'm-1', createdAt: '2026-11-30T08:01:00Z'),
      ];
      backend
        ..on(
          'GET',
          '/api/conversations/$convId',
          (_) => (200, ok(conversationJson(blocked: false))),
        )
        ..on(
          'GET',
          '/api/conversations/$convId/messages',
          (_) => (200, ok(pageJson('messages', serverMessages))),
        )
        ..reply('POST', '/api/conversations/$convId/read', 200, ok(null));
    });

    test(
      'should load messages oldest first, subscribe and mark read',
      () async {
        final cubit = build();
        await cubit.load();
        await _settle();
        expect(cubit.state.status, ConversationChatStatus.success);
        expect(cubit.state.messages.map((m) => m.id), ['m-1', 'm-2']);
        expect(client.channels, {'conversation:$convId': 1});
        expect(
          backend.callsTo('POST', '/api/conversations/$convId/read'),
          isNotEmpty,
        );
        await cubit.close();
        expect(client.channels, isEmpty);
      },
    );

    test(
      'should not duplicate when WS echo arrives before send response',
      () async {
        backend.on('POST', '/api/conversations/$convId/messages', (_) async {
          // Server phát WS trước khi HTTP trả về
          client.emit(
            'conversation_message',
            messageJson(
              id: 'm-3',
              senderId: viewerId,
              content: 'Hello',
              createdAt: '2026-11-30T08:03:00Z',
            ),
          );
          return (
            201,
            ok(
              messageJson(
                id: 'm-3',
                senderId: viewerId,
                content: 'Hello',
                createdAt: '2026-11-30T08:03:00Z',
              ),
            ),
          );
        });
        final cubit = build();
        await cubit.load();
        await cubit.send('  Hello ');
        final ids = cubit.state.messages.map((m) => m.id).toList();
        expect(ids, ['m-1', 'm-2', 'm-3']);
        expect(cubit.state.messages.any((m) => m.isLocal), isFalse);
        // WS lặp lại lần nữa vẫn không trùng
        client.emit(
          'conversation_message',
          messageJson(
            id: 'm-3',
            senderId: viewerId,
            content: 'Hello',
            createdAt: '2026-11-30T08:03:00Z',
          ),
        );
        expect(cubit.state.messages.where((m) => m.id == 'm-3'), hasLength(1));
        await cubit.close();
      },
    );

    test('should keep failed local message and retry it', () async {
      var fail = true;
      backend.on('POST', '/api/conversations/$convId/messages', (_) {
        if (fail) return (500, err('X'));
        return (
          201,
          ok(
            messageJson(
              id: 'm-9',
              senderId: viewerId,
              content: 'Hi',
              createdAt: '2026-11-30T09:00:00Z',
            ),
          ),
        );
      });
      final cubit = build();
      await cubit.load();
      await cubit.send('Hi');
      final local = cubit.state.messages.last;
      expect(local.sendState, MessageSendState.failed);
      expect(cubit.state.actionSerial, 1);
      fail = false;
      await cubit.retry(local.localId!);
      expect(cubit.state.messages.last.id, 'm-9');
      expect(cubit.state.messages.any((m) => m.isLocal), isFalse);
      await cubit.close();
    });

    test(
      'should apply edit, delete and reaction events to the right message',
      () async {
        final cubit = build();
        await cubit.load();
        client
          ..emit(
            'message_edited',
            messageJson(
              id: 'm-1',
              content: 'Đã sửa',
              edited: true,
              createdAt: '2026-11-30T08:01:00Z',
            ),
          )
          ..emit('message_reaction', {
            'conversation_id': convId,
            'message_id': 'm-1',
            'user_id': peerId,
            'emoji': '❤️',
            'action': 'add',
          })
          ..emit('message_deleted', {
            'conversation_id': convId,
            'message_id': 'm-2',
          })
          // Hội thoại khác → bỏ qua
          ..emit('message_deleted', {
            'conversation_id': 'other',
            'message_id': 'm-1',
          });
        final m1 = cubit.state.messages.single;
        expect(m1.id, 'm-1');
        expect(m1.content, 'Đã sửa');
        expect(m1.isEdited, isTrue);
        expect(m1.reactions.single.userIds, [peerId]);
        await cubit.close();
      },
    );

    test('should not double count own reaction echoed by WS', () async {
      backend.reply(
        'POST',
        '/api/conversations/$convId/messages/m-1/reactions',
        200,
        ok(null),
      );
      final cubit = build();
      await cubit.load();
      await cubit.toggleReaction('m-1', '👍');
      client.emit('message_reaction', {
        'conversation_id': convId,
        'message_id': 'm-1',
        'user_id': viewerId,
        'emoji': '👍',
        'action': 'add',
      });
      final r = cubit.state.messages.first.reactions.single;
      expect(r.count, 1);
      await cubit.close();
    });

    test('should revert reaction when API fails', () async {
      backend.reply(
        'POST',
        '/api/conversations/$convId/messages/m-1/reactions',
        500,
        err('X'),
      );
      final cubit = build();
      await cubit.load();
      await cubit.toggleReaction('m-1', '👍');
      expect(cubit.state.messages.first.reactions, isEmpty);
      expect(cubit.state.actionFailure, isNotNull);
      await cubit.close();
    });

    test('should lock composer on blocked event and on blocked 403', () async {
      backend.reply(
        'POST',
        '/api/conversations/$convId/messages',
        403,
        err(conversationBlockedCode),
      );
      final cubit = build();
      await cubit.load();
      client.emit('conversation_blocked_changed', {
        'conversation_id': convId,
        'is_blocked': true,
      });
      expect(cubit.state.isBlocked, isTrue);
      await cubit.send('Hi');
      expect(
        backend.callsTo('POST', '/api/conversations/$convId/messages'),
        isEmpty,
      );

      client.emit('conversation_blocked_changed', {
        'conversation_id': convId,
        'is_blocked': false,
      });
      await cubit.send('Hi');
      expect(cubit.state.isBlocked, isTrue);
      expect(cubit.state.messages.last.sendState, MessageSendState.failed);
      await cubit.close();
    });

    test(
      'should keep WS changes that arrive while resync is in flight',
      () async {
        serverMessages = [
          messageJson(id: 'm-2', createdAt: '2026-11-30T08:02:00Z'),
          messageJson(id: 'm-1', createdAt: '2026-11-30T08:01:00Z'),
          messageJson(id: 'm-0', createdAt: '2026-11-30T07:00:00Z'),
        ];
        final cubit = build();
        await cubit.load();
        final gate = Completer<void>();
        // Resync trả snapshot cũ, chỉ có m-1, m-2, chậm hơn WS
        backend.on('GET', '/api/conversations/$convId/messages', (_) async {
          await gate.future;
          return (
            200,
            ok(
              pageJson('messages', [
                messageJson(id: 'm-2', createdAt: '2026-11-30T08:02:00Z'),
                messageJson(
                  id: 'm-1',
                  content: 'bản cũ',
                  createdAt: '2026-11-30T08:01:00Z',
                ),
              ]),
            ),
          );
        });
        client.reconnect();
        await _settle(5);
        client
          ..emit(
            'conversation_message',
            messageJson(id: 'm-15', createdAt: '2026-11-30T08:01:30Z'),
          )
          ..emit(
            'message_edited',
            messageJson(
              id: 'm-1',
              content: 'bản mới',
              createdAt: '2026-11-30T08:01:00Z',
            ),
          )
          ..emit('message_deleted', {
            'conversation_id': convId,
            'message_id': 'm-2',
          });
        gate.complete();
        await _settle();
        final ids = cubit.state.messages.map((m) => m.id).toList();
        // m-0 ngoài khoảng trang → giữ; m-15 tới qua WS → giữ; m-2 đã xoá → không hồi sinh
        expect(ids, ['m-0', 'm-1', 'm-15']);
        expect(cubit.state.messages[1].content, 'bản mới');
        await cubit.close();
      },
    );

    test('should defer mark read while app is in background', () async {
      final cubit = build();
      await cubit.load();
      await _settle();
      final before = backend
          .callsTo('POST', '/api/conversations/$convId/read')
          .length;
      cubit.appVisibilityChanged(foreground: false);
      client.emit(
        'conversation_message',
        messageJson(id: 'm-7', createdAt: '2026-11-30T09:00:00Z'),
      );
      await _settle();
      expect(
        backend.callsTo('POST', '/api/conversations/$convId/read'),
        hasLength(before),
      );
      cubit.appVisibilityChanged(foreground: true);
      await _settle();
      expect(
        backend.callsTo('POST', '/api/conversations/$convId/read'),
        hasLength(before + 1),
      );
      await cubit.close();
    });

    test('should fail with not found when channel is denied', () async {
      final cubit = build();
      await cubit.load();
      expect(realtime.isOpen(convId), isTrue);
      client.denied.add('conversation:$convId');
      expect(cubit.state.status, ConversationChatStatus.failure);
      // Bị gỡ → không còn tính là đang mở (unread vẫn tăng ở danh sách)
      expect(realtime.isOpen(convId), isFalse);
      await cubit.close();
      expect(realtime.isOpen(convId), isFalse);
    });

    test(
      'should reject non-UUID conversation id without calling API',
      () async {
        final cubit = ConversationChatCubit(
          repo,
          realtime,
          conversationId: '../admin',
          viewerId: viewerId,
        );
        await cubit.load();
        expect(cubit.state.status, ConversationChatStatus.failure);
        expect(backend.requests, isEmpty);
        await cubit.close();
      },
    );

    test('should resync on reconnect: add missed and drop deleted', () async {
      final cubit = build();
      await cubit.load();
      serverMessages = [
        messageJson(id: 'm-3', createdAt: '2026-11-30T08:03:00Z'),
        messageJson(id: 'm-1', createdAt: '2026-11-30T08:01:00Z'),
      ];
      // Chờ state thay vì delay cố định (máy bận dễ flaky)
      final synced = cubit.stream.firstWhere(
        (s) => s.messages.any((m) => m.id == 'm-3'),
      );
      client.reconnect();
      await synced.timeout(const Duration(seconds: 5));
      expect(cubit.state.messages.map((m) => m.id), ['m-1', 'm-3']);
      await cubit.close();
    });

    test('should track typing of others and throttle own typing', () async {
      final cubit = build();
      await cubit.load();
      client
        ..emit('conversation_typing', {
          'conversation_id': convId,
          'user_id': peerId,
          'user_name': 'Peer',
          'is_typing': true,
        })
        ..emit('conversation_typing', {
          'conversation_id': convId,
          'user_id': viewerId,
          'user_name': 'Me',
          'is_typing': true,
        });
      expect(cubit.state.typingNames, {peerId: 'Peer'});
      client.emit(
        'conversation_message',
        messageJson(id: 'm-5', createdAt: '2026-11-30T08:05:00Z'),
      );
      expect(cubit.state.typingNames, isEmpty);

      cubit
        ..composerChanged('a')
        ..composerChanged('ab');
      expect(client.sent, hasLength(1));
      expect(client.sent.single.$2, {
        'conversation_id': convId,
        'is_typing': true,
      });
      cubit.composerChanged('');
      expect((client.sent.last.$2! as Map)['is_typing'], isFalse);
      await cubit.close();
    });
  });

  group('ConversationListCubit', () {
    test('should merge page 1 on reconnect without dropping page 2', () async {
      var round = 0;
      backend.on('GET', '/api/conversations', (r) {
        final page = r.queryParameters['page'];
        if (page == 2) {
          return (
            200,
            ok(
              pageJson(
                'conversations',
                [
                  conversationJson(
                    id: convUuid('old'),
                    lastMessageAt: '2026-10-01T00:00:00Z',
                  ),
                ],
                total: 2,
                page: 2,
                limit: 1,
              ),
            ),
          );
        }
        round++;
        return (
          200,
          ok(
            pageJson(
              'conversations',
              [
                conversationJson(
                  lastMessage: messageJson(content: 'lần $round'),
                ),
              ],
              total: 2,
              limit: 1,
            ),
          ),
        );
      });
      final cubit = ConversationListCubit(repo, realtime, viewerId: viewerId);
      await cubit.load();
      await cubit.loadMore();
      expect(cubit.state.conversations, hasLength(2));
      client.reconnect();
      await _settle();
      expect(cubit.state.conversations, hasLength(2));
      expect(cubit.state.conversations.first.lastMessage!.content, 'lần 2');
      expect(cubit.state.page, 2);
      await cubit.close();
    });

    test('should sort pinned first and update on realtime message', () async {
      backend.reply(
        'GET',
        '/api/conversations',
        200,
        ok(
          pageJson('conversations', [
            conversationJson(
              id: convUuid('c-a'),
              lastMessage: messageJson(
                id: 'a1',
                conversationId: convUuid('c-a'),
                createdAt: '2026-11-30T10:00:00Z',
              ),
            ),
            conversationJson(
              id: convUuid('c-b'),
              lastMessage: messageJson(
                id: 'b1',
                conversationId: convUuid('c-b'),
                createdAt: '2026-11-30T09:00:00Z',
              ),
            ),
            conversationJson(
              id: convUuid('c-p'),
              pinned: true,
              lastMessage: messageJson(
                id: 'p1',
                conversationId: convUuid('c-p'),
                createdAt: '2026-11-01T09:00:00Z',
              ),
            ),
          ]),
        ),
      );
      final cubit = ConversationListCubit(repo, realtime, viewerId: viewerId);
      await cubit.load();
      expect(cubit.state.conversations.map((c) => c.id), [
        convUuid('c-p'),
        convUuid('c-a'),
        convUuid('c-b'),
      ]);
      // Danh sách không subscribe từng hội thoại (dựa vào kênh cá nhân)
      expect(client.channels, isEmpty);

      client.emit(
        'conversation_message',
        messageJson(
          id: 'b2',
          conversationId: convUuid('c-b'),
          content: 'Mới',
          createdAt: '2026-11-30T11:00:00Z',
        ),
      );
      expect(cubit.state.conversations.map((c) => c.id), [
        convUuid('c-p'),
        convUuid('c-b'),
        convUuid('c-a'),
      ]);
      final b = cubit.state.conversations[1];
      expect(b.unreadCount, 1);
      expect(b.lastMessage!.content, 'Mới');

      // Tin của chính mình không tăng chưa đọc
      client.emit(
        'conversation_message',
        messageJson(
          id: 'a2',
          conversationId: convUuid('c-a'),
          senderId: viewerId,
          createdAt: '2026-11-30T12:00:00Z',
        ),
      );
      expect(cubit.state.conversations[1].id, convUuid('c-a'));
      expect(cubit.state.conversations[1].unreadCount, 0);

      backend.reply(
        'POST',
        '/api/conversations/${convUuid('c-b')}/read',
        200,
        ok(null),
      );
      await repo.markRead(convUuid('c-b'));
      await _settle(0);
      expect(
        cubit.state.conversations
            .firstWhere((c) => c.id == convUuid('c-b'))
            .unreadCount,
        0,
      );
      await cubit.close();
      expect(client.channels, isEmpty);
    });

    test('should toggle pin through API and report failure', () async {
      backend
        ..reply(
          'GET',
          '/api/conversations',
          200,
          ok(pageJson('conversations', [conversationJson()])),
        )
        ..reply('POST', '/api/conversations/$convId/pin', 200, ok(null))
        ..reply('POST', '/api/conversations/$convId/mute', 500, err('X'));
      final cubit = ConversationListCubit(repo, realtime, viewerId: viewerId);
      await cubit.load();
      await cubit.togglePinned(convId);
      expect(cubit.state.conversations.single.isPinned, isTrue);
      await cubit.toggleMuted(convId);
      expect(cubit.state.conversations.single.isMuted, isFalse);
      expect(cubit.state.actionSerial, 1);
      await cubit.close();
    });
  });

  group('MessagesUnreadCubit', () {
    test(
      'should refresh badge from personal channel without watching conversations',
      () async {
        var total = 2;
        backend.on(
          'GET',
          '/api/messages/unread',
          (_) =>
              (200, ok({'total_unread': total, 'conversations': <Object>[]})),
        );
        final cubit = MessagesUnreadCubit(
          repo,
          realtime,
          debounce: const Duration(milliseconds: 5),
        );
        await cubit.start();
        expect(cubit.state.total, 2);
        expect(client.channels, isEmpty);
        expect(client.connectCalls, greaterThan(0));
        expect(backend.callsTo('GET', '/api/conversations'), isEmpty);

        total = 3;
        final refreshed = cubit.stream.firstWhere((s) => s.total == 3);
        client.emit('conversation_new_message', {
          'conversation_id': convUuid('fresh'),
          'message_id': 'z',
          'sender_id': peerId,
          'sender_name': 'peer',
          'type': 'TEXT',
          'preview': 'Hi',
          'is_muted': false,
          'created_at': '2026-12-01T08:00:00Z',
        });
        await refreshed.timeout(const Duration(seconds: 5));

        total = 4;
        final created = cubit.stream.firstWhere((s) => s.total == 4);
        client.emit('conversation_created', {
          'conversation_id': convUuid('dm'),
          'type': 'DIRECT',
          'created_by': peerId,
          'created_at': '2026-12-01T08:00:00Z',
        });
        await created.timeout(const Duration(seconds: 5));
        await cubit.close();
        expect(client.channels, isEmpty);
      },
    );

    test('should refresh on reconnect and on full message packet', () async {
      var total = 1;
      backend.on(
        'GET',
        '/api/messages/unread',
        (_) => (200, ok({'total_unread': total, 'conversations': <Object>[]})),
      );
      final cubit = MessagesUnreadCubit(
        repo,
        realtime,
        debounce: const Duration(milliseconds: 5),
      );
      await cubit.start();
      total = 2;
      final reconnected = cubit.stream.firstWhere((s) => s.total == 2);
      client.reconnect();
      await reconnected.timeout(const Duration(seconds: 5));
      total = 3;
      final refreshed = cubit.stream.firstWhere((s) => s.total == 3);
      client.emit('conversation_message', messageJson(id: 'z'));
      await refreshed.timeout(const Duration(seconds: 5));
      await cubit.close();
    });
  });

  group('MessageSearchCubit', () {
    test('should debounce, skip short query and drop stale result', () async {
      backend.on('GET', '/api/messages/search', (r) async {
        final q = r.queryParameters['q'];
        if (q == 'old') {
          await Future<void>.delayed(const Duration(milliseconds: 60));
        }
        return (200, ok(pageJson('messages', [messageJson(id: 'r-$q')])));
      });
      final cubit = MessageSearchCubit(repo, debounce: Duration.zero)
        ..queryChanged('a');
      await _settle();
      expect(backend.requests, isEmpty);
      cubit.queryChanged('old');
      await _settle(10);
      cubit.queryChanged('new');
      await _settle(120);
      expect(cubit.state.query, 'new');
      expect(cubit.state.results.single.id, 'r-new');
      await cubit.close();
    });
  });
}
