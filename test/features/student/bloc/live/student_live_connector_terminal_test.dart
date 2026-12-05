import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:livekit_client/livekit_client.dart' as lk;
import 'package:study/features/student/data/live/livekit_student_live_connector.dart';

class _DelayedRoom extends lk.Room {
  final gate = Completer<void>();
  bool transportConnected = false;
  int disconnectCalls = 0;
  int disposeCalls = 0;

  @override
  Future<void> connect(
    String url,
    String token, {
    lk.ConnectOptions? connectOptions,
    lk.RoomOptions? roomOptions,
    lk.FastConnectOptions? fastConnectOptions,
  }) async {
    await gate.future;
    transportConnected = true;
  }

  @override
  Future<void> disconnect() async {
    disconnectCalls++;
    transportConnected = false;
  }

  @override
  Future<bool> dispose() async {
    disposeCalls++;
    return super.dispose();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final disposing in [false, true]) {
    test(
      'late SDK connect cannot survive ${disposing ? 'dispose' : 'disconnect'}',
      () async {
        final room = _DelayedRoom();
        final connector = LiveKitStudentLiveConnector(roomFactory: () => room);
        final snapshots = <Object>[];
        final subscription = connector.snapshots.listen(snapshots.add);
        final connect = connector.connect(
          url: 'wss://fixture.invalid',
          token: 'fixture',
        );
        await Future<void>.delayed(Duration.zero);
        final cleanup = disposing
            ? connector.dispose()
            : connector.disconnect();
        await Future<void>.delayed(Duration.zero);
        expect(room.disconnectCalls, 1);
        expect(room.disposeCalls, 0);
        final priorSnapshots = snapshots.length;
        room.gate.complete();
        await connect;
        await cleanup;
        await Future<void>.delayed(Duration.zero);
        expect(room.transportConnected, isFalse);
        expect(room.disconnectCalls, 2);
        expect(room.disposeCalls, 1);
        expect(snapshots.length, priorSnapshots);
        await subscription.cancel();
        await connector.dispose();
      },
    );
  }
}
