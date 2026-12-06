import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:study/core/logger/app_logger.dart';
import 'package:study/core/push/push_config.dart';
import 'package:study/features/student/data/models/notification_model.dart';

/// Lớp mỏng quanh FirebaseMessaging để test được logic của service.
abstract class PushMessaging {
  Future<bool> requestPermission();
  Future<String?> getToken();
  Future<void> deleteToken();
  Stream<String> get onTokenRefresh;
  Stream<PushTap> get onTap;

  /// Push tới khi app đang mở (foreground); hệ thống không tự hiện.
  Stream<PushTap> get onForeground;
  Future<PushTap?> initialTap();

  /// iOS: cách hệ thống trình bày push foreground (Android bỏ qua).
  Future<void> configureForegroundPresentation();
}

/// Một push (bấm vào hoặc tới lúc foreground): tiêu đề/nội dung + `data`
/// backend gửi kèm.
class PushTap {
  const PushTap({this.title, this.body, this.data = const {}});

  final String? title;
  final String? body;
  final Map<String, dynamic> data;
}

/// Gọi `POST/DELETE /api/notifications/devices` (Dio có AuthInterceptor).
abstract class PushDeviceApi {
  Future<void> register(String token, String platform);
  Future<void> unregister(String token);
}

class DioPushDeviceApi implements PushDeviceApi {
  DioPushDeviceApi(this._dio);

  final Dio _dio;

  @override
  Future<void> register(String token, String platform) => _dio.post<dynamic>(
    '/api/notifications/devices',
    data: {'token': token, 'platform': platform},
  );

  @override
  Future<void> unregister(String token) => _dio.delete<dynamic>(
    '/api/notifications/devices',
    data: {'token': token},
  );
}

// firebase_messaging 17 đánh dấu getToken/onTokenRefresh/deleteToken là
// deprecated để chuyển sang register()/onRegistered (trả Firebase Installation
// ID cho cơ chế direct-send). Backend gửi bằng Firebase Admin SDK theo
// registration token, nên vẫn dùng API token cho tới khi backend hỗ trợ FID.
// ignore_for_file: deprecated_member_use

class FirebasePushMessaging implements PushMessaging {
  FirebaseMessaging get _m => FirebaseMessaging.instance;

  @override
  Future<bool> requestPermission() async {
    final settings = await _m.requestPermission();
    return settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
  }

  @override
  Future<String?> getToken() async {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      // iOS: FCM token chỉ có sau khi APNs cấp token; chờ ngắn rồi mới hỏi.
      for (var i = 0; i < 5; i++) {
        if (await _m.getAPNSToken() != null) break;
        await Future<void>.delayed(const Duration(seconds: 1));
      }
    }
    return _m.getToken();
  }

  @override
  Future<void> deleteToken() => _m.deleteToken();

  @override
  Stream<String> get onTokenRefresh => _m.onTokenRefresh;

  @override
  Stream<PushTap> get onTap => FirebaseMessaging.onMessageOpenedApp.map(_toTap);

  @override
  Stream<PushTap> get onForeground => FirebaseMessaging.onMessage.map(_toTap);

  @override
  Future<void> configureForegroundPresentation() async {
    if (defaultTargetPlatform != TargetPlatform.iOS) return;
    // Không hiện alert hệ thống: app tự hiện banner trong app, tránh trùng.
    await _m.setForegroundNotificationPresentationOptions(
      alert: false,
      badge: true,
      sound: false,
    );
  }

  @override
  Future<PushTap?> initialTap() async {
    final m = await _m.getInitialMessage();
    return m == null ? null : _toTap(m);
  }

  static PushTap _toTap(RemoteMessage m) => PushTap(
    title: m.notification?.title,
    body: m.notification?.body,
    data: m.data,
  );
}

