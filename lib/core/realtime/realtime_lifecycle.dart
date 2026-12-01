import 'dart:async';

import 'package:flutter/widgets.dart';

/// Nguồn trạng thái foreground/background cho realtime client.
abstract class RealtimeLifecycle {
  /// true = app vào foreground, false = vào nền.
  Stream<bool> get foregroundChanges;

  void dispose();
}

/// Theo dõi lifecycle app bằng [AppLifecycleListener].
class AppRealtimeLifecycle implements RealtimeLifecycle {
  AppRealtimeLifecycle() {
    _listener = AppLifecycleListener(
      onResume: () => _changes.add(true),
      onHide: () => _changes.add(false),
    );
  }

  final _changes = StreamController<bool>.broadcast();
  late final AppLifecycleListener _listener;

  @override
  Stream<bool> get foregroundChanges => _changes.stream;

  @override
  void dispose() {
    _listener.dispose();
    unawaited(_changes.close());
  }
}
