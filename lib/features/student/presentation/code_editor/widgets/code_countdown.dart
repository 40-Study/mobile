import 'dart:async';

import 'package:flutter/material.dart';
import 'package:study/features/student/presentation/code_editor/widgets/code_text.dart';

/// Đồng hồ đếm ngược tới [deadline] (đã quy về giờ máy). Đỏ khi còn < 5 phút.
class CodeCountdown extends StatefulWidget {
  const CodeCountdown({
    super.key,
    required this.deadline,
    this.style,
    this.onExpired,
    this.clock,
  });

  final DateTime deadline;
  final TextStyle? style;
  final VoidCallback? onExpired;
  final DateTime Function()? clock;

  static const warnAt = Duration(minutes: 5);

  @override
  State<CodeCountdown> createState() => _CodeCountdownState();
}

class _CodeCountdownState extends State<CodeCountdown> {
  Timer? _timer;
  bool _fired = false;

  DateTime _now() => (widget.clock ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (!mounted) return;
    final left = widget.deadline.difference(_now());
    if (left <= Duration.zero && !_fired) {
      _fired = true;
      widget.onExpired?.call();
    }
    setState(() {});
  }

  @override
  void didUpdateWidget(CodeCountdown old) {
    super.didUpdateWidget(old);
    if (old.deadline != widget.deadline) _fired = false;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final left = widget.deadline.difference(_now());
    final cs = Theme.of(context).colorScheme;
    final warn = left < CodeCountdown.warnAt;
    final base = widget.style ?? Theme.of(context).textTheme.titleMedium;
    return Text(
      formatCountdown(left),
      key: const Key('code_countdown'),
      style: base?.copyWith(
        fontWeight: FontWeight.w900,
        color: warn ? cs.error : base.color,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}
