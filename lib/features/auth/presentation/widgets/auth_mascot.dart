import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rive/rive.dart';

/// Mood của linh vật Owly, khớp input số `mood` trong `CharacterStateMachine`
/// (file assets/rive/owly.riv, tác giả charmotion, giấy phép CC BY).
abstract final class _OwlMood {
  static const idle = 0.0;
  static const happy = 1.0;
  static const wave = 2.0;
  static const sad = 4.0;
  static const loading = 5.0;
  static const listening = 6.0;
  static const sleeping = 8.0;
}

/// Linh vật cú ở các màn đăng nhập / quên / đặt lại mật khẩu.
///
/// Phản ứng theo thao tác: vẫy tay khi mở màn, lắng nghe khi gõ email,
/// nhắm mắt (ngủ) khi gõ mật khẩu, chờ khi gửi, vui khi thành công,
/// buồn khi thất bại.
class AuthMascot extends StatefulWidget {
  const AuthMascot({
    super.key,
    this.emailFocus,
    this.passwordFocusNodes = const [],
    this.emailController,
    this.size = 300,
  });

  final FocusNode? emailFocus;
  final List<FocusNode> passwordFocusNodes;

  /// Giữ để tương thích API cũ; cú không nhìn theo từng ký tự.
  final TextEditingController? emailController;
  final double size;

  @override
  State<AuthMascot> createState() => AuthMascotState();
}

class AuthMascotState extends State<AuthMascot> {
  static const _riveAsset = 'assets/rive/owly.riv';
  static const _waveDuration = Duration(milliseconds: 2200);
  static const _sadDuration = Duration(milliseconds: 2600);

  Artboard? _artboard;
  StateMachineController? _ctrl;
  SMINumber? _mood;
  bool _riveLoadStarted = false;

  /// Mood tạm thời (vẫy tay, đang tải, vui, buồn) đè lên mood theo focus.
  double? _transient;
  Timer? _transientTimer;

  void setLoading() => _setTransient(_OwlMood.loading);
  void triggerSuccess() => _setTransient(_OwlMood.happy);
  void triggerFail() => _setTransient(_OwlMood.sad, clearAfter: _sadDuration);

  @override
  void initState() {
    super.initState();
    widget.emailFocus?.addListener(_applyMood);
    for (final fn in widget.passwordFocusNodes) {
      fn.addListener(_applyMood);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_riveLoadStarted && !MediaQuery.disableAnimationsOf(context)) {
      _riveLoadStarted = true;
      _loadRive();
    }
  }

  Future<void> _loadRive() async {
    try {
      final file = await RiveFile.asset(_riveAsset);
      final artboard = file.mainArtboard;
      _ctrl = StateMachineController.fromArtboard(
        artboard,
        'CharacterStateMachine',
      );
      if (_ctrl != null) {
        artboard.addController(_ctrl!);
        _mood = _ctrl!.getNumberInput('mood');
      }
      if (!mounted) return;
      setState(() => _artboard = artboard);
      // Chào người dùng khi mở màn
      _setTransient(_OwlMood.wave, clearAfter: _waveDuration);
    } catch (_) {
      // Keep authentication usable when an optional native animation fails.
    }
  }

  void _setTransient(double mood, {Duration? clearAfter}) {
    _transientTimer?.cancel();
    _transient = mood;
    if (clearAfter != null) {
      _transientTimer = Timer(clearAfter, () {
        _transient = null;
        _applyMood();
      });
    }
    _applyMood();
  }

  double get _focusMood {
    if (widget.passwordFocusNodes.any((fn) => fn.hasFocus)) {
      return _OwlMood.sleeping;
    }
    if (widget.emailFocus?.hasFocus ?? false) return _OwlMood.listening;
    return _OwlMood.idle;
  }

  void _applyMood() {
    // Người dùng bắt đầu gõ: dừng vẫy tay để phản ứng theo ô đang focus
    final focusing =
        (widget.emailFocus?.hasFocus ?? false) ||
        widget.passwordFocusNodes.any((fn) => fn.hasFocus);
    if (_transient == _OwlMood.wave && focusing) {
      _transientTimer?.cancel();
      _transient = null;
    }
    _mood?.value = _transient ?? _focusMood;
  }

  @override
  void dispose() {
    _transientTimer?.cancel();
    widget.emailFocus?.removeListener(_applyMood);
    for (final fn in widget.passwordFocusNodes) {
      fn.removeListener(_applyMood);
    }
    _ctrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final height = widget.size * 0.8;
    if (_artboard == null) return SizedBox(height: height);

    return RepaintBoundary(
      child: SizedBox(
        height: height,
        width: widget.size,
        child: Rive(artboard: _artboard!, fit: BoxFit.contain),
      ),
    );
  }
}
