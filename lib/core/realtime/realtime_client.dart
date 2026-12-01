import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:study/core/logger/app_logger.dart';
import 'package:study/core/realtime/realtime_event.dart';
import 'package:study/core/realtime/realtime_lifecycle.dart';

/// Kết nối realtime dùng chung (`/api/ws`), singleton theo phiên đăng nhập.
abstract class RealtimeClient {
  RealtimeStatus get status;
  Stream<RealtimeStatus> get statusChanges;

  /// Mọi sự kiện server đẩy xuống.
  Stream<RealtimeEvent> get events;

  /// Sự kiện theo `type`.
  Stream<RealtimeEvent> on(String type);

  /// Bắn mỗi lần nối được (kể cả lần đầu) và đã đăng ký lại kênh → nơi dùng resync REST.
  Stream<void> get connected;

  /// Bắt đầu nối (idempotent).
  void connect();

  /// Đếm tham chiếu: chỉ gửi `subscribe` ở lần đầu, nối lại tự đăng ký lại.
  void subscribe(String channel);

  /// Kênh bị server từ chối (`subscribe_denied`), đã bỏ khỏi danh sách.
  Stream<String> get deniedChannels;

  /// Gửi `unsubscribe` khi không còn ai dùng kênh.
  void unsubscribe(String channel);

  /// Gửi `{event, payload}`; false khi chưa nối hoặc đã dispose.
  bool send(String event, [Object? payload]);

  /// Ngắt + xoá kênh (đăng xuất / đổi tài khoản); gọi [connect] để dùng lại.
  Future<void> disconnectAndClear();

  Future<void> dispose();
}

typedef RealtimeTokenReader = Future<String?> Function();

/// Đọc id user đang đăng nhập (đổi tài khoản → bỏ phiên realtime cũ).
typedef RealtimeIdentityReader = Future<String?> Function();

/// Refresh token qua cơ chế auth sẵn có (AuthInterceptor).
typedef RealtimeTokenRefresher = Future<void> Function();

typedef RealtimeSocketConnector =
    Future<WebSocket> Function(Uri url, Map<String, dynamic> headers);

/// Tạo timer (test thay bằng timer giả để không phụ thuộc thời gian thật).
typedef RealtimeTimerFactory =
    Timer Function(Duration delay, void Function() callback);

class WebSocketRealtimeClient implements RealtimeClient {
  WebSocketRealtimeClient({
    required Uri? url,
    required RealtimeTokenReader readToken,
    required RealtimeTokenRefresher refreshToken,
    RealtimeIdentityReader? readIdentity,
    RealtimeLifecycle? lifecycle,
    RealtimeSocketConnector? connector,
    RealtimeTimerFactory? timerFactory,
    this.initialBackoff = const Duration(seconds: 1),
    this.maxBackoff = const Duration(seconds: 30),
    this.pingInterval = const Duration(seconds: 25),
    this.backgroundGrace = const Duration(seconds: 30),
    this.connectTimeout = const Duration(seconds: 15),
  }) : _url = url,
       _readToken = readToken,
       _refreshToken = refreshToken,
       _readIdentity = readIdentity,
       _lifecycle = lifecycle,
       _connector = connector,
       _timer = timerFactory ?? Timer.new;

  final Uri? _url;
  final RealtimeTokenReader _readToken;
  final RealtimeTokenRefresher _refreshToken;
  final RealtimeIdentityReader? _readIdentity;
  final RealtimeLifecycle? _lifecycle;
  final RealtimeSocketConnector? _connector;
  final RealtimeTimerFactory _timer;
  final Duration initialBackoff;
  final Duration maxBackoff;
  final Duration pingInterval;
  final Duration backgroundGrace;
  final Duration connectTimeout;

  final _events = StreamController<RealtimeEvent>.broadcast();
  final _statuses = StreamController<RealtimeStatus>.broadcast();
  final _connected = StreamController<void>.broadcast();
  final _denied = StreamController<String>.broadcast();
  final _channels = <String, int>{};