/// Push thiết bị qua FCM.
///
/// - [init]: lúc app khởi động; thiếu cấu hình Firebase → [isEnabled] = false,
///   mọi hàm khác thành no-op.
/// - [syncToken]: khi đã đăng nhập; xin quyền, gửi token lên backend, theo dõi
///   token đổi.
/// - [unregister]: TRƯỚC khi gọi API đăng xuất (API cần token đăng nhập).
/// - [clearLocal]: khi xoá phiên (đăng xuất, hết phiên): huỷ token FCM trên máy
///   để tài khoản cũ không nhận push trên máy này nữa.
/// - Bấm vào push → [onOpen] khi app sẵn sàng ([markAppReady]).
/// - Push tới lúc app đang mở → [onForeground] + [foregroundNotifications]
///   chỉ khi app sẵn sàng (đã đăng nhập); trước đó bỏ qua.
class PushNotificationService {
  PushNotificationService({
    required PushDeviceApi api,
    PushMessaging? messaging,
    String? platform,
    FirebaseOptions? Function()? options,
    Future<void> Function(FirebaseOptions)? initializeFirebase,
  }) : _api = api,
       _messagingOverride = messaging,
       _platform = platform ?? pushPlatformName(),
       _options = options ?? firebaseOptionsFromEnv,
       _initializeFirebase =
           initializeFirebase ??
           ((o) => Firebase.initializeApp(options: o).then((_) {}));

  final PushDeviceApi _api;
  final PushMessaging? _messagingOverride;
  final String? _platform;
  final FirebaseOptions? Function() _options;
  final Future<void> Function(FirebaseOptions) _initializeFirebase;

  PushMessaging? _messaging;
  StreamSubscription<String>? _refreshSub;
  StreamSubscription<PushTap>? _tapSub;
  StreamSubscription<PushTap>? _foregroundSub;
  final _foregroundController = StreamController<NotificationModel>.broadcast();
  String? _registeredToken;
  PushTap? _pendingTap;
  bool _appReady = false;

  /// Mở màn tương ứng thông báo; app gắn khi dựng (xem App).
  void Function(NotificationModel notification)? onOpen;

  /// Hiện banner trong app cho push foreground; app gắn khi dựng (xem App).
  void Function(NotificationModel notification)? onForeground;

  /// Push foreground đã nhận (app sẵn sàng): để badge chưa đọc refresh.
  Stream<NotificationModel> get foregroundNotifications =>
      _foregroundController.stream;

  bool get isEnabled => _messaging != null;

  @visibleForTesting
  String? get registeredToken => _registeredToken;

  Future<void> init() async {
    if (_messaging != null || _platform == null) return;
    try {
      if (_messagingOverride != null) {
        _messaging = _messagingOverride;
      } else {
        final options = _options();
        if (options == null) {
          AppLogger.i('Push: chưa cấu hình Firebase trong .env, tắt push');
          return;
        }
        await _initializeFirebase(options);
        _messaging = FirebasePushMessaging();
      }
      _tapSub = _messaging!.onTap.listen(_handleTap);
      _foregroundSub = _messaging!.onForeground.listen(_handleForeground);
      await _configureForegroundPresentation(_messaging!);
      final initial = await _messaging!.initialTap();
      if (initial != null) _handleTap(initial);
    } catch (e) {
      AppLogger.w('Push: không khởi tạo được Firebase', e);
      unawaited(_tapSub?.cancel());
      unawaited(_foregroundSub?.cancel());
      _tapSub = null;
      _foregroundSub = null;
      _messaging = null;
    }
  }

  // Lỗi cấu hình trình bày iOS không được tắt cả push.
  Future<void> _configureForegroundPresentation(PushMessaging m) async {
    try {
      await m.configureForegroundPresentation();
    } catch (e) {
      AppLogger.w('Push: không đặt được cách hiện push foreground (iOS)', e);
    }
  }

