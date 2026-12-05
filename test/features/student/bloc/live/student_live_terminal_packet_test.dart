import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/bloc/live/student_live_room_cubit.dart';
import 'package:study/features/student/bloc/live/student_live_room_state.dart';
import 'package:study/features/student/data/live/student_live_connector.dart';
import 'package:study/features/student/data/live/student_live_errors.dart';

import 'student_live_fakes.dart';

const roomId = '10000000-0000-0000-0000-000000000001';
const otherRoomId = '10000000-0000-0000-0000-000000000002';

Future<void> settleLiveEvents() async {
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
}

void main() {
  test(
    'server ended packet stops media and cannot be revived by a late snapshot',
    () async {
      final repository = FakeStudentLiveRepository();
      final connector = FakeStudentLiveConnector();
      final cubit = StudentLiveRoomCubit(repository, connector);
      await cubit.start(roomId);
      connector.pushData('session_ended', {
        'type': 'session_ended',
        'session_id': roomId,
      });
      await settleLiveEvents();
      expect(cubit.state.failure?.code, StudentLiveErrorCodes.ended);
      expect(cubit.state.status, StudentLiveRoomStatus.failure);
      expect(connector.stopTracksCalls, greaterThan(0));
      expect(repository.leaveCalls, 1);
      connector.push(
        const StudentLiveRoomSnapshot(
          linkState: StudentLiveLinkState.connected,
          microphoneOn: true,
          cameraOn: true,
          canPublishMicrophone: true,
          canPublishCamera: true,
        ),
      );
      connector.pushData('session_ended', {
        'type': 'session_ended',
        'session_id': roomId,
      });
      await settleLiveEvents();
      await cubit.retry();
      expect(cubit.state.status, StudentLiveRoomStatus.failure);
      expect(cubit.state.microphoneOn, isFalse);
      expect(repository.joinCalls, 1);
      expect(repository.leaveCalls, 1);
      await cubit.close();
      expect(repository.leaveCalls, 1);
    },
  );

  test(
    'participant, other-session and malformed terminal packets do not close room',
    () async {
      final repository = FakeStudentLiveRepository();
      final connector = FakeStudentLiveConnector();
      final cubit = StudentLiveRoomCubit(repository, connector);
      await cubit.start(roomId);
      connector.pushData('session_ended', {
        'type': 'session_ended',
        'session_id': roomId,
      }, sender: 'student');
      connector.pushData('session_ended', {
        'type': 'session_ended',
        'session_id': otherRoomId,
      });
      connector.pushData('whiteboard', {
        'type': 'session_ended',
        'session_id': roomId,
      });
      connector.pushData('session_ended', '{');
      connector.pushData('session_ended', {
        'type': 'session_ended',
        'session_id': 'bad',
      });
      connector.pushData('session_ended', ' ' * (16 * 1024 + 1));
      await settleLiveEvents();
      expect(cubit.state.status, StudentLiveRoomStatus.connected);
      expect(repository.leaveCalls, 0);
      await cubit.close();
    },
  );
}
