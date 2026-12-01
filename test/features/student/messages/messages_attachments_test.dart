import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/realtime/realtime_event.dart';
import 'package:study/features/student/bloc/messages/conversation_chat_cubit.dart';
import 'package:study/features/student/bloc/messages/conversation_list_cubit.dart';
import 'package:study/features/student/data/messages/message_models.dart';
import 'package:study/features/student/data/messages/messages_api_client.dart';
import 'package:study/features/student/data/messages/messages_realtime.dart';
import 'package:study/features/student/data/messages/messages_repository.dart';
import 'package:study/features/student/presentation/messages/conversations_screen.dart';
import 'package:study/l10n/app_localizations.dart';

import '../../../integration/student/support/student_it_harness.dart';
import 'messages_fixtures.dart';

Map<String, Object?> attachmentJson({
  String id = 'a-1',
  String name = 'bai-tap.pdf',
  String url = 'https://files.example.com/a-1?sig=x',
  String? expiresAt = '2099-01-01T00:00:00Z',
  int size = 2048,
  String mime = 'application/pdf',
}) => {
  'id': id,
  'file_name': name,
  'file_url': url,
  'url_expires_at': ?expiresAt,
  'file_size': size,
  'mime_type': mime,
};

Map<String, Object?> newMessageEvent({
  required String conversationId,
  String messageId = 'n-1',
  String preview = 'Tin mới',
  bool muted = false,
  int attachments = 0,
  String type = 'TEXT',
  String createdAt = '2026-12-01T09:00:00Z',
}) => {
  'conversation_id': conversationId,
  'message_id': messageId,
  'sender_id': peerId,
  'sender_name': 'peer',
  'type': type,
  'preview': preview,
  'is_muted': muted,
  'created_at': createdAt,
  'attachment_count': ?(attachments > 0 ? attachments : null),
};