  // Subscribe đã gửi, chờ `pong` xác nhận (server xử lý tuần tự)
  final _pendingSubscribes = <String>[];

  RealtimeStatus _status = RealtimeStatus.idle;
  WebSocket? _socket;
  HttpClient? _httpClient;
  StreamSubscription<dynamic>? _socketSub;
  StreamSubscription<bool>? _lifecycleSub;
  Timer? _retryTimer;
  Timer? _backgroundTimer;
  bool _wanted = false;
  bool _disposed = false;
  bool _inBackground = false;
  bool _authRetried = false;
  int _attempt = 0;

  /// User của phiên realtime hiện tại.
  String? _identity;

  // Tăng mỗi lần mở/đóng → callback của socket cũ bị bỏ qua
  int _generation = 0;

  Future<WebSocket> _connect(Uri url, Map<String, dynamic> headers) {
    final custom = _connector;
    if (custom != null) return custom(url, headers);
    // Dùng chung 1 HttpClient, đóng khi dispose
    final client = _httpClient ??= HttpClient()
      ..connectionTimeout = connectTimeout;
    return WebSocket.connect(
      url.toString(),
      headers: headers,
      customClient: client,
    );
  }

  /// Delay backoff cho lần thử thứ [attempt] (0-based): 1s, 2s, 4s… tối đa 30s.
  Duration backoffFor(int attempt) {
    final ms =
        initialBackoff.inMilliseconds * math.pow(2, math.min(attempt, 16));
    return Duration(
      milliseconds: math.min(ms.toInt(), maxBackoff.inMilliseconds),
    );
  }

  @override
  RealtimeStatus get status => _status;

  @override
  Stream<RealtimeStatus> get statusChanges => _statuses.stream;

  @override
  Stream<RealtimeEvent> get events => _events.stream;

  @override
  Stream<RealtimeEvent> on(String type) =>
      _events.stream.where((e) => e.type == type);

  @override
  Stream<void> get connected => _connected.stream;

  @override
  Stream<String> get deniedChannels => _denied.stream;

  /// Kênh đang giữ (để test/debug).
  Set<String> get channels => Set.unmodifiable(_channels.keys);

  @override
  void connect() {
    if (_disposed) return;
    _lifecycleSub ??= _lifecycle?.foregroundChanges.listen(_onForeground);
    if (_wanted && _status != RealtimeStatus.unauthorized) {
      // Socket đang sống: vẫn kiểm user để không giữ phiên của tài khoản cũ
      unawaited(_verifyIdentity());
      return;
    }
    _wanted = true;
    _authRetried = false;
    if (_inBackground) {
      _setStatus(RealtimeStatus.suspended);
      return;
    }
    unawaited(_open());
  }

  @override
  void subscribe(String channel) {
    if (_disposed || channel.isEmpty) return;
    final count = _channels[channel] ?? 0;
    _channels[channel] = count + 1;
    if (count == 0) _sendSubscribe(channel);
  }

  @override
  void unsubscribe(String channel) {
    final count = _channels[channel];
    if (count == null) return;
    if (count > 1) {
      _channels[channel] = count - 1;
      return;
    }
    _channels.remove(channel);
    _write(RealtimeEvents.unsubscribe, {'channel': channel});
  }

  @override
  bool send(String event, [Object? payload]) {
    if (_disposed) return false;
    return _write(event, payload);
  }

  // Subscribe + ping: pong về theo thứ tự → biết lỗi `subscribe_denied` của kênh nào
  void _sendSubscribe(String channel) {
    if (!_write(RealtimeEvents.subscribe, {'channel': channel})) return;
    _pendingSubscribes.add(channel);
    _write(RealtimeEvents.ping, null);
  }

  bool _write(String event, Object? payload) {
    final socket = _socket;
    if (socket == null || _status != RealtimeStatus.connected) return false;
    try {
      socket.add(jsonEncode({'event': event, 'payload': ?payload}));
      return true;
    } catch (_) {
      return false;
    }
  }

