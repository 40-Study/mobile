@Timeout(Duration(seconds: 30))
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/realtime/realtime_client.dart';
import 'package:study/core/realtime/realtime_event.dart';
import 'package:study/core/realtime/realtime_lifecycle.dart';
import 'package:study/core/realtime/realtime_url.dart';

/// WebSocket server cục bộ giống backend: ping→pong, từ chối kênh trong [denied].
class _FakeWsServer {
  late HttpServer _server;
  final sockets = <WebSocket>[];
  final received = <Map<String, dynamic>>[];
  final authHeaders = <String?>[];
  final denied = <String>{};
  final _receivedCtrl = StreamController<Map<String, dynamic>>.broadcast();
  final _connectedCtrl = StreamController<WebSocket>.broadcast();

  /// Token hợp lệ; header khác → 401.
  String validToken = 'token-1';

  Uri get url => Uri.parse('ws://127.0.0.1:${_server.port}/api/ws');

  Stream<Map<String, dynamic>> get onReceived => _receivedCtrl.stream;
  Stream<WebSocket> get onConnected => _connectedCtrl.stream;

  Iterable<Map<String, dynamic>> sent(String event) =>
      received.where((m) => m['event'] == event);

  Future<void> start() async {
    _server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    _server.listen((req) async {
      final auth = req.headers.value('authorization');
      authHeaders.add(auth);
      if (auth != 'Bearer $validToken') {
        req.response.statusCode = 401;
        await req.response.close();
        return;
      }
      final ws = await WebSocketTransformer.upgrade(req);
      sockets.add(ws);
      _connectedCtrl.add(ws);
      ws.listen((data) {
        final msg = jsonDecode(data as String) as Map<String, dynamic>;
        received.add(msg);
        if (msg['event'] == 'ping') ws.add(jsonEncode({'event': 'pong'}));
        final channel = (msg['payload'] as Map?)?['channel'];
        if (msg['event'] == 'subscribe' && denied.contains(channel)) {
          push(ws, 'error', {'code': 'subscribe_denied', 'message': 'no'});
        }
        _receivedCtrl.add(msg);
      });
    });
  }

  void push(WebSocket ws, String event, Object? payload) =>
      ws.add(jsonEncode({'event': event, 'payload': payload}));

  Future<void> close() async {
    for (final s in sockets) {
      await s.close();
    }
    await _server.close(force: true);
    await _receivedCtrl.close();
    await _connectedCtrl.close();
  }
}

/// Timer giả: test tự bắn, không chờ thời gian thật.
class _FakeTimer implements Timer {
  _FakeTimer(this.delay, this._callback);

  final Duration delay;
  final void Function() _callback;
  bool _active = true;

  void fire() {
    if (!_active) return;
    _active = false;
    _callback();
  }

  @override
  void cancel() => _active = false;

  @override
  bool get isActive => _active;

  @override
  int get tick => 0;
}

class _FakeTimers {
  final all = <_FakeTimer>[];

  Timer create(Duration delay, void Function() callback) {
    final t = _FakeTimer(delay, callback);
    all.add(t);
    return t;
  }

  List<_FakeTimer> get active => all.where((t) => t.isActive).toList();
}

class _FakeLifecycle implements RealtimeLifecycle {
  final _ctrl = StreamController<bool>.broadcast(sync: true);

  void set(bool foreground) => _ctrl.add(foreground);

  @override
  Stream<bool> get foregroundChanges => _ctrl.stream;

  @override
  void dispose() => unawaited(_ctrl.close());
}

// Chờ sự kiện (giới hạn chỉ để test không treo, logic không phụ thuộc giờ)
Future<T> _next<T>(Stream<T> s, [bool Function(T)? where]) =>
    (where == null ? s : s.where(where)).first.timeout(
      const Duration(seconds: 5),
    );

