import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:study/features/auth/presentation/widgets/auth_animations.dart';
import 'package:study/theme/theme.dart';

/// 6 ô OTP: nảy khi nhập số, viền sáng ô đang focus, ripple khi đủ mã.
class OtpBoxes extends StatefulWidget {
  const OtpBoxes({super.key, required this.onCompleted, this.length = 6});

  final ValueChanged<String> onCompleted;
  final int length;

  @override
  State<OtpBoxes> createState() => OtpBoxesState();
}

class OtpBoxesState extends State<OtpBoxes> with TickerProviderStateMixin {
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;
  late final List<AnimationController> _pulseControllers;
  late final List<Animation<double>> _pulseScales;
  late final List<AnimationController> _glowControllers;
  late final List<Animation<double>> _glowOpacities;

  String get otp => _controllers.map((c) => c.text).join();

  void clear() {
    for (final c in _controllers) {
      c.clear();
    }
    _focusNodes.first.requestFocus();
  }

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(widget.length, (_) => TextEditingController());
    _focusNodes = List.generate(widget.length, (_) => FocusNode());
    // Rebuild để vẽ halo ô đang focus
    for (final f in _focusNodes) {
      f.addListener(_onFocusChange);
    }

    _pulseControllers = List.generate(widget.length, (_) {
      return AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 150),
      );
    });
    _pulseScales = List.generate(widget.length, (i) {
      return TweenSequence<double>([
        TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.12), weight: 1),
        TweenSequenceItem(tween: Tween(begin: 1.12, end: 1.0), weight: 1),
      ]).animate(
        CurvedAnimation(parent: _pulseControllers[i], curve: Curves.easeOut),
      );
    });

    _glowControllers = List.generate(widget.length, (_) {
      return AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 300),
      );
    });
    _glowOpacities = List.generate(widget.length, (i) {
      return TweenSequence<double>([
        TweenSequenceItem(tween: Tween(begin: 0.0, end: 0.2), weight: 1),
        TweenSequenceItem(tween: Tween(begin: 0.2, end: 0.0), weight: 1),
      ]).animate(
        CurvedAnimation(parent: _glowControllers[i], curve: Curves.easeOut),
      );
    });
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f
        ..removeListener(_onFocusChange)
        ..dispose();
    }
    for (final c in _pulseControllers) {
      c.dispose();
    }
    for (final c in _glowControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _onFocusChange() {
    if (mounted) setState(() {});
  }

  void _onChanged(int index, String value) {
    if (value.length == 1) {
      if (!AppMotion.reduced(context)) {
        _pulseControllers[index].forward(from: 0);
      }
      if (index < widget.length - 1) {
        _focusNodes[index + 1].requestFocus();
      }
    }

    if (otp.length == widget.length) {
      _triggerCompletionRipple();
      widget.onCompleted(otp);
    }
  }

  void _triggerCompletionRipple() {
    if (AppMotion.reduced(context)) return;
    for (var i = 0; i < widget.length; i++) {
      Future<void>.delayed(
        Duration(milliseconds: AuthAnimConst.staggerDelay.inMilliseconds * i),
        () {
          if (mounted) _glowControllers[i].forward(from: 0);
        },
      );
    }
  }

  void _onKeyEvent(int index, KeyEvent event) {
    if (event is! KeyDownEvent) return;
    if (event.logicalKey != LogicalKeyboardKey.backspace) return;
    if (_controllers[index].text.isEmpty && index > 0) {
      _controllers[index - 1].clear();
      _focusNodes[index - 1].requestFocus();
    }
  }

  static const double _maxBoxWidth = 52;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    const gap = 8.0;

    return RepaintBoundary(
      // Không dùng LayoutBuilder: SliverFillRemaining cần intrinsic height
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(widget.length, (i) {
          final hasFill = _controllers[i].text.isNotEmpty;
          final focused = _focusNodes[i].hasFocus;

          return Flexible(
            child: Padding(
              padding: EdgeInsets.only(right: i < widget.length - 1 ? gap : 0),
              child: AnimatedBuilder(
                animation: Listenable.merge([
                  _pulseControllers[i],
                  _glowControllers[i],
                ]),
                builder: (context, child) {
                  return Transform.scale(
                    scale: _pulseControllers[i].isAnimating
                        ? _pulseScales[i].value
                        : 1.0,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: AppRadius.borderMd,
                        boxShadow: [
                          // Halo 3px quanh ô đang nhập
                          if (focused)
                            BoxShadow(
                              color: cs.primary.withValues(alpha: 0.25),
                              spreadRadius: 3,
                            ),
                          if (_glowControllers[i].isAnimating)
                            BoxShadow(
                              color: cs.primary.withValues(
                                alpha: _glowOpacities[i].value,
                              ),
                              blurRadius: 12,
                              spreadRadius: 2,
                            ),
                        ],
                      ),
                      child: child,
                    ),
                  );
                },
                child: SizedBox(
                  width: _maxBoxWidth,
                  height: _maxBoxWidth + 8,
                  child: KeyboardListener(
                    focusNode: FocusNode(),
                    onKeyEvent: (e) => _onKeyEvent(i, e),
                    child: AnimatedContainer(
                      duration: AuthAnimConst.focusDuration,
                      child: TextField(
                        key: Key('otp_box_$i'),
                        controller: _controllers[i],
                        focusNode: _focusNodes[i],
                        textAlign: TextAlign.center,
                        textAlignVertical: TextAlignVertical.center,
                        // Fill hết SizedBox để halo khớp viền ô
                        expands: true,
                        maxLines: null,
                        keyboardType: TextInputType.number,
                        maxLength: 1,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(color: cs.onSurface),
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: InputDecoration(
                          counterText: '',
                          contentPadding: EdgeInsets.zero,
                          filled: true,
                          fillColor: cs.surfaceContainerLowest,
                          border: OutlineInputBorder(
                            borderRadius: AppRadius.borderMd,
                            borderSide: BorderSide(
                              color: hasFill ? cs.primary : cs.outline,
                              width: 2,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: AppRadius.borderMd,
                            borderSide: BorderSide(color: cs.primary, width: 2),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: AppRadius.borderMd,
                            borderSide: BorderSide(
                              color: hasFill ? cs.primary : cs.outline,
                              width: 2,
                            ),
                          ),
                        ),
                        onChanged: (v) => _onChanged(i, v),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
