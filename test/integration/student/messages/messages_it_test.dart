@Timeout(Duration(seconds: 60))
library;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/bloc/messages/conversation_list_cubit.dart';
import 'package:study/features/student/bloc/messages/message_search_cubit.dart';
import 'package:study/features/student/data/messages/messages_api_client.dart';
import 'package:study/features/student/data/messages/messages_realtime.dart';
import 'package:study/features/student/data/messages/messages_repository.dart';
import 'package:study/features/student/presentation/messages/conversation_chat_screen.dart';
import 'package:study/features/student/presentation/messages/conversations_screen.dart';
import 'package:study/widgets/chat/chat.dart';

import '../../../features/student/messages/messages_fixtures.dart';
import '../support/student_it_harness.dart';

// Xen kẽ pump fake zone + chờ thật để Dio hoàn tất
Future<void> _settle(WidgetTester tester, [int rounds = 15]) async {
  for (var i = 0; i < rounds; i++) {
    await tester.pump(const Duration(milliseconds: 20));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 2)),
    );
  }
}

void main() {
  group('ConversationsScreen', () {
    late FakeBackend backend;
    late MessagesRepository repo;
    late FakeRealtimeClient client;
    late MessagesRealtime realtime;
    late ChatDraftStore drafts;

    setUp(() {
      backend = FakeBackend();
      repo = MessagesRepositoryImpl(MessagesApiClient(fakeDio(backend)));
      client = FakeRealtimeClient();
      realtime = MessagesRealtime(client);
      drafts = ChatDraftStore();
      backend
        ..reply(
          'GET',
          '/api/conversations',
          200,
          ok(
            pageJson('conversations', [
              conversationJson(
                lastMessage: messageJson(
                  senderId: viewerId,
                  content: 'Chào bạn',
                ),
                unread: 0,
              ),
              conversationJson(
                id: convUuid('c-g'),
                type: 'GROUP',
                name: 'Nhóm Toán',
                unread: 4,
                lastMessage: messageJson(
                  id: 'g1',
                  conversationId: convUuid('c-g'),
                  content: 'Bài 3 làm sao?',
                  createdAt: '2026-11-30T07:00:00Z',
                ),
              ),
            ]),
          ),
        )
        ..reply(
          'GET',
          '/api/conversations/$convId',
          200,
          ok(conversationJson(blocked: false)),
        )
        ..reply(
          'GET',
          '/api/conversations/$convId/messages',
          200,
          ok(
            pageJson('messages', [
              messageJson(
                id: 'm-2',
                senderId: viewerId,
                content: 'Chào bạn',
                createdAt: '2026-11-30T08:02:00Z',
              ),
              messageJson(id: 'm-1', createdAt: '2026-11-30T08:01:00Z'),
            ]),
          ),
        )
        ..reply('POST', '/api/conversations/$convId/read', 200, ok(null));
    });

    tearDown(() => client.dispose());

    Widget app() => MultiRepositoryProvider(
      providers: [
        RepositoryProvider<MessagesRepository>.value(value: repo),
        RepositoryProvider.value(value: realtime),
        RepositoryProvider.value(value: drafts),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) =>
                ConversationListCubit(repo, realtime, viewerId: viewerId)
                  ..load(),
          ),
          BlocProvider(
            create: (_) => MessageSearchCubit(repo, debounce: Duration.zero),
          ),
        ],
        child: const ConversationsScreen(viewerId: viewerId),
      ),
    );

    testWidgets('should show list, update realtime and chat end to end', (
      tester,
    ) async {
      setViewport(tester, kStudentViewports['android-360']!);
      await tester.pumpWidget(studentApp(app()));
      await _settle(tester);

      expect(find.text('Bạn Peer'), findsOneWidget);
      expect(find.text('Bạn: Chào bạn'), findsOneWidget);
      expect(find.text('Nhóm Toán'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);

      // Tin mới qua kênh cá nhân user:<id> → lên đầu, tăng chưa đọc
      client.emit('conversation_new_message', {
        'conversation_id': convId,
        'message_id': 'm-3',
        'sender_id': peerId,
        'sender_name': 'peer',
        'type': 'TEXT',
        'preview': 'Có ở đó không?',
        'is_muted': false,
        'created_at': '2026-11-30T09:00:00Z',
      });
      await tester.pump();
      await tester.pump();
      expect(find.text('Có ở đó không?'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);

      await tester.tap(find.text('Bạn Peer'));
      await _settle(tester);
      expect(find.byType(ConversationChatScreen), findsOneWidget);
      expect(find.text('Xin chào'), findsOneWidget);
      expect(
        backend.callsTo('POST', '/api/conversations/$convId/read'),
        isNotEmpty,
      );

      // Gửi tin
      backend.reply(
        'POST',
        '/api/conversations/$convId/messages',
        201,
        ok(
          messageJson(
            id: 'm-4',
            senderId: viewerId,
            content: 'Mình đây',
            createdAt: '2026-11-30T09:01:00Z',
          ),
        ),
      );
      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('chat-composer')),
          matching: find.byType(TextField),
        ),
        'Mình đây',
      );
      await tester.pump();
      await tester.tap(find.byIcon(Icons.send));
      await _settle(tester);
      expect(
        backend
            .callsTo('POST', '/api/conversations/$convId/messages')
            .single
            .data,
        {'content': 'Mình đây', 'type': 'TEXT'},
      );
      expect(find.text('Mình đây'), findsOneWidget);

      // Sửa realtime áp đúng tin
      client.emit(
        'message_edited',
        messageJson(
          id: 'm-1',
          content: 'Xin chào (sửa)',
          createdAt: '2026-11-30T08:01:00Z',
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.text('Xin chào (sửa)'), findsOneWidget);

      // Bị chặn → khoá ô nhập
      client.emit('conversation_blocked_changed', {
        'conversation_id': convId,
        'is_blocked': true,
      });
      await tester.pump();
      await tester.pump();
      expect(find.byType(TextField), findsNothing);
      expectNoRenderErrors(tester);

      // Thoát chat → bỏ subscribe; list dùng kênh cá nhân, không giữ kênh hội thoại
      Navigator.of(tester.element(find.byType(ConversationChatScreen))).pop();
      await _settle(tester, 30);
      expect(client.channels['conversation:$convId'], isNull);
    });

    testWidgets('should keep text when edit fails and exit edit on delete', (
      tester,
    ) async {
      backend.reply(
        'PUT',
        '/api/conversations/$convId/messages/m-2',
        500,
        err('X'),
      );
      await tester.pumpWidget(studentApp(app()));
      await _settle(tester);
      await tester.tap(find.text('Bạn Peer'));
      await _settle(tester);
      await tester.longPress(find.text('Chào bạn').last);
      await _settle(tester, 20);
      await tester.tap(find.text('Sửa'));
      await _settle(tester, 20);
      final field = find.descendant(
        of: find.byKey(const Key('chat-composer')),
        matching: find.byType(TextField),
      );
      expect(tester.widget<TextField>(field).controller!.text, 'Chào bạn');
      await tester.enterText(field, 'Chào lại');
      await tester.pump();
      await tester.tap(find.byIcon(Icons.check));
      await _settle(tester);
      expect(
        backend.callsTo('PUT', '/api/conversations/$convId/messages/m-2'),
        hasLength(1),
      );
      // Lỗi → vẫn ở chế độ sửa, giữ text vừa nhập
      expect(find.text('Đang sửa tin nhắn'), findsOneWidget);
      expect(tester.widget<TextField>(field).controller!.text, 'Chào lại');

      client.emit('message_deleted', {
        'conversation_id': convId,
        'message_id': 'm-2',
      });
      await _settle(tester, 20);
      expect(find.text('Đang sửa tin nhắn'), findsNothing);
      expect(find.text('Tin nhắn bạn đang sửa đã bị xoá.'), findsOneWidget);
      expectNoRenderErrors(tester);
    });

    testWidgets('should search messages and show results', (tester) async {
      backend.reply(
        'GET',
        '/api/messages/search',
        200,
        ok(
          pageJson('messages', [
            messageJson(id: 's-1', content: 'đáp án bài 3'),
          ]),
        ),
      );
      await tester.pumpWidget(studentApp(app()));
      await _settle(tester);
      await tester.enterText(find.byType(TextField).first, 'đáp án');
      await _settle(tester);
      expect(
        backend.callsTo('GET', '/api/messages/search').single.queryParameters,
        containsPair('q', 'đáp án'),
      );
      expect(find.byKey(const Key('search-result-s-1')), findsOneWidget);
      expect(find.text('đáp án bài 3'), findsOneWidget);
      expectNoRenderErrors(tester);
    });

    testWidgets('should show error with retry when list fails', (tester) async {
      backend.reply('GET', '/api/conversations', 500, err('X'));
      await tester.pumpWidget(studentApp(app()));
      await _settle(tester);
      expect(find.text('Bạn Peer'), findsNothing);
      backend.reply(
        'GET',
        '/api/conversations',
        200,
        ok(pageJson('conversations', [conversationJson()])),
      );
      await tester.tap(find.byType(FilledButton).first);
      await _settle(tester);
      expect(find.text('Bạn Peer'), findsOneWidget);
    });
  });
}
