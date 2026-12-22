import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Dải đo 4 chỉ số học thuật phẳng không viền hộp (Frameless Metric Strip)
/// Ngăn cách bằng Hairline Vertical Divider mỏng, loại bỏ hoàn toàn Card lơ lửng
class FramelessMetricStrip extends StatelessWidget {
  const FramelessMetricStrip({
    super.key,
    required this.correctCount,
    required this.totalCount,
    required this.timeSpentSeconds,
    this.totalDurationMinutes = 10,
    this.xpReward = 50,
    this.streakDays = 5,
  });

  final int correctCount;
  final int totalCount;
  final int timeSpentSeconds;
  final int totalDurationMinutes;
  final int xpReward;
  final int streakDays;

  String _formatTime(int seconds) {
    if (seconds <= 0) return '--:--';
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  String _calculatePace(AppLocalizations l10n, int seconds, int questions) {
    if (seconds <= 0 || questions <= 0) return l10n.studentQuizPaceDefault;
    final pace = (seconds / questions).round();
    return l10n.studentQuizPacePerQuestion(pace);
  }

  String _paceEvaluation(AppLocalizations l10n, int seconds, int questions) {
    if (seconds <= 0 || questions <= 0) return l10n.studentQuizPaceOk;
    final pace = (seconds / questions).round();
    if (pace < 15) return l10n.studentQuizPaceFast;
    if (pace <= 45) return l10n.studentQuizPaceStandard;
    return l10n.studentQuizPaceCareful;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    final timeStr = _formatTime(timeSpentSeconds);
    final l10n = AppLocalizations.of(context)!;
    final paceStr = _calculatePace(l10n, timeSpentSeconds, totalCount);
    final paceEval = _paceEvaluation(l10n, timeSpentSeconds, totalCount);

    final percent = totalCount > 0
        ? (correctCount / totalCount * 100).round()
        : 0;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: Border.symmetric(
          horizontal: BorderSide(
            color: cs.slate200.withValues(alpha: 0.8),
            width: 0.8,
          ),
        ),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            // 1. Thời gian
            Expanded(
              child: _buildMetricItem(
                tt,
                cs,
                title: l10n.studentQuizMetricTime,
                value: timeStr,
                subtitle: l10n.studentQuizMetricTimeLimit(totalDurationMinutes),
                valueColor: cs.slate900,
              ),
            ),
            _buildDivider(cs),

            // 2. Tốc độ
            Expanded(
              child: _buildMetricItem(
                tt,
                cs,
                title: l10n.studentQuizMetricSpeed,
                value: paceStr,
                subtitle: paceEval,
                subtitleColor: context.learningPalette.success,
                valueColor: cs.slate900,
              ),
            ),
            _buildDivider(cs),

            // 3. Độ chính xác
            Expanded(
              child: _buildMetricItem(
                tt,
                cs,
                title: l10n.studentQuizMetricAccuracy,
                value: '${correctCount.toString().padLeft(2, '0')}/$totalCount',
                subtitle: l10n.studentQuizMetricCorrectPercent(percent),
                valueColor: cs.slate900,
              ),
            ),
            _buildDivider(cs),

            // 4. Phần thưởng
            Expanded(
              child: _buildMetricItem(
                tt,
                cs,
                title: l10n.studentQuizMetricReward,
                value: '+$xpReward XP',
                subtitle: l10n.studentQuizMetricStreak(streakDays),
                valueColor: cs.primary,
                subtitleColor: context.learningPalette.warning,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider(ColorScheme cs) {
    return VerticalDivider(
      width: 1,
      thickness: 0.8,
      color: cs.slate200.withValues(alpha: 0.8),
    );
  }

  Widget _buildMetricItem(
    TextTheme tt,
    ColorScheme cs, {
    required String title,
    required String value,
    required String subtitle,
    Color? valueColor,
    Color? subtitleColor,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: tt.labelSmall?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
            color: cs.slate400,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: tt.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: valueColor ?? cs.slate900,
            letterSpacing: -0.3,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: tt.labelSmall?.copyWith(color: subtitleColor ?? cs.slate500),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
