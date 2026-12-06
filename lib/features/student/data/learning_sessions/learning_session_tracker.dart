import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:study/features/student/data/learning_sessions/learning_session_api.dart';

/// Sự kiện mobile gửi (tập con `model.LearningEventTypes`).
/// App vào nền = `tab_hidden`; không chạm màn hình khi video phát =
/// `idle_start` (xem [LearningIdleWatcher]).
enum LearningEventType {
  play('play'),
  pause('pause'),
  seek('seek'),
  rateChange('rate_change'),
  tabHidden('tab_hidden'),
  tabVisible('tab_visible'),
  idleStart('idle_start'),
  idleEnd('idle_end'),
  interaction('interaction');

  const LearningEventType(this.apiValue);

  final String apiValue;
}

/// Thời gian đơn điệu kể từ khi tạo tracker (làm `at_ms`); test thay bằng fake.
typedef LearningElapsed = Duration Function();

/// Timer định kỳ đẩy lô; test thay bằng fake.
typedef LearningTimerFactory =
    Timer Function(Duration interval, void Function(Timer) onTick);

/// Một phiên học khi xem video bài: tạo phiên → gom sự kiện gửi theo lô → end.
///
/// Mọi lỗi đều im lặng: theo dõi chỉ phục vụ điểm tập trung,
/// không được chặn việc xem video.
class LearningSessionTracker {
  LearningSessionTracker(
    this._api, {
    LearningElapsed? elapsed,
    LearningTimerFactory? timerFactory,
    DateTime Function()? clock,
    this.flushInterval = const Duration(seconds: 30),
  }) : _elapsed = elapsed ?? _stopwatchElapsed(),
       _timerFactory = timerFactory ?? Timer.periodic,
       _clock = clock ?? DateTime.now;

  /// Server: ≤200 sự kiện một lô (`TOO_MANY_EVENTS`).
  static const maxBatch = 200;

  /// Server chặn body >64KB; chừa chỗ cho phần bọc JSON.
  static const maxBatchBytes = 60 * 1024;

  /// Trần bộ đệm khi mạng lỗi kéo dài; bỏ sự kiện cũ nhất.
  static const maxBuffered = 1000;

  final LearningSessionApi _api;
  final LearningElapsed _elapsed;
  final LearningTimerFactory _timerFactory;
  final DateTime Function() _clock;
  final Duration flushInterval;

  final List<Map<String, Object>> _buffer = [];
  String? _sessionId;
  Timer? _timer;
  bool _started = false;
  bool _stopped = false;
  bool _flushing = false;

  // Tạo phiên lỗi hoặc server từ chối lô vĩnh viễn → bỏ theo dõi
  bool _disabled = false;

  // Mốc elapsed lúc gửi client_started_at; at_ms tính từ đây
  int _originMs = 0;

  String? get sessionId => _sessionId;

  /// Đã gọi [start] (tạo phiên khi bắt đầu phát lần đầu).
  bool get isStarted => _started;
  int get bufferedCount => _buffer.length;

  /// Tạo phiên một lần; sự kiện ghi trước khi có session_id được giữ lại.
  Future<void> start(String lessonId) async {
    if (_started || _stopped) return;
    _started = true;
    _originMs = _elapsed().inMilliseconds;
    try {
      final id = await _api.create(
        lessonId: lessonId,
        clientStartedAt: _clock(),
      );
      if (id == null) {
        _disable();
        return;
      }
      _sessionId = id;
    } catch (_) {
      // LESSON_LOCKED, 429, mạng... → xem video bình thường, không theo dõi
      _disable();
      return;
    }
    if (_stopped) {
      // Rời màn khi đang tạo phiên → chốt luôn với sự kiện đã có
      await _finish();
      return;
    }
    _timer = _timerFactory(flushInterval, (_) => unawaited(flush()));
    if (_buffer.length >= maxBatch) unawaited(flush());
  }

  void record(
    LearningEventType type, {
    double? position,
    double? from,
    double? to,
    double? rate,
  }) {
    if (_stopped || _disabled) return;
    _buffer.add({
      'type': type.apiValue,
      // Elapsed thô; đổi sang at_ms (tính từ lúc tạo phiên) khi gửi
      'at_ms': _elapsed().inMilliseconds,
      if (position != null) 'position_seconds': _clean(position),
      if (from != null) 'from_seconds': _clean(from),
      if (to != null) 'to_seconds': _clean(to),
      if (rate != null) 'rate': _clean(rate),
    });
    if (_buffer.length > maxBuffered) {
      _buffer.removeRange(0, _buffer.length - maxBuffered);
    }
    if (_buffer.length >= maxBatch) unawaited(flush());
  }

  /// Gửi hết bộ đệm theo lô; lỗi tạm thời giữ lại để lần sau gửi.
  Future<void> flush() async {
    final id = _sessionId;
    if (id == null || _disabled || _flushing) return;
    _flushing = true;
    try {
      while (_buffer.isNotEmpty && !_disabled) {
        final batch = _nextBatch();
        try {
          await _api.addEvents(id, batch.map(_toWire).toList());
          _buffer.removeRange(0, batch.length);
        } catch (e) {
          if (_isPermanent(e)) {
            // SESSION_ENDED, SESSION_EVENT_LIMIT, 404... gửi lại cũng lỗi
            _disable();
          }
          return;
        }
      }
    } finally {
      _flushing = false;
    }
  }

  /// Rời player: gửi lô cuối rồi end; gọi nhiều lần vẫn chỉ end một lần.
  Future<void> stop() async {
    if (_stopped) return;
    _stopped = true;
    _timer?.cancel();
    _timer = null;
    // Phiên chưa tạo xong: start() sẽ tự chốt khi có session_id
    if (_sessionId == null) return;
    await _finish();
  }

  Future<void> _finish() async {
    final id = _sessionId;
    if (id == null) return;
    // Đợi lô đang gửi xong để lô cuối không bị bỏ qua
    while (_flushing) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    await flush();
    try {
      await _api.end(id);
    } catch (_) {}
  }

  List<Map<String, Object>> _nextBatch() {
    var count = _buffer.length < maxBatch ? _buffer.length : maxBatch;
    while (count > 1 &&
        utf8.encode(jsonEncode({'events': _buffer.sublist(0, count)})).length >
            maxBatchBytes) {
      count ~/= 2;
    }
    return _buffer.sublist(0, count);
  }

  // Sự kiện ghi trước khi tạo phiên → at_ms = 0
  Map<String, Object> _toWire(Map<String, Object> event) {
    final at = (event['at_ms']! as int) - _originMs;
    return {...event, 'at_ms': at < 0 ? 0 : at};
  }

  void _disable() {
    _disabled = true;
    _buffer.clear();
    _timer?.cancel();
    _timer = null;
  }

  // 4xx (trừ 408/429) là lỗi nội dung/trạng thái; mạng, 5xx, 429 thử lại sau
  static bool _isPermanent(Object e) {
    if (e is! DioException) return false;
    final status = e.response?.statusCode;
    if (status == null) return false;
    return status >= 400 && status < 500 && status != 408 && status != 429;
  }

  // Server từ chối NaN/Inf/số âm (ERR_INVALID_EVENT) → chặn từ client
  static double _clean(double v) =>
      v.isFinite && v > 0 ? (v * 1000).roundToDouble() / 1000 : 0;

  static LearningElapsed _stopwatchElapsed() {
    final watch = Stopwatch()..start();
    return () => watch.elapsed;
  }
}
