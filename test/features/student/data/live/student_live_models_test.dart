import 'package:flutter_test/flutter_test.dart';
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
}
