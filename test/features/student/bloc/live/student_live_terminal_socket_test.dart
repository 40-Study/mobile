import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/realtime/live_session_events.dart';
import 'package:study/features/student/bloc/live/student_live_room_cubit.dart';
import 'package:study/features/student/bloc/live/student_live_room_state.dart';
import 'package:study/features/student/bloc/live/student_live_sessions_cubit.dart';
import 'package:study/features/student/data/live/student_live_connector.dart';
import 'package:study/features/student/data/live/student_live_errors.dart';
import 'package:study/features/student/data/live/student_live_models.dart';

import '../../messages/messages_fixtures.dart' show FakeRealtimeClient;
import 'student_live_fakes.dart';
import 'student_live_terminal_packet_test.dart'
    show roomId, otherRoomId, settleLiveEvents;

StudentLiveSession _session(String id) =>
    StudentLiveSession(id: id, title: id, status: 'live');
ApiResult<StudentLiveSessionPage> _page(List<String> ids) => Result.success(
  StudentLiveSessionPage(
    items: ids.map(_session).toList(),
    total: ids.length,
    page: 1,
    pageSize: 20,
  ),
);

class _PendingRepository extends FakeStudentLiveRepository {
  final responses = <Future<ApiResult<StudentLiveSessionPage>>>[];
  @override
  Future<ApiResult<StudentLiveSessionPage>> getLiveSessions({int page = 1}) {
    pageCalls.add(page);
    return responses.removeAt(0);
  }
}

void main() {
  test(
    'socket end during join blocks stale token and compensates late participant join',
    () async {
      final repository = FakeStudentLiveRepository()
        ..joinGate = Completer<void>();
      final connector = FakeStudentLiveConnector();
      final realtime = FakeRealtimeClient();
      final cubit = StudentLiveRoomCubit(
        repository,
        connector,
        realtime: realtime,
      );
      final start = cubit.start(roomId);
      await settleLiveEvents();
      expect(repository.joinCalls, 1);
      realtime.emit(LiveSessionEvents.socketEnded, {'session_id': roomId});
      expect(cubit.state.failure?.code, StudentLiveErrorCodes.ended);
      repository.joinGate!.complete();
      await start;
      expect(connector.connectCalls, 0);
      expect(repository.leaveCalls, 1);
      await cubit.close();
      await realtime.dispose();
    },
  );

  test(
    'socket end turns off a microphone enable that completes after closure',
    () async {
      final repository = FakeStudentLiveRepository();
      final connector = FakeStudentLiveConnector();
      final realtime = FakeRealtimeClient();
      final cubit = StudentLiveRoomCubit(
        repository,
        connector,
        realtime: realtime,
      );
      await cubit.start(roomId);
      connector.push(
        const StudentLiveRoomSnapshot(
          linkState: StudentLiveLinkState.connected,
          canPublishMicrophone: true,
        ),
      );
      await settleLiveEvents();
      connector.publishGate = Completer<void>();
      final publish = cubit.toggleMicrophone();
      realtime.emit(LiveSessionEvents.socketEnded, {'session_id': roomId});
      connector.publishGate!.complete();
      await publish;
      expect(connector.micCalls, [true, false]);
      expect(cubit.state.microphoneOn, isFalse);
      expect(cubit.state.status, StudentLiveRoomStatus.failure);
      await cubit.close();
      await realtime.dispose();
    },
  );

  test(
    'socket room matching and disposal keep shared realtime client alive',
    () async {
      final repository = FakeStudentLiveRepository();
      final connector = FakeStudentLiveConnector();
      final realtime = FakeRealtimeClient();
      final cubit = StudentLiveRoomCubit(
        repository,
        connector,
        realtime: realtime,
      );
      await cubit.start(roomId);
      realtime.emit(LiveSessionEvents.socketEnded, {'session_id': otherRoomId});
      realtime.emit(LiveSessionEvents.socketEnded, {'session_id': 'bad'});
      expect(cubit.state.status, StudentLiveRoomStatus.connected);
      await cubit.close();
      realtime.emit(LiveSessionEvents.socketEnded, {'session_id': roomId});
      expect(repository.leaveCalls, 1);
      expect(realtime.connectCalls, 1);
      await realtime.dispose();
    },
  );

  test(
    'list end refresh ignores old response but accepts later legitimate reopened session',
    () async {
      final oldResponse = Completer<ApiResult<StudentLiveSessionPage>>();
      final freshResponse = Completer<ApiResult<StudentLiveSessionPage>>();
      final repository = _PendingRepository()
        ..responses.addAll([
          oldResponse.future,
          freshResponse.future,
          Future.value(_page([roomId])),
        ]);
      final realtime = FakeRealtimeClient();
      final cubit = StudentLiveSessionsCubit(repository, realtime: realtime);
      final load = cubit.load();
      realtime.emit(LiveSessionEvents.socketEnded, {'session_id': roomId});
      await settleLiveEvents();
      oldResponse.complete(_page([roomId]));
      await load;
      expect(cubit.state.sessions, isEmpty);
      freshResponse.complete(_page([otherRoomId]));
      await settleLiveEvents();
      expect(cubit.state.sessions.single.id, otherRoomId);
      realtime.reconnect();
      await settleLiveEvents();
      expect(cubit.state.sessions.single.id, roomId);
      await cubit.close();
      await realtime.dispose();
    },
  );

  test(
    'list immediately removes ended row and coalesces duplicate refresh events',
    () async {
      final repository = FakeStudentLiveRepository()
        ..pages[1] = _page([roomId, otherRoomId]);
      final realtime = FakeRealtimeClient();
      final cubit = StudentLiveSessionsCubit(repository, realtime: realtime);
      await cubit.load();
      repository.pages[1] = _page([otherRoomId]);
      realtime.emit(LiveSessionEvents.socketEnded, {'session_id': roomId});
      realtime.emit(LiveSessionEvents.socketEnded, {'session_id': roomId});
      expect(cubit.state.sessions.map((session) => session.id), [otherRoomId]);
      await settleLiveEvents();
      expect(repository.pageCalls, [1, 1]);
      realtime.emit(LiveSessionEvents.socketEnded, {'session_id': 'bad'});
      await settleLiveEvents();
      expect(repository.pageCalls, [1, 1]);
      await cubit.close();
      realtime.reconnect();
      await settleLiveEvents();
      expect(repository.pageCalls, [1, 1]);
      await realtime.dispose();
    },
  );
}
