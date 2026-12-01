import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/realtime/realtime_client.dart';
import 'package:study/core/realtime/realtime_event.dart';
import 'package:study/features/student/data/friends/friends_realtime.dart';

/// RealtimeClient giả: đẩy sự kiện tay, đếm connect.
class FakeFriendsRealtimeClient implements RealtimeClient {
  final events$ = StreamController<RealtimeEvent>.broadcast();
  final connected$ = StreamController<void>.broadcast();
  var connectCalls = 0;

  void push(String type, [Object? payload]) =>
      events$.add(RealtimeEvent(type, payload));

  @override
  Stream<RealtimeEvent> get events => events$.stream;

  @override
  Stream<RealtimeEvent> on(String type) =>
      events$.stream.where((e) => e.type == type);

  @override
  Stream<void> get connected => connected$.stream;

  @override
  void connect() => connectCalls++;

  @override
  RealtimeStatus get status => RealtimeStatus.connected;

  @override
  Stream<RealtimeStatus> get statusChanges => const Stream.empty();

  @override
  Stream<String> get deniedChannels => const Stream.empty();

  @override
  void subscribe(String channel) {}

  @override
  void unsubscribe(String channel) {}

  @override
  bool send(String event, [Object? payload]) => false;

  @override
  Future<void> disconnectAndClear() async {}

  @override
  Future<void> dispose() async {
    await events$.close();
    await connected$.close();
  }
}

void main() {
  group('FriendsRealtime', () {
    late FakeFriendsRealtimeClient client;
    late List<FriendChange> got;
    late StreamSubscription<FriendChange> sub;

    setUp(() {
      client = FakeFriendsRealtimeClient();
      addTearDown(client.dispose);
      got = [];
      sub = FriendsRealtime(client).changes.listen(got.add);
    });

    tearDown(() => sub.cancel());

    test('should connect when listened', () {
      expect(client.connectCalls, 1);
    });

    test('should map friend notifications and ignore others', () async {
      client
        ..push('notification', {
          'notification_type': 'friend_request',
          'reference_type': 'friendship',
          'reference_id': 'r1',
        })
        ..push('notification', {
          'notification_type': 'friend_accepted',
          'reference_type': 'user',
          'reference_id': 'u9',
        })
        ..push('notification', {'notification_type': 'course_update'})
        ..push('notification', 'garbage')
        ..push('conversation_message', {'notification_type': 'friend_request'});
      await Future<void>.delayed(Duration.zero);
      expect(got, const [
        FriendChange(FriendChangeKind.requestReceived),
        FriendChange(FriendChangeKind.requestAccepted, userId: 'u9'),
      ]);
    });

    test('should emit blockChanged and resync on reconnect', () async {
      client.push('conversation_blocked_changed', {
        'conversation_id': 'c1',
        'is_blocked': true,
      });
      client.connected$.add(null);
      await Future<void>.delayed(Duration.zero);
      expect(got, const [
        FriendChange(FriendChangeKind.blockChanged),
        FriendChange(FriendChangeKind.resync),
      ]);
    });

    test('should stop forwarding after cancel', () async {
      await sub.cancel();
      client.push('notification', {'notification_type': 'friend_request'});
      await Future<void>.delayed(Duration.zero);
      expect(got, isEmpty);
      expect(client.events$.hasListener, isFalse);
    });
  });
}
