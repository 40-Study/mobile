import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/push/push_notification_service.dart';
import 'package:study/features/student/data/models/notification_model.dart';

class _FakeApi implements PushDeviceApi {
  final registered = <String>[];
  final unregistered = <String>[];
  bool failRegister = false;

  @override
  Future<void> register(String token, String platform) async {
    if (failRegister) throw Exception('offline');
    registered.add('$token|$platform');
  }

  @override
  Future<void> unregister(String token) async => unregistered.add(token);
}

class _FakeMessaging implements PushMessaging {
  bool allow = true;
  String? token = 'tok-1';
  int deletes = 0;
  PushTap? initial;
  // ignore: close_sinks (đóng trong tearDown)
  final refresh = StreamController<String>.broadcast();
  // ignore: close_sinks (đóng trong tearDown)
  final taps = StreamController<PushTap>.broadcast();
  // ignore: close_sinks (đóng trong tearDown)
  final foreground = StreamController<PushTap>.broadcast();
  int presentationCalls = 0;
  bool failPresentation = false;

  @override
  Future<bool> requestPermission() async => allow;
  @override
  Future<String?> getToken() async => token;
  @override
  Future<void> deleteToken() async => deletes++;
  @override
  Stream<String> get onTokenRefresh => refresh.stream;
  @override
  Stream<PushTap> get onTap => taps.stream;
  @override
  Stream<PushTap> get onForeground => foreground.stream;
  @override
  Future<PushTap?> initialTap() async => initial;
  @override
  Future<void> configureForegroundPresentation() async {
    presentationCalls++;
    if (failPresentation) throw Exception('apns');
  }
}

const _foregroundPush = PushTap(
  title: 'Bài tập mới',
  body: 'Toán chương 3',
  data: {
    'notification_id': 'n-9',
    'notification_type': 'new_message',
    'reference_type': 'conversation',
    'reference_id': 'c-9',
    'created_at': '2026-12-06T08:00:00Z',
    'data': '{"conversation_id":"c-9"}',
  },
);

