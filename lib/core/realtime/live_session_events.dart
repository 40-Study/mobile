import 'dart:convert';

import 'package:study/core/realtime/realtime_event.dart';
import 'package:study/core/utils/uuid.dart';

abstract final class LiveSessionEvents {
  static const ended = 'session_ended';
  static const socketEnded = 'live_session_ended';
}

/// Chỉ server API được báo kết thúc; participant không được giả gói điều khiển.
String? liveEndedSessionId({
  required String? topic,
  required String payload,
  String? senderIdentity,
}) {
  if (topic != LiveSessionEvents.ended ||
      senderIdentity != null ||
      payload.length > 16 * 1024) {
    return null;
  }
  try {
    final data = jsonDecode(payload);
    if (data is! Map || data['type'] != LiveSessionEvents.ended) return null;
    return _sessionId(data['session_id']);
  } on FormatException {
    return null;
  }
}

/// Socket đã xác thực chỉ kích hoạt cho UUID buổi học trong payload server.
String? liveEndedSessionIdFromRealtime(RealtimeEvent event) =>
    event.type == LiveSessionEvents.socketEnded
    ? _sessionId(event.payloadMap?['session_id'])
    : null;

String? _sessionId(Object? value) =>
    value is String && isUuid(value) ? value.trim().toLowerCase() : null;