// Chạy hết microtask/future đang chờ (không có I/O)
Future<void> _flush() async {
  for (var i = 0; i < 20; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  group('realtimeUrlFromApiBase', () {
    test('should map https to wss and http to ws with /api/ws', () {
      expect(
        realtimeUrlFromApiBase('https://api.example.com').toString(),
        'wss://api.example.com/api/ws',
      );
      expect(
        realtimeUrlFromApiBase('http://10.0.2.2:5001/').toString(),
        'ws://10.0.2.2:5001/api/ws',
      );
      expect(
        realtimeUrlFromApiBase('https://host/api').toString(),
        'wss://host/api/ws',
      );
    });

    test('should reject empty, unknown scheme and ws in release', () {
      expect(realtimeUrlFromApiBase(''), isNull);
      expect(realtimeUrlFromApiBase('ftp://host'), isNull);
      expect(
        realtimeUrlFromApiBase('http://host', allowInsecure: false),
        isNull,
      );
      expect(
        realtimeUrlFromApiBase('https://host', allowInsecure: false),
        isNotNull,
      );
    });
  });

  group('WebSocketRealtimeClient', () {
    late _FakeWsServer server;
    late String? token;
    late String? identity;
    late int refreshCalls;
    late _FakeTimers timers;
    late WebSocketRealtimeClient client;

    WebSocketRealtimeClient build({
      Future<void> Function()? refresh,
      RealtimeLifecycle? lifecycle,
      RealtimeSocketConnector? connector,
    }) => WebSocketRealtimeClient(
      url: server.url,
      readToken: () async => token,
      readIdentity: () async => identity,
      refreshToken:
          refresh ??
          () async {
            refreshCalls++;
          },
      lifecycle: lifecycle,
      connector: connector,
      timerFactory: timers.create,
    );

    // Chờ cả server nhận socket lẫn client báo connected
    Future<WebSocket> connectBoth([void Function()? trigger]) async {
      final serverSide = _next(server.onConnected);
      final clientSide = _next(client.connected);
      (trigger ?? client.connect)();
      final ws = await serverSide;
      await clientSide;
      return ws;
    }

    setUp(() async {
      server = _FakeWsServer();
      await server.start();
      token = 'token-1';
      identity = 'user-1';
      refreshCalls = 0;
      timers = _FakeTimers();
      client = build();
    });

    tearDown(() async {
      await client.dispose();
      await server.close();
    });

    test('should connect with Bearer header and emit events by type', () async {
      final ws = await connectBoth();
      expect(server.authHeaders.single, 'Bearer token-1');
      expect(client.status, RealtimeStatus.connected);

      final typed = _next(client.on('conversation_message'));
      server
        ..push(ws, 'other', {'a': 1})
        ..push(ws, 'conversation_message', {'id': 'm1'});
      expect((await typed).payloadMap, {'id': 'm1'});
    });

    test(
      'should send subscribe once per channel and unsubscribe at zero',
      () async {
        await connectBoth();
        final sub = _next(server.onReceived, (m) => m['event'] == 'subscribe');
        client
          ..subscribe('conversation:1')
          ..subscribe('conversation:1');
        expect((await sub)['payload'], {'channel': 'conversation:1'});
        client.unsubscribe('conversation:1');
        final unsub = _next(
          server.onReceived,
          (m) => m['event'] == 'unsubscribe',
        );
        client.unsubscribe('conversation:1');
        await unsub;
        expect(server.sent('subscribe'), hasLength(1));
        expect(server.sent('unsubscribe'), hasLength(1));
      },
    );

    test(
      'should resubscribe channels after server closes connection',
      () async {
        final ws = await connectBoth();
        client.subscribe('conversation:abc');
        await _next(server.onReceived, (m) => m['event'] == 'subscribe');

        final waiting = _next(
          client.statusChanges,
          (s) => s == RealtimeStatus.reconnecting,
        );
        await ws.close();
        await waiting;
        final retry = timers.active.single;
        expect(retry.delay, const Duration(seconds: 1));

        final resub = _next(
          server.onReceived,
          (m) => m['event'] == 'subscribe' && server.sockets.length == 2,
        );
        await connectBoth(retry.fire);
        expect((await resub)['payload'], {'channel': 'conversation:abc'});
      },
    );

    test(
      'should back off 1s doubling to 30s cap while server is down',
      () async {
        var attempts = 0;
        await client.dispose();
        client = build(
          connector: (url, headers) async {
            attempts++;
            throw const SocketException('down');
          },
        );
        client.connect();
        final delays = <Duration>[];
        for (var i = 0; i < 7; i++) {
          await _flush();
          final t = timers.active.single;
          delays.add(t.delay);
          t.fire();
        }
        expect(delays.map((d) => d.inSeconds), [1, 2, 4, 8, 16, 30, 30]);
        expect(attempts, 7);
        await client.dispose();
        await _flush();
        // Dispose → không còn timer nối lại
        expect(timers.active, isEmpty);
      },
    );

    test('should refresh token on 401 handshake then reconnect', () async {
      token = 'expired';
      await client.dispose();
      client = build(
        refresh: () async {
          refreshCalls++;
          token = 'token-1';
        },
      );
      await connectBoth();
      expect(refreshCalls, 1);
      expect(server.authHeaders, ['Bearer expired', 'Bearer token-1']);
    });

    test('should stop as unauthorized when refresh does not help', () async {
      token = 'expired';
      final status = _next(
        client.statusChanges,
        (s) => s == RealtimeStatus.unauthorized,
      );
      client.connect();
      await status;
      await _flush();
      expect(refreshCalls, 1);
      // Không lặp handshake với token hỏng
      expect(timers.active, isEmpty);
      expect(server.authHeaders, hasLength(1));
    });

    test('should not send or reconnect after dispose', () async {
      var attempts = 0;
      await client.dispose();
      client = build(
        connector: (url, headers) {
          attempts++;
          return WebSocket.connect(url.toString(), headers: headers);
        },
      );
      await connectBoth();
      expect(client.send('ping'), isTrue);
      await client.dispose();
      expect(client.send('ping'), isFalse);
      client
        ..subscribe('conversation:x')
        ..connect();
      await _flush();
      expect(attempts, 1);
      expect(server.sent('subscribe'), isEmpty);
    });

    test('should drop events of old socket after disconnectAndClear', () async {
      final ws = await connectBoth();
      client.subscribe('conversation:1');
      // Chờ server nhận subscribe trước khi ngắt, tránh race mất gói
      await _next(server.onReceived, (m) => m['event'] == 'subscribe');
      final events = <RealtimeEvent>[];
      final sub = client.events.listen(events.add);
      await client.disconnectAndClear();
      server.push(ws, 'conversation_message', {'id': 'late'});
      await _flush();
      expect(events, isEmpty);
      expect(client.channels, isEmpty);
      expect(client.status, RealtimeStatus.idle);
      expect(timers.active, isEmpty);
      await sub.cancel();

      // Đăng nhập lại: dùng lại được, không mang kênh cũ
      await connectBoth();
      await _flush();
      expect(server.sent('subscribe'), hasLength(1));
    });

    test('should drop old channels when account changes', () async {
      final first = await connectBoth();
      client.subscribe('conversation:old');
      await _next(server.onReceived, (m) => m['event'] == 'subscribe');

      // User khác đăng nhập mà chưa gọi disconnectAndClear
      identity = 'user-2';
      final reopened = _next(server.onConnected);
      final resub = _next(
        server.onReceived,
        (m) => m['event'] == 'subscribe' && server.sockets.length == 2,
      );
      client
        ..connect()
        ..subscribe('conversation:new');
      await reopened;
      expect((await resub)['payload'], {'channel': 'conversation:new'});
      expect(client.channels, {'conversation:new'});
      expect(first.closeCode, isNotNull);
    });

    test('should drop channel denied by server and report it', () async {
      server.denied.add('conversation:deny');
      await connectBoth();
      final denied = _next(client.deniedChannels);
      client
        ..subscribe('conversation:ok')
        ..subscribe('conversation:deny');
      expect(await denied, 'conversation:deny');
      expect(client.channels, {'conversation:ok'});
    });

    test('should suspend in background and reconnect on resume', () async {
      final lifecycle = _FakeLifecycle();
      await client.dispose();
      client = build(lifecycle: lifecycle);
      await connectBoth();
      lifecycle.set(false);
      final grace = timers.active.single;
      expect(grace.delay, const Duration(seconds: 30));
      grace.fire();
      expect(client.status, RealtimeStatus.suspended);
      await connectBoth(() => lifecycle.set(true));
      expect(client.status, RealtimeStatus.connected);
      expect(server.sockets, hasLength(2));
    });
  });
}
