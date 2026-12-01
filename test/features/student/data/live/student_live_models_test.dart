import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/data/live/student_live_collab_models.dart';
import 'package:study/features/student/data/live/student_live_models.dart';

void main() {
  group('StudentLiveSession', () {
    test('should read whiteboard lock from settings string or map', () {
      expect(
        StudentLiveSession.whiteboardLockedOf('{"whiteboard_locked":true}'),
        isTrue,
      );
      expect(
        StudentLiveSession.whiteboardLockedOf({'whiteboard_locked': false}),
        isFalse,
      );
    });

    test('should fail closed when settings are missing or malformed', () {
      expect(StudentLiveSession.whiteboardLockedOf(null), isTrue);
      expect(StudentLiveSession.whiteboardLockedOf('{oops'), isTrue);
      expect(StudentLiveSession.whiteboardLockedOf('true'), isTrue);
    });

    test('should parse host id from session payload', () {
      final session = StudentLiveSession.tryParse({
        'id': 's1',
        'status': 'live',
        'host_id': 'teacher-1',
        'settings': '{"whiteboard_locked":false}',
      })!;
      expect(session.hostId, 'teacher-1');
      expect(session.whiteboardLocked, isFalse);
    });
  });

  group('StudentLiveChatEvent', () {
    test('should parse pin, unpin and delete events', () {
      final cases = {
        'message_pinned': StudentLiveChatEventType.pinned,
        'message_unpinned': StudentLiveChatEventType.unpinned,
        'message_deleted': StudentLiveChatEventType.deleted,
      };
      for (final MapEntry(:key, :value) in cases.entries) {
        final event = StudentLiveChatEvent.tryParse({
          'type': key,
          'message_id': 'm1',
          'session_id': 's1',
        });
        expect(event?.type, value);
        expect(event?.messageId, 'm1');
        expect(event?.sessionId, 's1');
      }
    });

    test('should drop unknown type or missing message id', () {
      expect(
        StudentLiveChatEvent.tryParse({'type': 'x', 'message_id': 'm1'}),
        isNull,
      );
      expect(
        StudentLiveChatEvent.tryParse({'type': 'message_deleted'}),
        isNull,
      );
      expect(StudentLiveChatEvent.tryParse('oops'), isNull);
    });
  });

  group('StudentLiveRosterEntry', () {
    test('should read user_name when present', () {
      final entry = StudentLiveRosterEntry.tryParse({
        'user_id': 'u1',
        'role': 'student',
        'user_name': ' Lan ',
      });
      expect(entry?.userName, 'Lan');
      expect(
        StudentLiveRosterEntry.tryParse({'user_id': 'u1'})?.userName,
        isNull,
      );
    });
  });
}
