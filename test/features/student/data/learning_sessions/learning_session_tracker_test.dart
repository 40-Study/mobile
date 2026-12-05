import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/data/learning_sessions/learning_session_api.dart';
import 'package:study/features/student/data/learning_sessions/learning_session_tracker.dart';

/// Server giả: trả status theo path, ghi lại request.
class _Adapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  int createStatus = 201;
  int eventsStatus = 204;
  bool offline = false;

  List<RequestOptions> path(String suffix) =>
      requests.where((r) => r.uri.path.endsWith(suffix)).toList();

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (offline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
    }
    final p = options.uri.path;
    final (status, body) = switch (p) {
      '/api/learning-sessions' => (
        createStatus,
        createStatus == 201
            ? {
                'message': 'success',
                'data': {'session_id': 'sess-1'},
              }
            : {'code': 'LESSON_LOCKED'},
      ),
      _ when p.endsWith('/events') => (
        eventsStatus,
        eventsStatus == 204 ? null : {'code': 'SESSION_ENDED'},
      ),
      _ => (200, {'message': 'success', 'data': <String, Object>{}}),
    };
    return ResponseBody.fromString(
      body == null ? '' : jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _FakeTimer implements Timer {
  _FakeTimer(this.onTick);

  final void Function(Timer) onTick;
  bool cancelled = false;

  void fire() {
    if (!cancelled) onTick(this);
  }

  @override
  void cancel() => cancelled = true;

  @override
  bool get isActive => !cancelled;

  @override
  int get tick => 0;
}

void main() {
  late _Adapter adapter;
  late Duration elapsed;
  late List<_FakeTimer> timers;

  LearningSessionTracker build() {
    adapter = _Adapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = adapter;
    return LearningSessionTracker(
      LearningSessionApi(dio),
      elapsed: () => elapsed,
      clock: () => DateTime.utc(2026, 12, 5, 3),
      timerFactory: (interval, onTick) {
        expect(interval, const Duration(seconds: 30));
        final t = _FakeTimer(onTick);
        timers.add(t);
        return t;
      },
    );
  }

  List<Map<String, dynamic>> sentEvents(RequestOptions r) =>
      ((r.data as Map)['events'] as List).cast<Map<String, dynamic>>();

  setUp(() {
    elapsed = Duration.zero;
    timers = [];
  });

  test('should create session with lesson_id and ISO start time', () async {
    final tracker = build();

    await tracker.start('lesson-1');

    final req = adapter.requests.single;
    expect(req.method, 'POST');
    expect(req.uri.path, '/api/learning-sessions');
    expect(req.data, {
      'lesson_id': 'lesson-1',
      'client_started_at': '2026-12-05T03:00:00.000Z',
    });
    expect(tracker.sessionId, 'sess-1');
  });

  test('should batch events with at_ms and send on timer tick', () async {
    final tracker = build();
    // Sự kiện trước khi có session_id vẫn được giữ
    tracker.record(LearningEventType.play, position: 0);
    await tracker.start('lesson-1');
    elapsed = const Duration(seconds: 12, milliseconds: 345);
    tracker
      ..record(LearningEventType.seek, from: 10, to: 42.5)
      ..record(LearningEventType.rateChange, position: 42.5, rate: 1.5)
      ..record(LearningEventType.tabHidden, position: double.nan);
    expect(adapter.path('/events'), isEmpty);

    timers.single.fire();
    await pumpEventQueue();

    final req = adapter.path('/events').single;
    expect(req.uri.path, '/api/learning-sessions/sess-1/events');
    expect(sentEvents(req), [
      {'type': 'play', 'at_ms': 0, 'position_seconds': 0.0},
      {
        'type': 'seek',
        'at_ms': 12345,
        'from_seconds': 10.0,
        'to_seconds': 42.5,
      },
      {
        'type': 'rate_change',
        'at_ms': 12345,
        'position_seconds': 42.5,
        'rate': 1.5,
      },
      // NaN bị server từ chối cả lô → gửi 0
      {'type': 'tab_hidden', 'at_ms': 12345, 'position_seconds': 0.0},
    ]);
    expect(tracker.bufferedCount, 0);
  });

  test('should count at_ms from session start, not tracker creation', () async {
    final tracker = build();
    elapsed = const Duration(seconds: 5);
    tracker.record(LearningEventType.tabHidden);
    elapsed = const Duration(seconds: 8);
    await tracker.start('lesson-1');
    elapsed = const Duration(seconds: 10);
    tracker.record(LearningEventType.play, position: 3);

    await tracker.flush();

    final events = sentEvents(adapter.path('/events').single);
    expect(events.map((e) => e['at_ms']), [0, 2000]);
    expect(tracker.isStarted, isTrue);
  });

  test('should split into batches of at most 200 events', () async {
    final tracker = build();
    await tracker.start('lesson-1');

    for (var i = 0; i < 450; i++) {
      tracker.record(LearningEventType.play, position: i.toDouble());
    }
    await pumpEventQueue();
    await tracker.flush();

    final sizes = adapter
        .path('/events')
        .map((r) => sentEvents(r).length)
        .toList();
    expect(sizes, [200, 200, 50]);
    for (final r in adapter.path('/events')) {
      expect(utf8.encode(jsonEncode(r.data)).length, lessThan(64 * 1024));
    }
  });

  test('should keep events on network error and resend later', () async {
    final tracker = build();
    await tracker.start('lesson-1');
    tracker.record(LearningEventType.play, position: 1);
    adapter.offline = true;

    await tracker.flush();
    expect(tracker.bufferedCount, 1);

    adapter.offline = false;
    await tracker.flush();
    expect(sentEvents(adapter.path('/events').last), hasLength(1));
    expect(tracker.bufferedCount, 0);
  });

  test('should stop tracking after SESSION_ENDED without throwing', () async {
    final tracker = build();
    await tracker.start('lesson-1');
    adapter.eventsStatus = 409;
    tracker.record(LearningEventType.play, position: 1);

    await tracker.flush();
    tracker.record(LearningEventType.pause, position: 2);
    await tracker.flush();

    expect(adapter.path('/events'), hasLength(1));
    expect(tracker.bufferedCount, 0);
    expect(timers.single.cancelled, isTrue);
  });

  test('should stay silent and inert when lesson is locked', () async {
    final tracker = build();
    adapter.createStatus = 403;

    await tracker.start('lesson-1');
    tracker.record(LearningEventType.play, position: 1);
    await tracker.stop();

    expect(tracker.sessionId, isNull);
    expect(adapter.requests, hasLength(1));
    expect(timers, isEmpty);
  });

  test('should flush last batch then end exactly once on stop', () async {
    final tracker = build();
    await tracker.start('lesson-1');
    tracker.record(LearningEventType.pause, position: 30);

    await tracker.stop();
    await tracker.stop();
    tracker.record(LearningEventType.play, position: 31);

    expect(adapter.requests.map((r) => r.uri.path), [
      '/api/learning-sessions',
      '/api/learning-sessions/sess-1/events',
      '/api/learning-sessions/sess-1/end',
    ]);
    expect(timers.single.cancelled, isTrue);
  });

  test('should end session created after leaving the player', () async {
    final tracker = build();
    final started = tracker.start('lesson-1');
    tracker.record(LearningEventType.play, position: 0);
    unawaited(tracker.stop());

    await started;

    expect(adapter.requests.map((r) => r.uri.path), [
      '/api/learning-sessions',
      '/api/learning-sessions/sess-1/events',
      '/api/learning-sessions/sess-1/end',
    ]);
    expect(timers, isEmpty);
  });
}
