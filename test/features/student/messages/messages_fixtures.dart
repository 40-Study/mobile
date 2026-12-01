import 'dart:async';

import 'package:study/core/realtime/realtime_client.dart';
import 'package:study/core/realtime/realtime_event.dart';

const viewerId = '0000000a-0000-4000-8000-000000000001';
const peerId = '0000000a-0000-4000-8000-000000000002';
const convId = '0000000c-0000-4000-8000-000000000001';

/// UUID hội thoại phụ cho test (backend chỉ nhận UUID).
String convUuid(String tag) =>
    '0000000c-0000-4000-8000-${tag.codeUnits.fold<int>(7, (a, b) => a * 31 + b).toRadixString(16).padLeft(12, '0').substring(0, 12)}';

Map<String, Object?> participantJson(
  String id, {
  String name = 'peer',
  String? fullName,
  bool online = false,
}) => {
  'user_id': id,
  'user_name': name,
  'full_name': ?fullName,
  'is_online': online,
  'joined_at': '2026-11-01T00:00:00Z',
};

Map<String, Object?> messageJson({
  String id = 'm-1',
  String conversationId = convId,
  String senderId = peerId,
  String content = 'Xin chào',
  String createdAt = '2026-11-30T08:00:00Z',
  bool pinned = false,
  bool edited = false,
  List<Map<String, Object?>> reactions = const [],
}) => {
  'id': id,
  'conversation_id': conversationId,
  'sender_id': senderId,
  'sender_name': senderId == viewerId ? 'me' : 'peer',
  'sender_full_name': senderId == viewerId ? 'Tôi' : 'Bạn Peer',
  'type': 'TEXT',
  'content': content,
  'status': 'SENT',
  'is_edited': edited,
  'is_pinned': pinned,
  'reactions': reactions,
  'created_at': createdAt,
};

Map<String, Object?> conversationJson({
  String id = convId,
  String type = 'DIRECT',
  String? name,
  Map<String, Object?>? lastMessage,
  String? lastMessageAt,
  int unread = 0,
  bool pinned = false,
  bool muted = false,
  bool? blocked,
  String peerName = 'Bạn Peer',
}) => {
  'id': id,
  'type': type,
  'name': ?name,
  'last_message': ?lastMessage,
  'last_message_at': ?lastMessageAt,
  'message_count': lastMessage == null ? 0 : 1,
  'unread_count': unread,
  'is_muted': muted,
  'is_pinned': pinned,
  'is_blocked': ?blocked,
  'participants': [
    participantJson(viewerId, name: 'me', fullName: 'Tôi'),
    participantJson(peerId, fullName: peerName, online: true),
  ],
  'created_at': '2026-11-01T00:00:00Z',
  'updated_at': '2026-11-01T00:00:00Z',
};

Map<String, Object?> pageJson(
  String key,
  List<Object?> items, {
  int total = -1,
  int page = 1,
  int limit = 30,
}) => {
  key: items,
  'total_count': total < 0 ? items.length : total,
  'page': page,
  'limit': limit,
};

/// RealtimeClient giả: test tự đẩy sự kiện, ghi lại subscribe/send.
class FakeRealtimeClient implements RealtimeClient {
  final _events = StreamController<RealtimeEvent>.broadcast(sync: true);
  final _connected = StreamController<void>.broadcast(sync: true);
  final _statuses = StreamController<RealtimeStatus>.broadcast();
  final channels = <String, int>{};
  final sent = <(String, Object?)>[];
  RealtimeStatus current = RealtimeStatus.connected;
  int connectCalls = 0;

  void emit(String type, Object? payload) =>
      _events.add(RealtimeEvent(type, payload));

  void reconnect() => _connected.add(null);

  @override
  RealtimeStatus get status => current;

  @override
  Stream<RealtimeStatus> get statusChanges => _statuses.stream;

  @override
  Stream<RealtimeEvent> get events => _events.stream;

  @override
  Stream<RealtimeEvent> on(String type) =>
      _events.stream.where((e) => e.type == type);

  @override
  Stream<void> get connected => _connected.stream;

  final denied = StreamController<String>.broadcast(sync: true);

  @override
  Stream<String> get deniedChannels => denied.stream;

  @override
  void connect() => connectCalls++;

  @override
  void subscribe(String channel) =>
      channels[channel] = (channels[channel] ?? 0) + 1;

  @override
  void unsubscribe(String channel) {
    final n = (channels[channel] ?? 0) - 1;
    if (n <= 0) {
      channels.remove(channel);
    } else {
      channels[channel] = n;
    }
  }

  @override
  bool send(String event, [Object? payload]) {
    if (current != RealtimeStatus.connected) return false;
    sent.add((event, payload));
    return true;
  }

  @override
  Future<void> disconnectAndClear() async => channels.clear();

  @override
  Future<void> dispose() async {
    await _events.close();
    await _connected.close();
    await _statuses.close();
    await denied.close();
  }
}
