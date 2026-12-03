import 'dart:async';

import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Thanh trên màn quiz: ✕ · tiến độ chia đoạn · đồng hồ pill · lưới câu.
class QuizFocusHeader extends StatefulWidget {
  const QuizFocusHeader({
    super.key,
    required this.duration,
    required this.totalQuestions,
    required this.onTimeUp,
    required this.answered,
    this.currentIndex = 0,
    this.onOpenPalette,
    this.elapsedSeconds = 0,
  });

  final int duration;
  final int totalQuestions;
  final VoidCallback onTimeUp;
  final int currentIndex;

  /// Chỉ số các câu đã trả lời (tô đoạn tiến độ)
  final Set<int> answered;
  final VoidCallback? onOpenPalette;

  /// Làm tiếp lượt dở → chỉ đếm phần thời gian còn lại
  final int elapsedSeconds;

  @override
  State<QuizFocusHeader> createState() => _QuizFocusHeaderState();
}

class _QuizFocusHeaderState extends State<QuizFocusHeader> {
  late int _remainingSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    final remaining = widget.duration * 60 - widget.elapsedSeconds;
    _remainingSeconds = remaining < 0 ? 0 : remaining;
    // Quiz không có time_limit → không đếm ngược, không tự nộp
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
    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context)!;
    final critical = !_unlimited && _remainingSeconds <= 30;
    final warning = !_unlimited && _remainingSeconds <= 120;
    final (Color pillFill, Color pillInk) = critical
        ? (cs.errorContainer, cs.onErrorContainer)
        : warning
        ? (tokens.streakContainer, tokens.streak)
        : _unlimited
        ? (cs.surfaceContainerHighest, cs.onSurfaceVariant)
        : (cs.surfaceContainerHighest, cs.onSurface);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xs,
        AppSpacing.xs,
        AppSpacing.xs,
        AppSpacing.xs,
      ),
      child: Row(
        children: [
          IconButton(
            key: const Key('quiz_close'),
            onPressed: () => _showExitDialog(context),
            icon: const Icon(Icons.close_rounded),
            tooltip: l10n.quizExit,
          ),
          Expanded(
            child: _SegmentedProgress(
              total: widget.totalQuestions,
              current: widget.currentIndex,
              answered: widget.answered,
              semanticLabel: l10n.studentQuizQuestionOf(
                widget.currentIndex + 1,
                widget.totalQuestions,
              ),
            ),
          ),
          AppSpacing.hGap8,
          Semantics(
            liveRegion: critical,
            child: AnimatedContainer(
              duration: AppMotion.of(context, AppMotion.medium),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm + 2,
                vertical: AppSpacing.xs + 2,
              ),
              decoration: BoxDecoration(
                color: pillFill,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    critical
                        ? Icons.alarm_rounded
                        : _unlimited
                        ? Icons.all_inclusive_rounded
                        : Icons.timer_outlined,
                    size: 16,
                    color: pillInk,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _unlimited ? l10n.quizNoTimeLimit : _formattedTime,
                    key: const Key('quiz_timer_label'),
                    style: tt.labelLarge?.copyWith(
                      color: pillInk,
                      fontWeight: _unlimited
                          ? FontWeight.w600
                          : FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (widget.onOpenPalette != null)
            IconButton(
              onPressed: widget.onOpenPalette,
              icon: const Icon(Icons.grid_view_rounded),
              tooltip: l10n.studentQuizQuestionPalette,
            ),
        ],
      ),
    );
  }

  void _showExitDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Icon(Icons.logout_rounded, color: context.tokens.streak),
        title: Text(l10n.quizExitTitle),
        content: Text(l10n.quizExitContent),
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
            style: FilledButton.styleFrom(
              backgroundColor: cs.error,
              foregroundColor: cs.onError,
            ),
            child: Text(l10n.quizExit),
          ),
        ],
      ),
    );
  }
}

/// Tiến độ chia đoạn theo số câu; nhiều câu quá thì gộp thành thanh liền.
class _SegmentedProgress extends StatelessWidget {
  const _SegmentedProgress({
    required this.total,
    required this.current,
    required this.answered,
    required this.semanticLabel,
  });

  final int total;
  final int current;
  final Set<int> answered;
  final String semanticLabel;

  static const _maxSegments = 20;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final duration = AppMotion.of(context, AppMotion.medium);

    Widget bar(Color color) => AnimatedContainer(
      duration: duration,
      height: 8,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
    );

    final Widget child;
    if (total <= 0) {
      child = bar(cs.surfaceContainerHighest);
    } else if (total > _maxSegments) {
      child = ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.full),
        child: LinearProgressIndicator(
          value: answered.length / total,
          minHeight: 8,
          backgroundColor: cs.surfaceContainerHighest,
          color: cs.primary,
        ),
      );
    } else {
      child = Row(
        children: [
          for (var i = 0; i < total; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: bar(
                answered.contains(i)
                    ? cs.primary
                    : i == current
                    ? cs.primary.withValues(alpha: 0.4)
                    : cs.surfaceContainerHighest,
              ),
            ),
          ],
        ],
      );
    }
    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(child: child),
    );
  }
}
