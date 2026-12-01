import 'dart:async';

import 'package:study/features/student/data/friends/friends_realtime.dart';

/// Poll mặc định khi màn Bạn bè mở: backend không phát sự kiện cho
/// từ chối/huỷ/huỷ kết bạn.
const friendsPollInterval = Duration(seconds: 60);

/// Gộp các yêu cầu resync dồn dập (resume + nối lại WS cùng lúc).
const friendsResyncDebounce = Duration(milliseconds: 1500);

/// Vừa tải/resync trong khoảng này → bỏ resync mới.
const friendsResyncMinGap = Duration(seconds: 10);

/// Gộp sự kiện realtime + poll định kỳ + app resume thành một stream.
///
/// Chỉ poll khi [setActive] true (app foreground và màn đang hiển thị).
class FriendsLiveRefresh {
  FriendsLiveRefresh({
    Stream<FriendChange>? realtime,
    this.pollInterval = friendsPollInterval,
    this.debounce = friendsResyncDebounce,
    this.minGap = friendsResyncMinGap,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now {
    // Màn vừa mở = vừa tải xong → không resync ngay (connect lần đầu)
    _lastResync = _now();
    _realtimeSub = realtime?.listen((change) {
      if (change.kind == FriendChangeKind.resync) {
        requestResync();
      } else if (!_controller.isClosed) {
        _controller.add(change);
      }
    });
    _startPoll();
  }

  final Duration? pollInterval;
  final Duration debounce;
  final Duration minGap;
  final DateTime Function() _now;

  final _controller = StreamController<FriendChange>.broadcast();
  StreamSubscription<FriendChange>? _realtimeSub;
  Timer? _poll;
  Timer? _pending;
  late DateTime _lastResync;
  bool _active = true;
  bool _missedWhileInactive = false;

  Stream<FriendChange> get changes => _controller.stream;

  bool get isActive => _active;

  /// App resume.
  void resumed() => requestResync();

  /// Foreground + màn hiển thị → poll; tắt thì dừng, bật lại thì resync.
  void setActive(bool active) {
    if (active == _active) return;
    _active = active;
    if (active) {
      _startPoll();
      if (_missedWhileInactive) requestResync();
    } else {
      _poll?.cancel();
      _poll = null;
      _pending?.cancel();
      _pending = null;
      _missedWhileInactive = true;
    }
  }

  /// Yêu cầu resync, debounce + bỏ nếu vừa resync trong [minGap].
  void requestResync() {
    if (_controller.isClosed) return;
    if (!_active) {
      _missedWhileInactive = true;
      return;
    }
    _pending ??= Timer(debounce, _emitResync);
  }

  void _emitResync() {
    _pending = null;
    if (_controller.isClosed || !_active) return;
    final now = _now();
    if (now.difference(_lastResync) < minGap) return;
    _lastResync = now;
    _missedWhileInactive = false;
    _controller.add(const FriendChange(FriendChangeKind.resync));
  }

  void _startPoll() {
    final interval = pollInterval;
    if (interval == null || _poll != null || !_active) return;
    _poll = Timer.periodic(interval, (_) => requestResync());
  }

  Future<void> dispose() async {
    _poll?.cancel();
    _pending?.cancel();
    await _realtimeSub?.cancel();
    await _controller.close();
  }
}