// Chờ điều kiện (tối đa 5s) thay vì delay cố định
Future<void> _until(bool Function() done) async {
  final end = DateTime.now().add(const Duration(seconds: 5));
  while (!done()) {
    if (DateTime.now().isAfter(end)) fail('timeout');
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
}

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

  group('MessageAttachment', () {
    test('should parse attachments and keep https link only', () {
      final m = ConversationMessage.tryParse({
        ...messageJson(content: ''),
        'type': 'IMAGE',
        'attachments': [
          attachmentJson(id: 'img', name: 'a.png', mime: 'image/png'),
          attachmentJson(id: 'bad', url: 'ftp://files.example.com/x'),
        ],
      })!;
      expect(m.attachments.map((a) => a.id), ['img', 'bad']);
      expect(m.attachments.first.isImage, isTrue);
      expect(m.attachments.first.fileSize, 2048);
      expect(m.attachments.first.safeUri, isNotNull);
      expect(m.attachments.last.safeUri, isNull);
      expect(m.attachments.last.isExpired(), isTrue);
    });

    test('should be expired near url_expires_at', () {
      final at = DateTime.utc(2026, 12, 1, 10);
      final a = MessageAttachment(
        id: 'a',
        url: 'https://x.example.com/f',
        urlExpiresAt: at,
      );
      expect(a.isExpired(now: at.subtract(const Duration(minutes: 5))), false);
      expect(a.isExpired(now: at.subtract(const Duration(seconds: 10))), true);
    });

    test('should validate type and size before upload', () {
      expect(validateAttachment('a.PNG', 10), isNull);
      expect(validateAttachment('bao-cao.docx', attachmentMaxBytes), isNull);
      expect(
        validateAttachment('a.exe', 10),
        AttachmentErrorCodes.typeNotAllowed,
      );
      expect(
        validateAttachment('a.heic', 10),
        AttachmentErrorCodes.typeNotAllowed,
      );
      expect(
        validateAttachment('a.pdf', attachmentMaxBytes + 1),
        AttachmentErrorCodes.tooLarge,
      );
      expect(validateAttachment('a.txt', 0), AttachmentErrorCodes.fileRequired);
    });
  });

  group('MessagesRepositoryImpl attachments', () {
    late Directory dir;
    late File file;

    setUp(() {
      dir = Directory.systemTemp.createTempSync('msg-att');
      file = File('${dir.path}/a.pdf')..writeAsBytesSync([37, 80, 68, 70]);
    });

    tearDown(() => dir.deleteSync(recursive: true));

    test('should upload multipart file and parse upload id', () async {
      backend.reply(
        'POST',
        '/api/attachments/upload',
        201,
        ok({
          'upload_id': 'u-1',
          'file_name': 'a.pdf',
          'mime_type': 'application/pdf',
          'file_size': 4,
          'created_at': '2026-12-01T00:00:00Z',
        }),
      );
      final up = (await repo.uploadAttachment(file.path, 'a.pdf')).valueOrNull!;
      expect(up.uploadId, 'u-1');
      expect(up.fileSize, 4);
      final data = backend.requests.single.data as FormData;
      expect(data.files.single.key, 'file');
      expect(data.files.single.value.filename, 'a.pdf');
    });

    test('should keep backend upload error codes', () async {
      backend.reply(
        'POST',
        '/api/attachments/upload',
        400,
        err(AttachmentErrorCodes.typeNotAllowed),
      );
      final f = (await repo.uploadAttachment(file.path, 'a.pdf')).errorOrNull;
      expect(f, isA<ServerFailure>());
      expect((f! as ServerFailure).code, AttachmentErrorCodes.typeNotAllowed);

      // 413 từ giới hạn body không có code → vẫn là quá lớn
      backend.reply('POST', '/api/attachments/upload', 413, null);
      final big = (await repo.uploadAttachment(file.path, 'a.pdf')).errorOrNull;
      expect((big! as ServerFailure).code, AttachmentErrorCodes.tooLarge);
    });

    test('should map missing local file to file required', () async {
      final f = (await repo.uploadAttachment(
        '${dir.path}/missing.pdf',
        'missing.pdf',
      )).errorOrNull;
      expect((f! as ServerFailure).code, AttachmentErrorCodes.fileRequired);
      expect(backend.requests, isEmpty);
    });

    test('should send attachment ids without type and blank content', () async {
      backend.reply(
        'POST',
        '/api/conversations/$convId/messages',
        201,
        ok({
          ...messageJson(id: 'm-9', senderId: viewerId, content: ''),
          'type': 'FILE',
          'attachments': [attachmentJson()],
        }),
      );
      final m = (await repo.sendMessage(
        convId,
        '',
        attachmentIds: ['u-1', 'u-1', 'u-2'],
      )).valueOrNull!;
      expect(backend.requests.single.data, {
        'attachments': ['u-1', 'u-2'],
      });
      expect(m.attachments.single.fileName, 'bai-tap.pdf');

      await repo.sendMessage(convId, 'Xem nhé', attachmentIds: ['u-3']);
      expect(backend.requests.last.data, {
        'content': 'Xem nhé',
        'attachments': ['u-3'],
      });
    });

    test('should percent-encode emoji exactly once when removing', () async {
      backend.on(
        'DELETE',
        '/api/conversations/$convId/messages/m-1/reactions/:e',
        (_) => (200, ok(null)),
      );
      // '#' chưa encode sẽ thành fragment và mất khỏi path
      final r = await repo.setReaction(convId, 'm-1', '#️⃣', add: false);
      expect(r.isSuccess, isTrue);
      final uri = backend.requests.single.uri.toString();
      expect(uri, endsWith('/reactions/%23%EF%B8%8F%E2%83%A3'));
      expect(uri, isNot(contains('%25')));

      await repo.setReaction(convId, 'm-1', '👍', add: false);
      expect(
        backend.requests.last.uri.toString(),
        endsWith('/reactions/%F0%9F%91%8D'),
      );
    });
  });

  group('conversationPreview', () {
    test('should show [Ảnh]/[Tệp] when last message has no text', () {
      final l10n = lookupAppLocalizations(const Locale('vi'));
      Conversation conv(Map<String, Object?> last) =>
          Conversation.tryParse(conversationJson(lastMessage: last))!;
      final image = conv({
        ...messageJson(content: ''),
        'type': 'IMAGE',
        'attachments': [attachmentJson(name: 'a.jpg', mime: 'image/jpeg')],
      });
      final file = conv({
        ...messageJson(content: ''),
        'type': 'FILE',
        'attachments': [attachmentJson()],
      });
      final text = conv({
        ...messageJson(content: 'Xem tệp'),
        'attachments': [attachmentJson()],
      });
      expect(conversationPreview(l10n, image, viewerId), '[Ảnh]');
      expect(conversationPreview(l10n, file, viewerId), '[Tệp]');
      expect(conversationPreview(l10n, text, viewerId), 'Xem tệp');
      // Bản rút gọn từ kênh cá nhân chỉ có số tệp
      final light = Conversation(
        id: convId,
        lastMessage: const ChatConversationActivity(
          convId,
          messageId: 'n',
          type: 'FILE',
          attachmentCount: 1,
        ).toPreviewMessage(),
      );
      expect(conversationPreview(l10n, light, viewerId), '[Tệp]');
    });
  });

  group('parseChatRealtimeEvent', () {
    test('should parse personal channel events', () {
      final e =
          parseChatRealtimeEvent(
                RealtimeEvent(
                  'conversation_new_message',
                  newMessageEvent(
                    conversationId: convId,
                    preview: '',
                    attachments: 2,
                    type: 'IMAGE',
                    muted: true,
                  ),
                ),
              )!
              as ChatConversationActivity;
      expect(e.conversationId, convId);
      expect(e.isMuted, isTrue);
      expect(e.attachmentCount, 2);
      final preview = e.toPreviewMessage();
      expect(preview.id, 'n-1');
      expect(preview.attachmentCount, 2);
      expect(preview.isImageOnly, isTrue);

      final created = parseChatRealtimeEvent(
        const RealtimeEvent('conversation_created', {
          'conversation_id': convId,
          'type': 'DIRECT',
        }),
      );
      expect(created, const ChatConversationCreated(convId));
      expect(
        parseChatRealtimeEvent(
          const RealtimeEvent('conversation_new_message', {'x': 1}),
        ),
        isNull,
      );
    });
  });

  group('ConversationListCubit personal channel', () {
    final a = convUuid('c-a');
    final b = convUuid('c-b');
    var listCalls = 0;

    setUp(() {
      listCalls = 0;
      backend.on('GET', '/api/conversations', (_) {
        listCalls++;
        return (
          200,
          ok(
            pageJson('conversations', [
              conversationJson(
                id: a,
                lastMessage: messageJson(
                  id: 'a1',
                  conversationId: a,
                  createdAt: '2026-11-30T10:00:00Z',
                ),
              ),
              conversationJson(
                id: b,
                lastMessage: messageJson(
                  id: 'b1',
                  conversationId: b,
                  createdAt: '2026-11-30T09:00:00Z',
                ),
              ),
            ]),
          ),
        );
      });
    });

    test('should move conversation to top with preview and unread', () async {
      final cubit = ConversationListCubit(repo, realtime, viewerId: viewerId);
      await cubit.load();
      expect(client.channels, isEmpty);
      client.emit(
        'conversation_new_message',
        newMessageEvent(conversationId: b, preview: 'Chào em'),
      );
      final top = cubit.state.conversations.first;
      expect(top.id, b);
      expect(top.lastMessage!.content, 'Chào em');
      expect(top.unreadCount, 1);

      // Gói đầy đủ cùng id (nếu có) không cộng thêm
      client.emit(
        'conversation_message',
        messageJson(
          id: 'n-1',
          conversationId: b,
          content: 'Chào em',
          createdAt: '2026-12-01T09:00:00Z',
        ),
      );
      expect(cubit.state.conversations.first.unreadCount, 1);
      await cubit.close();
    });

    test(
      'should count muted unread like server but skip open conversation',
      () async {
        final cubit = ConversationListCubit(repo, realtime, viewerId: viewerId);
        await cubit.load();
        client.emit(
          'conversation_new_message',
          newMessageEvent(conversationId: b, muted: true, messageId: 'x1'),
        );
        expect(cubit.state.conversations.first.id, b);
        // Server IncrementUnreadExcept không xét mute
        expect(cubit.state.conversations.first.unreadCount, 1);
        expect(cubit.state.conversations.first.isMuted, isTrue);

        realtime.watch(a);
        client.emit(
          'conversation_new_message',
          newMessageEvent(
            conversationId: a,
            messageId: 'x2',
            createdAt: '2026-12-01T10:00:00Z',
          ),
        );
        expect(cubit.state.conversations.first.id, a);
        expect(cubit.state.conversations.first.unreadCount, 0);
        realtime.unwatch(a);
        await cubit.close();
      },
    );

    test(
      'should reload list for unknown or newly created conversation',
      () async {
        final cubit = ConversationListCubit(repo, realtime, viewerId: viewerId);
        await cubit.load();
        expect(listCalls, 1);
        client.emit(
          'conversation_new_message',
          newMessageEvent(conversationId: convUuid('other')),
        );
        await _until(() => listCalls == 2);
        client.emit('conversation_created', {
          'conversation_id': convUuid('dm'),
          'type': 'DIRECT',
        });
        await _until(() => listCalls == 3);
        await cubit.close();
      },
    );
  });

  group('ConversationChatCubit attachments', () {
    late Directory dir;
    late File file;
    late List<Map<String, Object?>> serverMessages;
    late List<Uri> opened;
    late bool openResult;

    ConversationChatCubit build() => ConversationChatCubit(
      repo,
      realtime,
      conversationId: convId,
      viewerId: viewerId,
      readDebounce: const Duration(milliseconds: 5),
      openUrl: (uri) async {
        opened.add(uri);
        return openResult;
      },
    );

    setUp(() {
      opened = [];
      openResult = true;
      dir = Directory.systemTemp.createTempSync('msg-att');
      file = File('${dir.path}/a.pdf')..writeAsBytesSync([37, 80, 68, 70]);
      serverMessages = [messageJson(id: 'm-1')];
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

    tearDown(() => dir.deleteSync(recursive: true));

    test('should reject invalid file on client without uploading', () async {
      final cubit = build();
      await cubit.load();
      await cubit.addAttachment(
        path: file.path,
        fileName: 'virus.exe',
        fileSize: 10,
      );
      await cubit.addAttachment(
        path: file.path,
        fileName: 'big.pdf',
        fileSize: attachmentMaxBytes + 1,
      );
      expect(backend.callsTo('POST', '/api/attachments/upload'), isEmpty);
      expect(cubit.state.pendingAttachments, isEmpty);
      expect(
        (cubit.state.actionFailure! as ServerFailure).code,
        AttachmentErrorCodes.tooLarge,
      );
      expect(cubit.state.actionSerial, 2);
      await cubit.close();
    });

    test('should upload, then send attachments with empty text', () async {
      final gate = Completer<void>();
      backend
        ..on('POST', '/api/attachments/upload', (_) async {
          await gate.future;
          return (201, ok({'upload_id': 'u-1', 'file_name': 'a.pdf'}));
        })
        ..on(
          'POST',
          '/api/conversations/$convId/messages',
          (_) => (
            201,
            ok({
              ...messageJson(
                id: 'm-2',
                senderId: viewerId,
                content: '',
                createdAt: '2026-11-30T09:00:00Z',
              ),
              'type': 'FILE',
              'attachments': [attachmentJson()],
            }),
          ),
        );
      final cubit = build();
      await cubit.load();
      final upload = cubit.addAttachment(
        path: file.path,
        fileName: 'a.pdf',
        fileSize: 4,
      );
      expect(cubit.state.uploadingAttachments, isTrue);
      // Đang tải → chưa gửi được
      await cubit.send('');
      expect(
        backend.callsTo('POST', '/api/conversations/:id/messages'),
        isEmpty,
      );
      gate.complete();
      await upload;
      expect(cubit.state.pendingAttachments.single.uploadId, 'u-1');

      await cubit.send('');
      final sent = backend.callsTo('POST', '/api/conversations/:id/messages');
      expect(sent.single.data, {
        'attachments': ['u-1'],
      });
      expect(cubit.state.pendingAttachments, isEmpty);
      final m = cubit.state.messages.last;
      expect(m.id, 'm-2');
      expect(m.attachments.single.fileName, 'bai-tap.pdf');
      await cubit.close();
    });

    test('should cancel upload when removing pending file', () async {
      final gate = Completer<void>();
      backend.on('POST', '/api/attachments/upload', (r) async {
        await gate.future;
        return (201, ok({'upload_id': 'u-1'}));
      });
      final cubit = build();
      await cubit.load();
      final upload = cubit.addAttachment(
        path: file.path,
        fileName: 'a.pdf',
        fileSize: 4,
      );
      final key = cubit.state.pendingAttachments.single.key;
      cubit.removeAttachment(key);
      expect(cubit.state.pendingAttachments, isEmpty);
      gate.complete();
      await upload;
      expect(cubit.state.pendingAttachments, isEmpty);
      expect(cubit.state.actionSerial, 0);
      await cubit.close();
    });

    test('should reload messages for a fresh link when expired', () async {
      serverMessages = [
        {
          ...messageJson(id: 'm-1', content: ''),
          'attachments': [
            attachmentJson(
              url: 'https://files.example.com/old',
              expiresAt: '2020-01-01T00:00:00Z',
            ),
          ],
        },
      ];
      final cubit = build();
      await cubit.load();
      final before = backend.callsTo('GET', '/api/conversations/:id/messages');
      serverMessages = [
        {
          ...messageJson(id: 'm-1', content: ''),
          'attachments': [attachmentJson(url: 'https://files.example.com/new')],
        },
      ];
      await cubit.openAttachment('m-1', 'a-1');
      expect(
        backend.callsTo('GET', '/api/conversations/:id/messages').length,
        before.length + 1,
      );
      expect(opened.single.toString(), 'https://files.example.com/new');
      expect(cubit.state.openingAttachmentId, isNull);
      expect(cubit.state.actionFailure, isNull);
      await cubit.close();
    });

    Future<ConversationChatCubit> withUploaded() async {
      backend.on(
        'POST',
        '/api/attachments/upload',
        (_) => (201, ok({'upload_id': 'u-1', 'file_name': 'a.pdf'})),
      );
      final cubit = build();
      await cubit.load();
      await cubit.addAttachment(
        path: file.path,
        fileName: 'a.pdf',
        fileSize: 4,
      );
      return cubit;
    }

    test('should drop local and resync when upload was already used', () async {
      final cubit = await withUploaded();
      backend.reply(
        'POST',
        '/api/conversations/$convId/messages',
        409,
        err(AttachmentErrorCodes.alreadyUsed),
      );
      // Server đã tạo tin (vd request trước timeout) → resync thấy tin
      serverMessages = [
        {
          ...messageJson(
            id: 'm-2',
            senderId: viewerId,
            content: '',
            createdAt: '2026-11-30T09:00:00Z',
          ),
          'attachments': [attachmentJson()],
        },
        messageJson(id: 'm-1'),
      ];
      final synced = cubit.stream.firstWhere(
        (s) => s.messages.any((m) => m.id == 'm-2'),
      );
      await cubit.send('');
      await synced.timeout(const Duration(seconds: 5));
      expect(cubit.state.messages.any((m) => m.isLocal), isFalse);
      expect(cubit.state.actionFailure, isNull);
      await cubit.close();
    });

    test('should reject local when upload is gone and block retry', () async {
      final cubit = await withUploaded();
      backend.reply(
        'POST',
        '/api/conversations/$convId/messages',
        404,
        err(AttachmentErrorCodes.notFound),
      );
      await cubit.send('');
      final local = cubit.state.messages.last;
      expect(local.sendState, MessageSendState.rejected);
      await cubit.retry(local.localId!);
      expect(
        backend.callsTo('POST', '/api/conversations/:id/messages'),
        hasLength(1),
      );
      cubit.discardFailed(local.localId!);
      expect(cubit.state.messages.any((m) => m.isLocal), isFalse);
      await cubit.close();
    });

    test('should refresh links for every concurrent caller', () async {
      Map<String, Object?> withFile(String id, String url, String exp) => {
        ...messageJson(
          id: id,
          content: '',
          createdAt: '2026-11-30T08:0$id:00Z',
        ),
        'attachments': [attachmentJson(id: 'f$id', url: url, expiresAt: exp)],
      };
      serverMessages = [
        withFile('2', 'https://f.example.com/old2', '2020-01-01T00:00:00Z'),
        withFile('1', 'https://f.example.com/old1', '2020-01-01T00:00:00Z'),
      ];
      final cubit = build();
      await cubit.load();
      serverMessages = [
        withFile('2', 'https://f.example.com/new2', '2099-01-01T00:00:00Z'),
        withFile('1', 'https://f.example.com/new1', '2099-01-01T00:00:00Z'),
      ];
      final results = await Future.wait([
        cubit.freshAttachment('1', 'f1'),
        cubit.freshAttachment('2', 'f2'),
      ]);
      expect(results.map((a) => a?.url), [
        'https://f.example.com/new1',
        'https://f.example.com/new2',
      ]);
      expect(cubit.state.actionFailure, isNull);
      await cubit.close();
    });

    test('should cap automatic thumbnail link refresh', () async {
      serverMessages = [
        {
          ...messageJson(id: 'm-1', content: ''),
          'attachments': [attachmentJson(name: 'a.png', mime: 'image/png')],
        },
      ];
      final cubit = build();
      await cubit.load();
      final before = backend
          .callsTo('GET', '/api/conversations/:id/messages')
          .length;
      for (var i = 0; i < 4; i++) {
        await cubit.refreshExpiredLinks('m-1');
      }
      expect(
        backend.callsTo('GET', '/api/conversations/:id/messages').length,
        before + 2,
      );
      await cubit.close();
    });

    test('should retry once with new link then report open failure', () async {
      serverMessages = [
        {
          ...messageJson(id: 'm-1', content: ''),
          'attachments': [attachmentJson()],
        },
      ];
      openResult = false;
      final cubit = build();
      await cubit.load();
      await cubit.openAttachment('m-1', 'a-1');
      expect(opened, hasLength(2));
      expect(
        (cubit.state.actionFailure! as ServerFailure).code,
        AttachmentErrorCodes.openFailed,
      );
      await cubit.close();
    });
  });
}
