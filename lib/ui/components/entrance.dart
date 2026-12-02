import 'package:flutter/material.dart';

import '../../theme/theme.dart';

/// Hiện lần lượt: trượt lên 10px + hiện dần, lệch theo [index].
/// Chỉ chạy 1 lần khi widget mount; index tối đa 8 để list dài không chờ lâu.
class AppEntrance extends StatefulWidget {
  const AppEntrance({super.key, required this.child, this.index = 0});

  final Widget child;
  final int index;

  @override
  State<AppEntrance> createState() => _AppEntranceState();
}

class _AppEntranceState extends State<AppEntrance>
    with SingleTickerProviderStateMixin {
  // Delay nằm trong Interval, tránh Timer treo trong test
  late final Duration _delay = AppMotion.stagger * widget.index.clamp(0, 8);
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: AppMotion.medium + _delay,
  );
  late final Animation<double> _curved = CurvedAnimation(
    parent: _c,
    curve: Interval(
      _delay.inMilliseconds / _c.duration!.inMilliseconds,
      1,
      curve: AppMotion.standard,
    ),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (AppMotion.reduced(context)) {
      _c.value = 1;
      return;
    }
    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curved = _curved;
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.06),
          end: Offset.zero,
        ).animate(curved),
        child: widget.child,
      ),
    );
  }
}