  // Đổi tài khoản mà chưa disconnectAndClear → bỏ kênh cũ, nối lại bằng token mới
  Future<bool> _verifyIdentity() async {
    final reader = _readIdentity;
    if (reader == null) return true;
    final before = Set.of(_channels.keys);
    final generation = _generation;
    String? id;
    try {
      id = await reader();
    } catch (_) {
      return true;
    }
    if (_disposed) return false;
    final previous = _identity;
    if (previous == null || id == null || id == previous) {
      _identity = id ?? previous;
      return true;
    }
    AppLogger.d('[WS] account changed, dropping old realtime session');
    _identity = id;
    // Chỉ bỏ kênh đã có trước khi phát hiện, kênh của user mới giữ lại
    for (final channel in before) {
      _channels.remove(channel);
    }
    _pendingSubscribes.clear();
    if (generation == _generation && _wanted) {
      _closeSocket();
      _attempt = 0;
      unawaited(_open());
    }
    return false;
  }

  Future<void> _open() async {
    if (_disposed || !_wanted || _inBackground) return;
    final url = _url;
    if (url == null) {
      _setStatus(RealtimeStatus.idle);
      return;
    }
    _retryTimer?.cancel();
    final generation = ++_generation;
    _setStatus(
      _attempt == 0 ? RealtimeStatus.connecting : RealtimeStatus.reconnecting,
    );
    final sameUser = await _verifyIdentity();
    if (!sameUser || !_isCurrent(generation)) return;
    final token = await _readToken();
    if (!_isCurrent(generation)) return;
    if (token == null || token.isEmpty) {
      _setStatus(RealtimeStatus.unauthorized);
      return;
    }
    WebSocket socket;
    try {
      socket = await _connect(url, {'Authorization': 'Bearer $token'});
    } on WebSocketException catch (e) {
      if (!_isCurrent(generation)) return;
      if (e.httpStatusCode == 401) {
        await _handleUnauthorized(generation, token);
        return;
      }
      _scheduleReconnect(generation);
      return;
    } catch (_) {
      if (!_isCurrent(generation)) return;
      _scheduleReconnect(generation);
      return;
    }
    if (!_isCurrent(generation)) {
      unawaited(socket.close(WebSocketStatus.normalClosure));
      return;
    }
    _attach(socket, generation);
  }

  bool _isCurrent(int generation) =>
      !_disposed && _wanted && generation == _generation;

  // Token hết hạn: refresh 1 lần rồi nối lại; vẫn lỗi → chờ đăng nhập lại
  Future<void> _handleUnauthorized(int generation, String oldToken) async {
    if (_authRetried) {
      _setStatus(RealtimeStatus.unauthorized);
      return;
    }
    _authRetried = true;
    AppLogger.d('[WS] handshake 401, refreshing session');
    try {
      await _refreshToken();
    } catch (_) {}
    if (!_isCurrent(generation)) return;
    final fresh = await _readToken();
    if (!_isCurrent(generation)) return;
    if (fresh == null || fresh.isEmpty || fresh == oldToken) {
      _setStatus(RealtimeStatus.unauthorized);
      return;
    }
    unawaited(_open());
  }

  void _attach(WebSocket socket, int generation) {
    _socket = socket;
    socket.pingInterval = pingInterval;
    _attempt = 0;
    _authRetried = false;
    _pendingSubscribes.clear();
    _socketSub = socket.listen(
      (data) => _onData(data, generation),
      onDone: () => _onClosed(socket, generation),
      onError: (Object _) => _onClosed(socket, generation),
      cancelOnError: true,
    );
    _setStatus(RealtimeStatus.connected);
    for (final channel in _channels.keys.toList()) {
      _sendSubscribe(channel);
    }
    AppLogger.d('[WS] connected, channels=${_channels.length}');
    _connected.add(null);
  }

