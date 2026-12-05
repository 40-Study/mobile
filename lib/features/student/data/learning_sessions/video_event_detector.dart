import 'package:study/features/student/data/learning_sessions/learning_session_tracker.dart';

/// Suy ra play/pause/seek/rate_change từ các lần đọc trạng thái player.
///
/// video_player chỉ báo trạng thái hiện tại, không báo "vừa tua"; tua được
/// nhận ra khi vị trí lệch quá [seekTolerance] so với vị trí dự kiến.
class VideoEventDetector {
  VideoEventDetector(this._tracker, {Stopwatch? stopwatch})
    : _sinceLast = stopwatch ?? Stopwatch();

  static const seekTolerance = Duration(seconds: 2);

  final LearningSessionTracker _tracker;
  final Stopwatch _sinceLast;

  Duration? _lastPosition;
  double _lastRate = 1;
  bool _wasPlaying = false;

  /// Mốc đầu (không ghi sự kiện), gọi khi player sẵn sàng hoặc vừa tạo lại.
  void reset({
    required Duration position,
    required bool isPlaying,
    required double rate,
  }) {
    _lastPosition = position;
    _lastRate = rate;
    _wasPlaying = isPlaying;
    _sinceLast
      ..reset()
      ..start();
  }

  void onValue({
    required Duration position,
    required bool isPlaying,
    required double rate,
  }) {
    final last = _lastPosition;
    if (last == null) {
      reset(position: position, isPlaying: isPlaying, rate: rate);
      return;
    }
    final seconds = position.inMilliseconds / 1000;
    final expected = _wasPlaying
        ? last +
              Duration(
                milliseconds: (_sinceLast.elapsedMilliseconds * _lastRate)
                    .round(),
              )
        : last;
    if ((position - expected).abs() > seekTolerance) {
      _tracker.record(
        LearningEventType.seek,
        from: last.inMilliseconds / 1000,
        to: seconds,
      );
    }
    if (rate != _lastRate) {
      _tracker.record(
        LearningEventType.rateChange,
        position: seconds,
        rate: rate,
      );
    }
    if (isPlaying != _wasPlaying) {
      _tracker.record(
        isPlaying ? LearningEventType.play : LearningEventType.pause,
        position: seconds,
      );
    }
    reset(position: position, isPlaying: isPlaying, rate: rate);
  }

  /// Controller mới bắt đầu lại từ 0: lần đọc kế tiếp chỉ làm mốc.
  void forget() => _lastPosition = null;
}
