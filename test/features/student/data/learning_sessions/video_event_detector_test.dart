import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/data/learning_sessions/learning_session_api.dart';
import 'package:study/features/student/data/learning_sessions/learning_session_tracker.dart';
import 'package:study/features/student/data/learning_sessions/video_event_detector.dart';

/// Ghi lại sự kiện thay vì gửi API.
class _RecordingTracker extends LearningSessionTracker {
  _RecordingTracker() : super(LearningSessionApi(Dio()));

  final events = <(LearningEventType, Map<String, double?>)>[];

  @override
  void record(
    LearningEventType type, {
    double? position,
    double? from,
    double? to,
    double? rate,
  }) => events.add((
    type,
    {'position': position, 'from': from, 'to': to, 'rate': rate},
  ));
}

/// Đồng hồ giả: test đặt [ms] là thời gian trôi kể từ lần đọc trước.
class _FakeStopwatch implements Stopwatch {
  int ms = 0;

  @override
  int get elapsedMilliseconds => ms;

  @override
  void reset() => ms = 0;

  @override
  void start() {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _RecordingTracker tracker;
  late _FakeStopwatch watch;
  late VideoEventDetector detector;

  void value(int posMs, {bool playing = true, double rate = 1}) =>
      detector.onValue(
        position: Duration(milliseconds: posMs),
        isPlaying: playing,
        rate: rate,
      );

  setUp(() {
    tracker = _RecordingTracker();
    watch = _FakeStopwatch();
    detector = VideoEventDetector(tracker, stopwatch: watch)
      ..reset(position: Duration.zero, isPlaying: false, rate: 1);
  });

  test('should record play then pause with position', () {
    value(0);
    watch.ms = 5000;
    value(5000, playing: false);

    expect(tracker.events.map((e) => e.$1), [
      LearningEventType.play,
      LearningEventType.pause,
    ]);
    expect(tracker.events.last.$2['position'], 5);
  });

  test('should not treat normal playback progress as seek', () {
    value(0);
    watch.ms = 500;
    value(500);
    // 1.5x: 1 giây thật đi được 1.5 giây video
    value(500, rate: 1.5);
    watch.ms = 1000;
    value(2000, rate: 1.5);

    expect(
      tracker.events.map((e) => e.$1),
      isNot(contains(LearningEventType.seek)),
    );
  });

  test('should record seek with from/to when position jumps', () {
    value(0);
    watch.ms = 1000;
    value(1000);
    watch.ms = 500;
    value(60000);
    // Tua lùi khi đang dừng
    value(60000, playing: false);
    value(10000, playing: false);

    final seeks = tracker.events
        .where((e) => e.$1 == LearningEventType.seek)
        .map((e) => (e.$2['from'], e.$2['to']))
        .toList();
    expect(seeks, [(1.0, 60.0), (60.0, 10.0)]);
  });

  test('should record rate change once', () {
    value(0, playing: false, rate: 2);
    value(0, playing: false, rate: 2);

    expect(tracker.events.single.$1, LearningEventType.rateChange);
    expect(tracker.events.single.$2['rate'], 2);
  });

  test('should not report seek after forget (new controller)', () {
    value(0);
    watch.ms = 1000;
    value(30000);
    tracker.events.clear();
    detector.forget();

    value(0, playing: false);

    expect(tracker.events, isEmpty);
  });
}
