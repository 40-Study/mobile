import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Điều khiển chế độ toàn màn hình của một [OrientationScope].
class OrientationScopeController extends ChangeNotifier {
  bool _fullscreen = false;

  bool get isFullscreen => _fullscreen;

  /// Ép ngang + ẩn UI hệ thống (vào được ngang cả khi máy khoá xoay).
  void enterFullscreen() {
    if (_fullscreen) return;
    _fullscreen = true;
    notifyListeners();
  }

  /// Trả về hướng cho phép của scope + hiện lại UI hệ thống.
  void exitFullscreen() {
    if (!_fullscreen) return;
    _fullscreen = false;
    notifyListeners();
  }
}

/// Cho phép xoay theo [orientations] khi màn đang hiển thị; có chế độ toàn
/// màn hình (ngang + immersive). Trả về dọc + UI hệ thống khi pop, khi bị màn
/// khác che hoặc dispose (app khoá dọc toàn cục ở `app_runner.dart`).
class OrientationScope extends StatefulWidget {
  const OrientationScope({
    super.key,
    required this.child,
    this.orientations = allOrientations,
  });

  static const allOrientations = [
    DeviceOrientation.portraitUp,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ];
  static const landscapeOnly = [
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ];
  static const appDefault = [DeviceOrientation.portraitUp];

  final Widget child;
  final List<DeviceOrientation> orientations;

  /// Controller gần nhất; null khi không nằm trong scope.
  static OrientationScopeController? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_OrientationScopeInherited>()
      ?.notifier;

  /// Như [maybeOf] nhưng không đăng ký rebuild — dùng trong callback.
  static OrientationScopeController? read(BuildContext context) => context
      .getInheritedWidgetOfExactType<_OrientationScopeInherited>()
      ?.notifier;

  @override
  State<OrientationScope> createState() => _OrientationScopeState();
}

class _OrientationScopeState extends State<OrientationScope> {
  final _controller = OrientationScopeController();
  late final AppLifecycleListener _lifecycle;
  ModalRoute<Object?>? _route;
  bool _visible = true;
  List<DeviceOrientation>? _appliedOrientations;
  bool _immersive = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_sync);
    _lifecycle = AppLifecycleListener(onResume: _onResume);
    _sync();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route == _route) return;
    _detach();
    _route = route;
    route?.animation?.addStatusListener(_onOwnRoute);
    route?.secondaryAnimation?.addStatusListener(_onCovered);
  }

  // Route đang pop → trả dọc ngay, không chờ dispose
  void _onOwnRoute(AnimationStatus status) {
    if (status == AnimationStatus.reverse ||
        status == AnimationStatus.dismissed) {
      _setVisible(false);
    }
  }

  // Màn khác push lên trên → dọc; màn đó pop → khôi phục
  void _onCovered(AnimationStatus status) {
    switch (status) {
      case AnimationStatus.forward:
      case AnimationStatus.completed:
        _setVisible(false);
      case AnimationStatus.dismissed:
        if (_route?.isCurrent ?? true) _setVisible(true);
      case AnimationStatus.reverse:
        break;
    }
  }

  void _setVisible(bool visible) {
    _visible = visible;
    _sync();
  }

  void _sync() {
    final fullscreen = _visible && _controller.isFullscreen;
    final orientations = !_visible
        ? OrientationScope.appDefault
        : fullscreen
        ? OrientationScope.landscapeOnly
        : widget.orientations;
    if (!listEquals(orientations, _appliedOrientations)) {
      _appliedOrientations = orientations;
      SystemChrome.setPreferredOrientations(orientations);
    }
    if (fullscreen != _immersive) {
      _immersive = fullscreen;
      _applyUiMode(fullscreen);
    }
  }

  // Thoát: trả về mặc định của app (manual + đủ status/navigation bar) thay vì
  // edgeToEdge — app chưa bao giờ bật edgeToEdge, bật nó sẽ đổi layout toàn app
  static void _applyUiMode(bool immersive) {
    if (immersive) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    } else {
      SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.manual,
        overlays: SystemUiOverlay.values,
      );
    }
  }

  // App quay lại foreground: hệ điều hành có thể đã hiện lại thanh hệ thống
  void _onResume() {
    if (_immersive) _applyUiMode(true);
  }

  void _detach() {
    _route?.animation?.removeStatusListener(_onOwnRoute);
    _route?.secondaryAnimation?.removeStatusListener(_onCovered);
  }

  @override
  void deactivate() {
    _setVisible(false);
    super.deactivate();
  }

  @override
  void activate() {
    super.activate();
    if (_route?.isCurrent ?? true) _setVisible(true);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _detach();
    _setVisible(false);
    _controller
      ..removeListener(_sync)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _OrientationScopeInherited(notifier: _controller, child: widget.child);
}

class _OrientationScopeInherited
    extends InheritedNotifier<OrientationScopeController> {
  const _OrientationScopeInherited({
    required super.notifier,
    required super.child,
  });
}
