import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:livekit_client/livekit_client.dart' as lk;
import 'package:study/features/student/data/live/livekit_student_live_connector.dart';
import 'package:study/features/student/data/live/student_live_connector.dart';

void main() {
  group('studentLivePublishErrorOf', () {
    test('should detect iOS microphone permission from LiveKit exception', () {
      expect(
        studentLivePublishErrorOf(
          lk.TrackCreateException('Microphone permission is not granted'),
        ),
        StudentLivePublishError.permissionDenied,
      );
    });

    test('should detect Android NotAllowedError from platform exception', () {
      expect(
        studentLivePublishErrorOf(
          PlatformException(
            code: 'GetUserMediaFailed',
            message: 'getUserMedia(): DOMException, NotAllowedError',
          ),
        ),
        StudentLivePublishError.permissionDenied,
      );
      expect(
        studentLivePublishErrorOf(Exception('Permission denied')),
        StudentLivePublishError.permissionDenied,
      );
    });

    test('should treat other errors as generic failure', () {
      expect(
        studentLivePublishErrorOf(lk.TrackCreateException()),
        StudentLivePublishError.failed,
      );
      expect(
        studentLivePublishErrorOf(StateError('camera busy')),
        StudentLivePublishError.failed,
      );
    });
  });
}
