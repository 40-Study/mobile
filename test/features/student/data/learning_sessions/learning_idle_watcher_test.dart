import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/data/learning_sessions/learning_idle_watcher.dart';
import 'package:study/features/student/data/learning_sessions/learning_session_api.dart';
import 'package:study/features/student/data/learning_sessions/learning_session_tracker.dart';

/// Ghi lại sự kiện thay vì gửi API.
class _RecordingTracker extends LearningSessionTracker {
  _RecordingTracker() : super(LearningSessionApi(Dio()));

  final events = <LearningEventType>[];

  @override
  void record(
    LearningEventType type, {
    double? position,
    double? from,
    double? to,
    double? rate,
  }) => events.add(type);
}

/// Timer giả: test tự bắn bằng [fire].
class _FakeTimer implements Timer {
  _FakeTimer(this.onFire);

  final void Function() onFire;
  bool cancelled = false;

  void fire() {
    if (!cancelled) onFire();
  }

  @override
  void cancel() => cancelled = true;

  @override
  bool get isActive => !cancelled;

  @override
  int get tick => 0;
}

void main() {
  late _RecordingTracker tracker;
  late List<_FakeTimer> timers;
  late Duration now;
  late LearningIdleWatcher watcher;

  _FakeTimer lastTimer() => timers.last;

  setUp(() {
    tracker = _RecordingTracker();
    timers = [];
    now = Duration.zero;
    watcher = LearningIdleWatcher(
      tracker,
      position: () => 12,
      timer: (delay, onFire) {
        expect(delay, const Duration(seconds: 60));
        final t = _FakeTimer(onFire);
        timers.add(t);
        return t;
      },
      elapsed: () => now,
    );
  });

  test('60 giây không chạm khi video phát → idle_start một lần', () {
    watcher.setPlaying(true);
    lastTimer().fire();
    expect(tracker.events, [LearningEventType.idleStart]);
    expect(watcher.isIdle, isTrue);
    // Bắn lại (timer cũ) không ghi trùng
    lastTimer().fire();
    expect(tracker.events, [LearningEventType.idleStart]);
  });

  test('chạm lại → idle_end + interaction, đếm giờ lại từ đầu', () {
    watcher.setPlaying(true);
    lastTimer().fire();
    watcher.onActivity();
    expect(tracker.events, [
      LearningEventType.idleStart,
      LearningEventType.idleEnd,
      LearningEventType.interaction,
    ]);
    expect(watcher.isIdle, isFalse);
    expect(timers.length, 2);
    expect(timers.first.cancelled, isFalse); // đã bắn xong, không cần huỷ
  });

  test('video dừng thì không đếm idle', () {
    watcher
      ..setPlaying(true)
      ..setPlaying(false);
    expect(lastTimer().cancelled, isTrue);
    lastTimer().fire();
    expect(tracker.events, isEmpty);
    // Chạm khi dừng: chỉ interaction, không hẹn giờ idle
    watcher.onActivity();
    expect(tracker.events, [LearningEventType.interaction]);
    expect(timers.length, 1);
  });

  test('interaction tối đa một lần mỗi 10 giây', () {
    watcher.setPlaying(true);
    watcher.onActivity();
    now = const Duration(seconds: 5);
    watcher.onActivity();
    now = const Duration(seconds: 10);
    watcher.onActivity();
    expect(tracker.events, [
      LearningEventType.interaction,
      LearningEventType.interaction,
    ]);
  });

  test('dispose: huỷ hẹn giờ, bỏ qua mọi sự kiện sau đó', () {
    watcher
      ..setPlaying(true)
      ..dispose();
    expect(lastTimer().cancelled, isTrue);
    watcher.onActivity();
    expect(tracker.events, isEmpty);
  });

  test('loại sự kiện gửi đúng tên server', () {
    expect(LearningEventType.idleStart.apiValue, 'idle_start');
    expect(LearningEventType.idleEnd.apiValue, 'idle_end');
    expect(LearningEventType.interaction.apiValue, 'interaction');
  });
}
