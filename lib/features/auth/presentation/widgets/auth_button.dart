import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:study/features/auth/presentation/widgets/auth_animations.dart';
import 'package:study/theme/theme.dart';

/// Primary button có lip: lún khi bấm, loading spinner, success checkmark.
class AuthButton extends StatefulWidget {
  const AuthButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.isLoading = false,
    this.isSuccess = false,
  });

  final VoidCallback? onPressed;
  final String label;
  final bool isLoading;
  final bool isSuccess;

  static const double lip = 4;

  @override
  State<AuthButton> createState() => _AuthButtonState();
}

class _AuthButtonState extends State<AuthButton>
    with SingleTickerProviderStateMixin {
  bool _down = false;
  AnimationController? _successController;
  Animation<double>? _checkProgress;

  @override
  void initState() {
    super.initState();
    _successController = AnimationController(
      vsync: this,
      duration: AuthAnimConst.successDuration,
    );
    _checkProgress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _successController!, curve: Curves.easeOutCubic),
    );
  }

  @override
  void didUpdateWidget(covariant AuthButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSuccess && !oldWidget.isSuccess) {
      _successController!.forward();
    } else if (!widget.isSuccess && oldWidget.isSuccess) {
      _successController!.reset();
    }
  }

  @override
  void dispose() {
    _successController?.dispose();
    super.dispose();
  }

  bool get _tappable =>
      widget.onPressed != null && !widget.isLoading && !widget.isSuccess;

  void _setDown(bool v) {
    if (_down != v && mounted) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final disabled = widget.onPressed == null && !widget.isLoading;
    final bgColor = widget.isSuccess
        ? tokens.success
        : disabled
        ? cs.surfaceContainerHighest
        : cs.primary;
    final fgColor = widget.isSuccess
        ? tokens.onSuccess
        : disabled
        ? cs.onSurfaceVariant
        : cs.onPrimary;
    final lipColor = widget.isSuccess ? tokens.successLip : tokens.primaryLip;
    // Lip chỉ hiện khi bấm được hoặc đang success
    final hasLip = !disabled;
    final pressed = _down && _tappable;
    final radius = BorderRadius.circular(AppRadius.button);

    return RepaintBoundary(
      child: Padding(
        padding: const EdgeInsets.only(bottom: AuthButton.lip),
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: AnimatedContainer(
            duration: AppMotion.of(context, AuthAnimConst.interactiveDuration),
            curve: Curves.easeOut,
            transform: Matrix4.translationValues(
              0,
              pressed ? AuthButton.lip : 0,
              0,
            ),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: radius,
              boxShadow: hasLip && !pressed
                  ? [
                      BoxShadow(
                        color: lipColor,
                        offset: const Offset(0, AuthButton.lip),
                      ),
                    ]
                  : null,
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: radius,
                splashFactory: NoSplash.splashFactory,
                highlightColor: Colors.transparent,
                onTapDown: (_) => _setDown(true),
                onTapUp: (_) => _setDown(false),
                onTapCancel: () => _setDown(false),
                onTap: widget.isLoading || widget.isSuccess
                    ? null
                    : widget.onPressed == null
                    ? null
                    : () {
                        HapticFeedback.lightImpact();
                        widget.onPressed!();
                      },
                child: Center(
                  child: AnimatedSwitcher(
                    duration: AuthAnimConst.focusDuration,
                    switchInCurve: Curves.easeOut,
                    switchOutCurve: Curves.easeIn,
                    child: widget.isSuccess
                        ? AnimatedBuilder(
                            key: const ValueKey('success'),
                            animation: _checkProgress!,
                            builder: (context, _) {
                              return CustomPaint(
                                size: const Size(24, 24),
                                painter: _CheckPainter(
                                  progress: _checkProgress!.value,
                                  color: fgColor,
                                ),
                              );
                            },
                          )
                        : widget.isLoading
                        ? SizedBox(
                            key: const ValueKey('loading'),
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: fgColor,
                            ),
                          )
                        : Padding(
                            key: ValueKey(widget.label),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg,
                            ),
                            child: Text(
                              widget.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(
                                context,
                              ).textTheme.titleMedium?.copyWith(color: fgColor),
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  _CheckPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(size.width * 0.18, size.height * 0.5)
      ..lineTo(size.width * 0.42, size.height * 0.73)
      ..lineTo(size.width * 0.82, size.height * 0.28);

    final metrics = path.computeMetrics().first;
    final drawn = metrics.extractPath(0, metrics.length * progress);
    canvas.drawPath(drawn, paint);
  }

  @override
  bool shouldRepaint(_CheckPainter old) => old.progress != progress;
}