  /// Đã đăng nhập: gửi token hiện tại lên backend và theo dõi token đổi.
  Future<void> syncToken() async {
    final messaging = _messaging;
    final platform = _platform;
    if (messaging == null || platform == null) return;
    try {
      if (!await messaging.requestPermission()) {
        AppLogger.i('Push: người dùng không cho phép thông báo');
        return;
      }
      final token = await messaging.getToken();
      if (token == null || token.isEmpty) return;
      await _register(token, platform);
      _refreshSub ??= messaging.onTokenRefresh.listen(
        (t) => unawaited(_register(t, platform)),
      );
    } catch (e) {
      AppLogger.w('Push: không đồng bộ được token', e);
    }
  }

  Future<void> _register(String token, String platform) async {
    try {
      await _api.register(token, platform);
      _registeredToken = token;
    } catch (e) {
      AppLogger.w('Push: backend không nhận token', e);
    }
  }

  /// Gọi trước API đăng xuất. Lỗi mạng không chặn đăng xuất.
  Future<void> unregister() async {
    final token = _registeredToken;
    if (token == null) return;
    try {
      await _api.unregister(token).timeout(const Duration(seconds: 5));
    } catch (e) {
      AppLogger.w('Push: không huỷ được token trên backend', e);
    }
  }

  /// Xoá phiên: huỷ token FCM trên máy (backend sẽ tự xoá token này ở lần gửi
  /// sau) và ngừng theo dõi token đổi. Lần đăng nhập sau lấy token mới.
  Future<void> clearLocal() async {
    await _refreshSub?.cancel();
    _refreshSub = null;
    _pendingTap = null;
    _appReady = false;
    final hadToken = _registeredToken != null;
    _registeredToken = null;
    final messaging = _messaging;
    if (messaging == null || !hadToken) return;
    try {
      await messaging.deleteToken();
    } catch (e) {
      AppLogger.w('Push: không xoá được token FCM trên máy', e);
    }
  }

  /// Màn chính đã hiện (đã đăng nhập): mở push đang chờ (bấm lúc app tắt).
  void markAppReady() {
    _appReady = true;
    final pending = _pendingTap;
    _pendingTap = null;
    if (pending != null) _handleTap(pending);
  }

  void _handleTap(PushTap tap) {
    final open = onOpen;
    if (!_appReady || open == null) {
      _pendingTap = tap;
      return;
    }
    final model = notificationFromPush(tap);
    if (model != null) open(model);
  }

  // Chưa sẵn sàng (chưa đăng nhập, đã đăng xuất) → bỏ, không giữ lại như tap:
  // push foreground chỉ là báo tức thời, thông báo vẫn còn trên server.
  void _handleForeground(PushTap push) {
    if (!_appReady) return;
    final model = notificationFromPush(push);
    if (model == null) return;
    _foregroundController.add(model);
    onForeground?.call(model);
  }

  Future<void> dispose() async {
    await _refreshSub?.cancel();
    await _tapSub?.cancel();
    await _foregroundSub?.cancel();
    _refreshSub = null;
    _tapSub = null;
    _foregroundSub = null;
    await _foregroundController.close();
  }
}

/// Dựng [NotificationModel] từ push (cùng field với sự kiện WebSocket
/// `notification`) để dùng lại logic điều hướng của danh sách thông báo.
NotificationModel? notificationFromPush(PushTap tap) {
  final d = tap.data;
  Object? extra;
  final rawData = d['data'];
  if (rawData is String && rawData.isNotEmpty) {
    try {
      extra = jsonDecode(rawData);
    } catch (_) {}
  } else if (rawData is Map) {
    extra = rawData;
  }
  try {
    return NotificationModel.fromJson({
      'id': (d['notification_id'] as String?) ?? '',
      'title': tap.title ?? (d['title'] as String?) ?? '',
      'content': tap.body ?? (d['content'] as String?) ?? '',
      'notification_type': d['notification_type'],
      'created_at':
          (d['created_at'] as String?) ??
          DateTime.now().toUtc().toIso8601String(),
      'reference_type': d['reference_type'],
      'reference_id': d['reference_id'],
      'data': extra,
    });
  } catch (e) {
    AppLogger.w('Push: data không đọc được', e);
    return null;
  }
}
