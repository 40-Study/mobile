import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:study/core/realtime/realtime_client.dart';
import 'package:study/core/realtime/realtime_event.dart';

/// Loại thay đổi bạn bè từ server.
enum FriendChangeKind {
  /// `notification` type `friend_request` (gửi tới người nhận).
  requestReceived,

  /// `notification` type `friend_accepted` (gửi tới người đã mời).
  requestAccepted,

  /// `conversation_blocked_changed`: chặn/bỏ chặn khi hai bên có DM.
  blockChanged,

  /// Nối lại WS / app resume / poll → tải lại toàn bộ.
  resync,
}

class FriendChange extends Equatable {
  const FriendChange(this.kind, {this.userId});

  final FriendChangeKind kind;

  /// User liên quan nếu backend có gửi (`friend_accepted` → người chấp nhận).
  final String? userId;

  @override
  List<Object?> get props => [kind, userId];
}

/// Tên sự kiện/loại thông báo backend
/// (`socket/types.go`, `model/notification.go`).
abstract final class FriendRealtimeNames {
  static const notification = 'notification';
  static const friendRequest = 'friend_request';
  static const friendAccepted = 'friend_accepted';
}

/// Lắng nghe [RealtimeClient] dùng chung (chỉ đọc, không cache).
class FriendsRealtime {
  FriendsRealtime(this._client);

  final RealtimeClient _client;

  /// Mỗi listener một stream riêng; nối WS (idempotent) khi có người nghe.
  Stream<FriendChange> get changes {
    late StreamController<FriendChange> controller;
    final subs = <StreamSubscription<Object?>>[];
    controller = StreamController<FriendChange>(
      onListen: () {
        subs
          ..add(
            _client.on(FriendRealtimeNames.notification).listen((e) {
              final change = parseNotification(e);
              if (change != null) controller.add(change);
            }),
          )
          ..add(
            _client
                .on(RealtimeEvents.conversationBlockedChanged)
                .listen(
                  (_) => controller.add(
                    const FriendChange(FriendChangeKind.blockChanged),
                  ),
                ),
          )
          // Nối lại → có thể đã lỡ sự kiện, resync REST
          ..add(
            _client.connected.listen(
              (_) =>
                  controller.add(const FriendChange(FriendChangeKind.resync)),
            ),
          );
        _client.connect();
      },
      onCancel: () async {
        for (final s in subs) {
          await s.cancel();
        }
        subs.clear();
        await controller.close();
      },
    );
    return controller.stream;
  }

  /// Map payload `NotificationPayload` → thay đổi bạn bè; loại khác → null.
  static FriendChange? parseNotification(RealtimeEvent event) {
    final payload = event.payloadMap;
    if (payload == null) return null;
    final refId = payload['reference_id'];
    final userId = payload['reference_type'] == 'user' && refId is String
        ? refId
        : null;
    return switch (payload['notification_type']) {
      FriendRealtimeNames.friendRequest => const FriendChange(
        FriendChangeKind.requestReceived,
      ),
      FriendRealtimeNames.friendAccepted => FriendChange(
        FriendChangeKind.requestAccepted,
        userId: userId,
      ),
      _ => null,
    };
  }
}
