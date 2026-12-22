import 'dart:async';
import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Quiz Header tinh giản, Monospace Timer Capsule & Hairline Progress Bar
class QuizHeader extends StatefulWidget {
  const QuizHeader({
    super.key,
    required this.title,
    required this.duration,
    required this.totalQuestions,
    required this.onTimeUp,
    this.currentIndex = 0,
    this.answeredCount = 0,
    this.onOpenPalette,
    this.elapsedSeconds = 0,
  });

  final String title;
  final int duration;
  final int totalQuestions;
  final VoidCallback onTimeUp;
  final int currentIndex;
  final int answeredCount;
  final VoidCallback? onOpenPalette;

  /// Làm tiếp lượt dở → chỉ đếm phần thời gian còn lại
  final int elapsedSeconds;

  @override
  State<QuizHeader> createState() => _QuizHeaderState();
}

class _QuizHeaderState extends State<QuizHeader> {
  late int _remainingSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    final remaining = widget.duration * 60 - widget.elapsedSeconds;
    _remainingSeconds = remaining < 0 ? 0 : remaining;
    // Quiz không giới hạn (duration 0) → không đếm, không tự nộp
    if (_unlimited) return;
    _startTimer();
  }

  bool get _unlimited => widget.duration <= 0;

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        timer.cancel();
        widget.onTimeUp();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _formattedTime {
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  bool get _isCriticalTime => !_unlimited && _remainingSeconds <= 30;
  bool get _isWarningTime => !_unlimited && _remainingSeconds <= 120;

  Color _timerColor(ColorScheme cs) {
    if (_isCriticalTime) return context.learningPalette.danger;
    if (_isWarningTime) return context.learningPalette.warning;
    return cs.slate700;
  }

  Color _timerBgColor(ColorScheme cs) {
    if (_isCriticalTime) return context.learningPalette.dangerSurface;
    if (_isWarningTime) return context.learningPalette.warningSurfaceSoft;
    return cs.slate100;
  }

  IconData get _timerIcon {
    if (_isCriticalTime) return Icons.alarm_on_rounded;
    if (_isWarningTime) return Icons.hourglass_bottom_rounded;
    if (_unlimited) return Icons.all_inclusive_rounded;
    return Icons.timer_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final timerColor = _timerColor(cs);
    final timerBg = _timerBgColor(cs);

    return Container(
      padding: const EdgeInsets.fromLTRB(4, 4, 10, 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              IconButton(
                key: const Key('quiz_close'),
                onPressed: () => _showExitDialog(context),
                icon: const Icon(Icons.close_rounded, size: 22),
                tooltip: AppLocalizations.of(context)!.quizExit,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: tt.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: cs.slate900,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 1),
                    Text(
                      AppLocalizations.of(context)!.studentQuizHeaderProgress(
                        widget.currentIndex + 1,
                        widget.totalQuestions,
                        widget.answeredCount,
                      ),
                      style: tt.labelSmall?.copyWith(
                        color: cs.slate500,
                        fontWeight: FontWeight.w500,
                      ),
                      // Màn hẹp + chữ lớn: không đẩy cao header chiếm chỗ câu hỏi
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              // Monospace Timer Capsule
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: timerBg,
                  borderRadius: BorderRadius.circular(6), // Squircle bo nhẹ 6px
                  border: Border.all(
                    color: timerColor.withValues(alpha: 0.25),
                    width: 0.8,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(_timerIcon, size: 14, color: timerColor),
                    const SizedBox(width: 4),
                    Text(
                      _unlimited
                          ? AppLocalizations.of(context)!.quizNoTimeLimit
                          : _formattedTime,
                      style: tt.labelMedium?.copyWith(
                        color: timerColor,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),

              if (widget.onOpenPalette != null) ...[
                const SizedBox(width: 4),
                IconButton(
                  onPressed: widget.onOpenPalette,
                  icon: const Icon(Icons.grid_view_rounded, size: 19),
                  tooltip: AppLocalizations.of(
                    context,
                  )!.studentQuizQuestionPalette,
                  color: cs.slate600,
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),

          // Hairline Slim Progress Bar (2.5px)
          ClipRRect(
            borderRadius: BorderRadius.circular(1.5),
            child: LinearProgressIndicator(
              value: widget.totalQuestions > 0
                  ? widget.answeredCount / widget.totalQuestions
                  : 0.0,
              minHeight: 2.5,
              backgroundColor: cs.slate200.withValues(alpha: 0.6),
              valueColor: AlwaysStoppedAnimation<Color>(cs.primary),
            ),
          ),
        ],
      ),
    );
  }

  void _showExitDialog(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: context.learningPalette.warning,
            ),
            const SizedBox(width: 8),
            Text(l10n.quizExitTitle, style: tt.titleMedium),
          ],
        ),
        content: Text(
          l10n.quizExitContent,
          style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
        ),
        actions: [
          TextButton(
            key: const Key('quiz_exit_stay'),
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.quizContinue),
          ),
          FilledButton(
            key: const Key('quiz_exit_confirm'),
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pop();
            },
            style: FilledButton.styleFrom(backgroundColor: cs.error),
            child: Text(l10n.quizExit),
          ),
        ],
      ),
    );
  }
}