void main() {
  late _FakeApi api;
  late _FakeMessaging messaging;
  late PushNotificationService svc;

  tearDown(() async {
    await svc.dispose();
    await messaging.refresh.close();
    await messaging.taps.close();
    await messaging.foreground.close();
  });

  setUp(() async {
    api = _FakeApi();
    messaging = _FakeMessaging();
    svc = PushNotificationService(
      api: api,
      messaging: messaging,
      platform: 'android',
    );
  });

  test('không có cấu hình Firebase → tắt, mọi hàm là no-op', () async {
    final off = PushNotificationService(
      api: api,
      platform: 'android',
      options: () => null,
    );
    await off.init();
    expect(off.isEnabled, isFalse);
    await off.syncToken();
    await off.unregister();
    await off.clearLocal();
    expect(api.registered, isEmpty);
    expect(api.unregistered, isEmpty);
  });

  test('syncToken gửi token và theo dõi token đổi', () async {
    await svc.init();
    await svc.syncToken();
    expect(api.registered, ['tok-1|android']);

    messaging.refresh.add('tok-2');
    await Future<void>.delayed(Duration.zero);
    expect(api.registered, ['tok-1|android', 'tok-2|android']);
    expect(svc.registeredToken, 'tok-2');
  });

  test('không cho phép thông báo → không gửi token', () async {
    messaging.allow = false;
    await svc.init();
    await svc.syncToken();
    expect(api.registered, isEmpty);
  });

  test('backend lỗi không ném ra ngoài', () async {
    api.failRegister = true;
    await svc.init();
    await svc.syncToken();
    expect(svc.registeredToken, isNull);
  });

  test('đăng xuất: huỷ token trên backend rồi xoá token trên máy', () async {
    await svc.init();
    await svc.syncToken();
    await svc.unregister();
    await svc.clearLocal();
    expect(api.unregistered, ['tok-1']);
    expect(messaging.deletes, 1);
    expect(svc.registeredToken, isNull);

    // Đổi token sau khi đã xoá phiên không được gửi cho tài khoản cũ
    messaging.refresh.add('tok-3');
    await Future<void>.delayed(Duration.zero);
    expect(api.registered, ['tok-1|android']);
  });

  test('bấm push lúc app chưa sẵn sàng → mở sau markAppReady', () async {
    final opened = <NotificationModel>[];
    svc.onOpen = opened.add;
    messaging.initial = const PushTap(
      title: 'Tin nhắn mới từ An',
      body: 'Chào bạn',
      data: {
        'notification_type': 'new_message',
        'reference_type': 'conversation',
        'reference_id': 'c-1',
        'data': '{"conversation_id":"c-1"}',
      },
    );
    await svc.init();
    expect(opened, isEmpty);

    svc.markAppReady();
    expect(opened, hasLength(1));
    expect(opened.single.type, NotificationType.newMessage);
    expect(opened.single.referenceId, 'c-1');
    expect(opened.single.title, 'Tin nhắn mới từ An');

    // App đã sẵn sàng: bấm push lúc chạy nền mở ngay
    messaging.taps.add(
      const PushTap(
        title: 'Con vắng học',
        data: {
          'notification_id': 'n-1',
          'notification_type': 'child_absent',
          'data': '{"child_id":"k-1","session_id":"s-1"}',
        },
      ),
    );
    await Future<void>.delayed(Duration.zero);
    expect(opened, hasLength(2));
    expect(opened.last.type, NotificationType.childAbsent);
    expect(opened.last.data?.childId, 'k-1');
  });

  test('notificationFromPush chịu được data hỏng và loại lạ', () {
    final n = notificationFromPush(
      const PushTap(
        title: 't',
        data: {'notification_type': 'loai_moi', 'data': '{hỏng'},
      ),
    );
    expect(n, isNotNull);
    expect(n!.type, NotificationType.unknown);
    expect(n.data, isNull);
  });

  group('push foreground', () {
    test('init đặt cách hiện push foreground (iOS) đúng 1 lần', () async {
      await svc.init();
      await svc.init();
      expect(messaging.presentationCalls, 1);
    });

    test('lỗi đặt cách hiện iOS không tắt push', () async {
      messaging.failPresentation = true;
      await svc.init();
      expect(svc.isEnabled, isTrue);
    });

    test('app sẵn sàng → gọi onForeground + stream với model đúng', () async {
      final shown = <NotificationModel>[];
      svc.onForeground = shown.add;
      await svc.init();
      final signals = <NotificationModel>[];
      final sub = svc.foregroundNotifications.listen(signals.add);
      svc.markAppReady();

      messaging.foreground.add(_foregroundPush);
      await Future<void>.delayed(Duration.zero);

      expect(shown, hasLength(1));
      final n = shown.single;
      expect(n.id, 'n-9');
      expect(n.title, 'Bài tập mới');
      expect(n.body, 'Toán chương 3');
      expect(n.type, NotificationType.newMessage);
      expect(n.referenceId, 'c-9');
      expect(signals, [n]);
      await sub.cancel();
    });

    test(
      'chưa sẵn sàng hoặc đã đăng xuất → không gọi, không giữ lại',
      () async {
        final shown = <NotificationModel>[];
        svc.onForeground = shown.add;
        await svc.init();

        messaging.foreground.add(_foregroundPush);
        await Future<void>.delayed(Duration.zero);
        expect(shown, isEmpty);

        // markAppReady không mở lại push foreground đã bỏ
        svc.markAppReady();
        expect(shown, isEmpty);

        await svc.clearLocal();
        messaging.foreground.add(_foregroundPush);
        await Future<void>.delayed(Duration.zero);
        expect(shown, isEmpty);
      },
    );

    test('dispose huỷ subscription foreground', () async {
      final shown = <NotificationModel>[];
      svc.onForeground = shown.add;
      await svc.init();
      svc.markAppReady();
      expect(messaging.foreground.hasListener, isTrue);

      await svc.dispose();
      expect(messaging.foreground.hasListener, isFalse);
      expect(messaging.taps.hasListener, isFalse);
      messaging.foreground.add(_foregroundPush);
      await Future<void>.delayed(Duration.zero);
      expect(shown, isEmpty);
    });
  });
}