  void _onData(Object? data, int generation) {
    // Sự kiện của socket cũ (trước khi đóng/đổi tài khoản) → bỏ
    if (generation != _generation || _disposed || data is! String) return;
    Object? decoded;
    try {
      decoded = jsonDecode(data);
    } catch (_) {
      return;
    }
    if (decoded is! Map) return;
    final type = decoded['event'];
    if (type is! String || type.isEmpty) return;
    final payload = decoded['payload'];
    if (type == RealtimeEvents.pong) {
      if (_pendingSubscribes.isNotEmpty) _pendingSubscribes.removeAt(0);
      return;
    }
    if (type == RealtimeEvents.error &&
        payload is Map &&
        payload['code'] == RealtimeEvents.subscribeDenied &&
        _pendingSubscribes.isNotEmpty) {
      // Không có quyền kênh → bỏ để khỏi đăng ký lại mãi
      final channel = _pendingSubscribes.first;
      _channels.remove(channel);
      if (!_denied.isClosed) _denied.add(channel);
    }
    if (!_events.isClosed) _events.add(RealtimeEvent(type, payload));
  }

  void _onClosed(WebSocket socket, int generation) {
    if (!identical(_socket, socket)) return;
    _socket = null;
    unawaited(_socketSub?.cancel());
    _socketSub = null;
    if (generation != _generation || _disposed || !_wanted) return;
    AppLogger.d('[WS] closed code=${socket.closeCode}');
    // Close do policy/auth → đi đường refresh khi nối lại (handshake 401)
    _scheduleReconnect(generation);
  }

  void _scheduleReconnect(int generation) {
    if (!_isCurrent(generation) || _inBackground) return;
    final delay = backoffFor(_attempt);
    _attempt++;
    _setStatus(RealtimeStatus.reconnecting);
    _retryTimer?.cancel();
    _retryTimer = _timer(delay, () {
      if (_isCurrent(generation)) unawaited(_open());
    });
  }

  void _onForeground(bool foreground) {
    if (_disposed) return;
    if (!foreground) {
      _inBackground = true;
      _backgroundTimer?.cancel();
      _backgroundTimer = _timer(backgroundGrace, _suspend);
      return;
    }
    _inBackground = false;
    _backgroundTimer?.cancel();
    _backgroundTimer = null;
    if (!_wanted) return;
    if (_socket == null ||
        _status == RealtimeStatus.suspended ||
        _status == RealtimeStatus.unauthorized) {
      // Mở lại app → nối ngay, không chờ backoff
      _attempt = 0;
      _authRetried = false;
      unawaited(_open());
    }
  }

  // Nền lâu → đóng socket nhưng giữ kênh để nối lại
  void _suspend() {
    if (!_inBackground || !_wanted) return;
    _closeSocket();
    _setStatus(RealtimeStatus.suspended);
  }

  void _closeSocket() {
    _generation++;
    _retryTimer?.cancel();
    _retryTimer = null;
    _pendingSubscribes.clear();
    final socket = _socket;
    _socket = null;
    unawaited(_socketSub?.cancel());
    _socketSub = null;
    if (socket != null) {
      unawaited(socket.close(WebSocketStatus.normalClosure));
    }
  }

  @override
  Future<void> disconnectAndClear() async {
    _wanted = false;
    _attempt = 0;
    _authRetried = false;
    _identity = null;
    _channels.clear();
    _backgroundTimer?.cancel();
    _closeSocket();
    _setStatus(RealtimeStatus.idle);
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    await disconnectAndClear();
    _disposed = true;
    await _lifecycleSub?.cancel();
    _lifecycle?.dispose();
    _httpClient?.close(force: true);
    _httpClient = null;
    await _events.close();
    await _statuses.close();
    await _connected.close();
    await _denied.close();
  }

  void _setStatus(RealtimeStatus next) {
    if (_status == next) return;
    _status = next;
    if (!_statuses.isClosed) _statuses.add(next);
  }
}
