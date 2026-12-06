import 'dart:async';

import 'package:study/features/student/data/learning_sessions/learning_session_tracker.dart';

/// Timer một lần; test thay bằng fake.
typedef LearningOneShotTimer =
    Timer Function(Duration delay, void Function() onFire);

/// Phát hiện học viên không chạm màn hình khi video đang phát (cùng ngưỡng
/// web `use-engagement-tracker.ts`, contract C1):
/// - [idleAfter] không thao tác khi video phát → `idle_start`;
/// - thao tác lại → `idle_end`;
/// - `interaction` tối đa một lần mỗi [interactionEvery].
///
/// Ngồi xem không chạm là bình thường: backend ân hạn thêm 4 phút và chỉ trừ
/// một nửa phần sau đó, nên idle một mình không làm phiên bị chấm
/// `distracted` (backend `learning_focus_rules.go`).
class LearningIdleWatcher {
  LearningIdleWatcher(
    this._tracker, {
    required double? Function() position,
    this.idleAfter = const Duration(seconds: 60),
    this.interactionEvery = const Duration(seconds: 10),
    LearningOneShotTimer? timer,
    Duration Function()? elapsed,
  }) : _position = position,
       _timer = timer ?? Timer.new,
       _elapsed = elapsed ?? _stopwatchElapsed();

  final LearningSessionTracker _tracker;
  final double? Function() _position;
  final Duration idleAfter;
  final Duration interactionEvery;
  final LearningOneShotTimer _timer;
  final Duration Function() _elapsed;

  Timer? _idleTimer;
  bool _playing = false;
  bool _idle = false;
  bool _disposed = false;
  Duration? _lastInteraction;

  bool get isIdle => _idle;

  /// Gọi mỗi lần đọc trạng thái player; chỉ đếm giờ khi video đang phát.
  void setPlaying(bool playing) {
    if (_disposed || playing == _playing) return;
    _playing = playing;
    if (playing) {
      _arm();
    } else {
      // Dừng video rồi đi đâu đó đã có `pause`; idle đang có giữ tới khi
      // thao tác lại (giống web).
      _idleTimer?.cancel();
      _idleTimer = null;
    }
  }

  /// Một lần chạm/cuộn bất kỳ trong app.
  void onActivity() {
    if (_disposed) return;
    if (_idle) {
      _idle = false;
      _tracker.record(LearningEventType.idleEnd, position: _position());
    }
    final now = _elapsed();
    final last = _lastInteraction;
    if (last == null || now - last >= interactionEvery) {
      _lastInteraction = now;
      _tracker.record(LearningEventType.interaction, position: _position());
    }
    if (_playing) _arm();
  }

  void dispose() {
    _disposed = true;
    _idleTimer?.cancel();
    _idleTimer = null;
  }

  void _arm() {
    _idleTimer?.cancel();
    _idleTimer = _timer(idleAfter, () {
      _idleTimer = null;
      if (_disposed || !_playing || _idle) return;
      _idle = true;
      _tracker.record(LearningEventType.idleStart, position: _position());
    });
  }

  static Duration Function() _stopwatchElapsed() {
    final watch = Stopwatch()..start();
    return () => watch.elapsed;
  }
}
