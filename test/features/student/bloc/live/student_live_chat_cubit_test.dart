import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/live/student_live_chat_cubit.dart';
import 'package:study/features/student/bloc/live/student_live_chat_state.dart';
import 'package:study/features/student/data/live/student_live_collab_models.dart';
import 'package:study/features/student/data/live/student_live_connector.dart';

import 'student_live_fakes.dart';

StudentLiveChatMessage _msg(
  String id, {
  String text = 'hi',
  String? user = 'u1',
  String? name = 'Lan',
  bool pinned = false,
  int minute = 0,
}) => StudentLiveChatMessage(
  id: id,
  message: text,
  userId: user,
  userName: name,
  isPinned: pinned,
  createdAt: DateTime(2026, 12, 1, 9, minute),
);

Future<void> _flush() => Future<void>.delayed(Duration.zero);

void main() {
  group('StudentLiveChatCubit', () {
    late FakeStudentLiveCollabRepository repository;
    late FakeStudentLiveConnector connector;
    late DateTime now;
    late StudentLiveChatCubit cubit;

    setUp(() {
      repository = FakeStudentLiveCollabRepository();
      connector = FakeStudentLiveConnector();
      now = DateTime(2026, 12, 1, 10);
      cubit = StudentLiveChatCubit(
        repository,
        connector,
        clock: () => now,
        refreshDelay: const Duration(milliseconds: 10),
        refreshGap: const Duration(milliseconds: 60),
      )..viewAttached();
    });

    tearDown(() async {
      await cubit.close();
      await connector.dispose();
    });

    test('should load history oldest first with pinned exposed', () async {
      repository.chatPages[1] = Result.success(
        StudentLiveChatPage(
          items: [_msg('b', minute: 2, pinned: true), _msg('a', minute: 1)],
          total: 2,
          page: 1,
          pageSize: 50,
        ),
      );
      await cubit.start('s1');
      expect(cubit.state.status, StudentLiveChatStatus.success);
      expect(cubit.state.messages.map((m) => m.id), ['a', 'b']);
      expect(cubit.state.pinned.map((m) => m.id), ['b']);
      expect(cubit.state.hasMore, isFalse);
    });

    test('should not duplicate a message received twice', () async {
      repository.chatPages[1] = Result.success(
        StudentLiveChatPage(
          items: [_msg('a')],
          total: 1,
          page: 1,
          pageSize: 50,
        ),
      );
      await cubit.start('s1');
      // Server push cho tin đã có + web chat_message cùng id
      connector
        ..pushData(StudentLiveTopics.chat, {'id': 'a', 'message': 'hi'})
        ..pushData(StudentLiveTopics.whiteboard, {
          'type': 'chat_message',
          'message': {'id': 'a', 'message': 'hi', 'user_id': 'u1'},
        }, sender: 'u1');
      await _flush();
      expect(cubit.state.messages.where((m) => m.id == 'a'), hasLength(1));
      expect(cubit.state.messages.single.userName, 'Lan');
    });

    test(
      'should add server push then fill sender name from history refresh',
      () async {
        await cubit.start('s1');
        connector.pushData(StudentLiveTopics.chat, {
          'id': 'n1',
          'timestamp': 1764579600000,
          'message': 'Chào cô',
        });
        await _flush();
        expect(cubit.state.messages.single.userName, isNull);
        repository.chatPages[1] = Result.success(
          StudentLiveChatPage(
            items: [_msg('n1', text: 'Chào cô', name: 'Minh')],
            total: 1,
            page: 1,
            pageSize: 50,
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 40));
        expect(cubit.state.messages.single.userName, 'Minh');
        expect(repository.chatCalls, [1, 1]);
      },
    );

    test('should show sender from full server push without refresh', () async {
      await cubit.start('s1');
      connector.pushData(StudentLiveTopics.chat, {
        'id': 'n2',
        'session_id': 's1',
        'user_id': 'u9',
        'user_name': 'Minh',
        'is_pinned': false,
        'created_at': '2026-12-01T02:05:00Z',
        'timestamp': 1764554700000,
        'message': 'Em chào cô',
      });
      await Future<void>.delayed(const Duration(milliseconds: 40));
      final msg = cubit.state.messages.single;
      expect(msg.userName, 'Minh');
      expect(msg.userId, 'u9');
      expect(msg.createdAt, DateTime.utc(2026, 12, 1, 2, 5).toLocal());
      // Đủ trường → không gọi lại REST
      expect(repository.chatCalls, [1]);
    });

    test('should apply pin, unpin and delete chat events realtime', () async {
      repository.chatPages[1] = Result.success(
        StudentLiveChatPage(
          items: [_msg('b', minute: 2), _msg('a', minute: 1)],
          total: 2,
          page: 1,
          pageSize: 50,
        ),
      );
      await cubit.start('s1');
      Map<String, Object?> event(String type, String id) => {
        'type': type,
        'message_id': id,
        'session_id': 's1',
        'is_pinned': type == 'message_pinned',
        'is_deleted': type == 'message_deleted',
        'actor_id': 't1',
        'timestamp': 1764567890123,
      };

      connector.pushData(
        StudentLiveTopics.chatEvent,
        event('message_pinned', 'a'),
      );
      await _flush();
      expect(cubit.state.pinned.map((m) => m.id), ['a']);

      connector.pushData(
        StudentLiveTopics.chatEvent,
        event('message_unpinned', 'a'),
      );
      await _flush();
      expect(cubit.state.pinned, isEmpty);

      connector.pushData(
        StudentLiveTopics.chatEvent,
        event('message_deleted', 'b'),
      );
      await _flush();
      expect(cubit.state.messages.map((m) => m.id), ['a']);

      // REST về muộn vẫn còn tin đã xoá → không hồi sinh
      await cubit.retry();
      expect(cubit.state.messages.map((m) => m.id), ['a']);
    });

    test(
      'should ignore chat events from participants or other session',
      () async {
        repository.chatPages[1] = Result.success(
          StudentLiveChatPage(
            items: [_msg('a')],
            total: 1,
            page: 1,
            pageSize: 50,
          ),
        );
        await cubit.start('s1');
        connector
          ..pushData(StudentLiveTopics.chatEvent, {
            'type': 'message_deleted',
            'message_id': 'a',
          }, sender: 'u2')
          ..pushData(StudentLiveTopics.chatEvent, {
            'type': 'message_deleted',
            'message_id': 'a',
            'session_id': 'other',
          })
          ..pushData(StudentLiveTopics.chatEvent, {
            'type': 'message_edited',
            'message_id': 'a',
          });
        await _flush();
        expect(cubit.state.messages.map((m) => m.id), ['a']);
      },
    );

    test(
      'should ignore chat push sent by a participant on server topic',
      () async {
        await cubit.start('s1');
        connector.pushData(StudentLiveTopics.chat, {
          'id': 'fake',
          'message': 'x',
        }, sender: 'u9');
        await _flush();
        expect(cubit.state.messages, isEmpty);
      },
    );

    test(
      'should reject web chat message whose author is not the sender',
      () async {
        await cubit.start('s1');
        connector.pushData(StudentLiveTopics.whiteboard, {
          'type': 'chat_message',
          'message': {'id': 'm1', 'message': 'x', 'user_id': 'victim'},
        }, sender: 'attacker');
        await _flush();
        expect(cubit.state.messages, isEmpty);
      },
    );

    test('should treat web chat packet as signal and read REST only', () async {
      await cubit.start('s1');
      repository.chatPages[1] = Result.success(
        StudentLiveChatPage(
          items: [_msg('m2', text: 'Mở sách', user: 'u2', name: 'Minh')],
          total: 1,
          page: 1,
          pageSize: 50,
        ),
      );
      // Gói tự khai: tên giả, ghim giả, nội dung chưa lưu, giờ giả
      connector.pushData(StudentLiveTopics.whiteboard, {
        'type': 'chat_message',
        'message': {
          'id': 'm2',
          'message': 'Nội dung giả',
          'user_id': 'u2',
          'user_name': 'Cô Hoa',
          'is_pinned': true,
          'created_at': '2030-01-01T00:00:00Z',
        },
      }, sender: 'u2');
      await _flush();
      expect(cubit.state.messages, isEmpty);
      await Future<void>.delayed(const Duration(milliseconds: 40));
      final m = cubit.state.messages.single;
      expect(m.message, 'Mở sách');
      expect(m.userName, 'Minh');
      expect(m.isPinned, isFalse);
      expect(cubit.state.pinned, isEmpty);
    });

    test('should not let a packet overwrite an existing message id', () async {
      repository.chatPages[1] = Result.success(
        StudentLiveChatPage(
          items: [_msg('a', text: 'Thật')],
          total: 1,
          page: 1,
          pageSize: 50,
        ),
      );
      await cubit.start('s1');
      connector
        ..pushData(StudentLiveTopics.whiteboard, {
          'type': 'chat_message',
          'message': {
            'id': 'a',
            'message': 'Giả',
            'user_id': 'u9',
            'is_pinned': true,
          },
        }, sender: 'u9')
        ..pushData(StudentLiveTopics.chat, {'id': 'a', 'message': 'Giả 2'});
      await Future<void>.delayed(const Duration(milliseconds: 40));
      final m = cubit.state.messages.single;
      expect(m.message, 'Thật');
      expect(m.isPinned, isFalse);
      expect(m.userId, 'u1');
      // id đã biết → không refresh
      expect(repository.chatCalls, [1]);
    });

    test('should throttle refresh for a burst of server pushes', () async {
      await cubit.start('s1');
      for (var i = 0; i < 5; i++) {
        connector.pushData(StudentLiveTopics.chat, {
          'id': 'b$i',
          'message': 'x$i',
        });
        await _flush();
      }
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(repository.chatCalls, [1, 1]);
      connector.pushData(StudentLiveTopics.chat, {'id': 'c', 'message': 'y'});
      await Future<void>.delayed(const Duration(milliseconds: 20));
      // Chưa hết khoảng throttle → chưa gọi thêm
      expect(repository.chatCalls, [1, 1]);
      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(repository.chatCalls, [1, 1, 1]);
    });

    test('should defer refresh until chat panel is visible', () async {
      cubit.viewDetached();
      await cubit.start('s1');
      connector.pushData(StudentLiveTopics.chat, {'id': 'n', 'message': 'x'});
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(repository.chatCalls, [1]);
      cubit.viewAttached();
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(repository.chatCalls, [1, 1]);
    });

    test('should skip server push echo of own pending message', () async {
      await cubit.start('s1');
      repository.sendGate = Completer<void>();
      final sending = cubit.send('Em nộp bài');
      await _flush();
      connector.pushData(StudentLiveTopics.chat, {
        'id': 'srv-1',
        'message': 'Em nộp bài',
      });
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(repository.chatCalls, [1]);
      repository.sendGate!.complete();
      await sending;
      expect(cubit.state.messages.single.id, 'srv-1');
    });

    test(
      'should resync after disconnected then connecting then connected',
      () async {
        await cubit.start('s1');
        for (final link in const [
          StudentLiveLinkState.connected,
          StudentLiveLinkState.disconnected,
          StudentLiveLinkState.connecting,
          StudentLiveLinkState.connected,
        ]) {
          connector.push(StudentLiveRoomSnapshot(linkState: link));
          await _flush();
        }
        await Future<void>.delayed(const Duration(milliseconds: 40));
        expect(repository.chatCalls, [1, 1]);
      },
    );

    test('should send once while request is in flight', () async {
      await cubit.start('s1');
      repository.sendGate = Completer<void>();
      final first = cubit.send('Em chào cô');
      await _flush();
      expect(cubit.state.isSending, isTrue);
      expect(cubit.state.messages.single.isPending, isTrue);
      await cubit.send('Em chào cô');
      repository.sendGate!.complete();
      await first;
      expect(repository.sent, ['Em chào cô']);
      expect(cubit.state.messages.single.id, 'srv-1');
      expect(cubit.state.messages.single.isPending, isFalse);
      expect(cubit.state.sentCount, 1);
    });

    test('should block same text again within repeat window', () async {
      await cubit.start('s1');
      await cubit.send('ok');
      await cubit.send('  ok ');
      expect(repository.sent, ['ok']);
      expect(cubit.state.sendIssue, StudentLiveChatSendIssue.repeated);
      now = now.add(const Duration(seconds: 4));
      await cubit.send('ok');
      expect(repository.sent, ['ok', 'ok']);
    });

    test('should reject message over max length without request', () async {
      await cubit.start('s1');
      await cubit.send('a' * (StudentLiveChatCubit.maxLength + 1));
      expect(repository.sent, isEmpty);
      expect(cubit.state.sendIssue, StudentLiveChatSendIssue.tooLong);
    });

    test(
      'should drop pending message and keep count on send failure',
      () async {
        await cubit.start('s1');
        repository.sendResult = const Result.failure(
          ServerFailure(statusCode: 403, code: 'NOT_SESSION_MEMBER'),
        );
        await cubit.send('xin chào');
        expect(cubit.state.messages, isEmpty);
        expect(cubit.state.sentCount, 0);
        expect(cubit.state.sendIssue, StudentLiveChatSendIssue.failed);
        expect(
          cubit.state.sendFailure,
          const ServerFailure(statusCode: 403, code: 'NOT_SESSION_MEMBER'),
        );
      },
    );

    test('should report history failure and recover on retry', () async {
      repository.chatPages[1] = const Result.failure(NetworkFailure());
      await cubit.start('s1');
      expect(cubit.state.status, StudentLiveChatStatus.failure);
      expect(cubit.state.failure, const NetworkFailure());
      repository.chatPages.remove(1);
      await cubit.retry();
      expect(cubit.state.status, StudentLiveChatStatus.success);
    });

    test('should load older page and merge without duplicates', () async {
      repository.chatPages[1] = Result.success(
        StudentLiveChatPage(
          items: [_msg('c', minute: 3), _msg('b', minute: 2)],
          total: 3,
          page: 1,
          pageSize: 2,
        ),
      );
      repository.chatPages[2] = Result.success(
        StudentLiveChatPage(
          items: [_msg('b', minute: 2), _msg('a', minute: 1)],
          total: 3,
          page: 2,
          pageSize: 2,
        ),
      );
      await cubit.start('s1');
      expect(cubit.state.hasMore, isTrue);
      await cubit.loadMore();
      expect(cubit.state.messages.map((m) => m.id), ['a', 'b', 'c']);
      expect(cubit.state.hasMore, isFalse);
    });

    test('should hide load older when memory cap reached', () async {
      repository.chatPages[1] = Result.success(
        StudentLiveChatPage(
          items: [
            for (var i = 0; i < StudentLiveChatCubit.maxMessages; i++)
              _msg('m$i'),
          ],
          total: 9999,
          page: 1,
          pageSize: StudentLiveChatCubit.maxMessages,
        ),
      );
      await cubit.start('s1');
      expect(cubit.state.hasMore, isFalse);
    });
  });

  group('StudentLiveChatCubit.merge', () {
    test('should take pin state from newer REST data', () {
      final merged = StudentLiveChatCubit.merge(
        [_msg('a', pinned: true)],
        [_msg('a', pinned: false)],
      );
      expect(merged.single.isPinned, isFalse);
      expect(merged.single.userName, 'Lan');
    });

    test('should keep old pinned message when trimming to cap', () {
      final many = [
        StudentLiveChatMessage(
          id: 'pin',
          message: 'ghim',
          isPinned: true,
          createdAt: DateTime(2025),
        ),
        for (var i = 0; i < StudentLiveChatCubit.maxMessages + 5; i++)
          StudentLiveChatMessage(
            id: 'm$i',
            message: 'x',
            createdAt: DateTime(2026).add(Duration(seconds: i)),
          ),
      ];
      final merged = StudentLiveChatCubit.merge(const [], many);
      expect(merged, hasLength(StudentLiveChatCubit.maxMessages));
      expect(merged.first.id, 'pin');
    });

    test('should cap history size to newest messages', () {
      final many = [
        for (var i = 0; i < StudentLiveChatCubit.maxMessages + 5; i++)
          StudentLiveChatMessage(
            id: 'm$i',
            message: 'x',
            createdAt: DateTime(2026).add(Duration(seconds: i)),
          ),
      ];
      final merged = StudentLiveChatCubit.merge(const [], many);
      expect(merged, hasLength(StudentLiveChatCubit.maxMessages));
      expect(merged.last.id, 'm${StudentLiveChatCubit.maxMessages + 4}');
    });
  });
}
