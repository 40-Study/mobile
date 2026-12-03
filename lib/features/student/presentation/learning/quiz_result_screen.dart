import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/features/student/repository/student_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

import 'quiz_screen.dart';
import 'widgets/quiz/minimalist_review_filter_strip.dart'
    show QuizReviewFilterType;
import 'widgets/quiz/question_review_card.dart';

/// Màn kết quả quiz: quầng sáng xanh (đạt) / cam (chưa đạt), vòng điểm,
/// vạch ngưỡng, dải số liệu, trạng thái bài tiếp, lọc Tất cả/Đúng/Sai.
class QuizResultScreen extends StatefulWidget {
  const QuizResultScreen({
    super.key,
    required this.title,
    required this.correct,
    required this.total,
    required this.score,
    this.quizId,
    this.attemptId,
    this.duration,
    this.timeSpentSeconds = 0,
    this.questions = const [],
    this.userAnswers = const {},
    this.reviewItems = const [],
  });

  final String title;
  final int correct;
  final int total;
  final double score;
  final String? quizId;
  final String? attemptId;
  final int? duration;
  final int timeSpentSeconds;
  final List<QuizQuestionModel> questions;
  final Map<int, dynamic> userAnswers;
  final List<QuizReviewItemModel> reviewItems;

  @override
  State<QuizResultScreen> createState() => _QuizResultScreenState();
}

class _QuizResultScreenState extends State<QuizResultScreen> {
  QuizReviewFilterType _selectedFilter = QuizReviewFilterType.total;

  late int _correct;
  late int _total;
  late double _score;
  List<QuizReviewItemModel> _reviewItems = [];
  bool _isLoadingReview = false;
  String? _reviewError;

  bool get _hasReviewItems => _reviewItems.isNotEmpty;

  /// Giáo viên ẩn đáp án: chỉ điểm tổng, không tô đúng/sai
  bool get _answersHidden => _reviewItems.any((e) => e.answersHidden);

  List<QuizReviewItemModel> get _filteredReviewItems {
    return _reviewItems.where((item) {
      return switch (_selectedFilter) {
        QuizReviewFilterType.total => true,
        QuizReviewFilterType.correct => item.isCorrect,
        QuizReviewFilterType.wrong => !item.isCorrect,
      };
    }).toList();
  }

  List<MapEntry<int, QuizQuestionModel>> get _filteredQuestions {
    return widget.questions.asMap().entries.where((entry) {
      final index = entry.key;
      final q = entry.value;
      // null = chưa biết đúng/sai → không xếp vào Đúng hay Sai
      final isCorrect = q.isAnsweredCorrectly(widget.userAnswers[index]);

      return switch (_selectedFilter) {
        QuizReviewFilterType.total => true,
        QuizReviewFilterType.correct => isCorrect == true,
        QuizReviewFilterType.wrong => isCorrect == false,
      };
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _correct = widget.correct;
    _total = widget.total;
    _score = widget.score;

    if (widget.reviewItems.isNotEmpty) {
      _reviewItems = List.from(widget.reviewItems);
    } else if (widget.quizId != null && widget.quizId!.isNotEmpty) {
      _loadReviewDetails();
    }
  }

  Future<void> _loadReviewDetails() async {
    if (!diContainer.isRegistered<StudentRepository>()) {
      return;
    }

    setState(() {
      _isLoadingReview = true;
      _reviewError = null;
    });

    try {
      final repo = diContainer<StudentRepository>();
      final result = await repo.getQuizReviewDetails(
        widget.quizId!,
        attemptId: widget.attemptId,
      );

      if (!mounted) return;

      result.when(
        success: (items) {
          setState(() {
            _reviewItems = items;
            _isLoadingReview = false;
            // Ẩn đáp án: is_correct null → giữ điểm server, không tự tính
            if (items.isNotEmpty && !items.any((e) => e.answersHidden)) {
              _total = items.length;
              _correct = items.where((e) => e.isCorrect).length;
              _score = (_correct / _total) * 100;
            }
          });
        },
        failure: (failure) {
          setState(() {
            _isLoadingReview = false;
            _reviewError =
                failure.message ??
                AppLocalizations.of(context)!.studentQuizResultReviewLoadFailed;
          });
        },
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingReview = false;
        _reviewError = AppLocalizations.of(
          context,
        )!.studentQuizResultReviewError;
      });
    }
  }

  void _shareTranscript(BuildContext context) {
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context)!.studentQuizResultShareSnack,
        ),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  static const double _passing = 70;

  void _retake() {
    if (widget.quizId != null) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => QuizScreen(
            quizId: widget.quizId!,
            title: widget.title,
            duration: widget.duration ?? 10,
          ),
        ),
      );
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context)!;
    final percent = _score.round();
    final passed = percent >= _passing;
    final wrong = _total - _correct;
    final tone = passed ? tokens.success : tokens.streak;

    final hasContent =
        _hasReviewItems ||
        widget.questions.isNotEmpty ||
        _isLoadingReview ||
        _reviewError != null;

    return Scaffold(
      backgroundColor: cs.surface,
      body: Stack(
        children: [
          // Quầng sáng theo kết quả
          Positioned(
            top: -120,
            left: -80,
            right: -80,
            height: 380,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      tone.withValues(alpha: 0.22),
                      tone.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildTopBar(context),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.sm,
                      AppSpacing.lg,
                      AppSpacing.xl,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: ScoreRing(
                            value: _score / 100,
                            size: 150,
                            color: tone,
                            label: (t) => '${(t * 100).round()}%',
                          ),
                        ),
                        AppSpacing.vGap16,
                        _buildVerdict(context, percent, passed, tone),
                        AppSpacing.vGap16,
                        _ThresholdBar(score: _score, passing: _passing),
                        AppSpacing.vGap16,
                        if (_answersHidden) ...[
                          _AnswersHiddenNote(),
                          AppSpacing.vGap16,
                        ],
                        AppStatStrip(
                          stats: [
                            AppStat(
                              value: _formatTime(widget.timeSpentSeconds),
                              label: l10n.studentQuizMetricTime,
                            ),
                            AppStat(
                              value: _pace(l10n),
                              label: l10n.studentQuizMetricSpeed,
                            ),
                            if (!_answersHidden)
                              AppStat(
                                value: '$_correct/$_total',
                                label: l10n.studentQuizMetricAccuracy,
                              ),
                            AppStat(
                              value: '+${passed ? 50 : 20}',
                              label: l10n.studentQuizMetricReward,
                              color: cs.primary,
                            ),
                          ],
                        ),
                        AppSpacing.vGap16,
                        _NextLessonState(passed: passed),
                        if (_total > 0 && !_answersHidden) ...[
                          AppSpacing.vGap16,
                          _buildFilterTabs(context, wrong),
                        ],
                        if (hasContent) ...[
                          if (_isLoadingReview)
                            _buildSkeletonReviewItems()
                          else if (_reviewError != null)
                            _buildReviewError(cs, tt)
                          else if (_answersHidden) ...[
                            AppSpacing.vGap8,
                            for (final item in _reviewItems)
                              _HiddenAnswerRow(item: item),
                          ] else if (_hasReviewItems) ...[
                            if (_filteredReviewItems.isEmpty)
                              _buildEmptyReviewState(cs, tt)
                            else
                              ..._filteredReviewItems.map((item) {
                                return QuestionReviewCard(
                                  index: item.index,
                                  reviewItem: item,
                                );
                              }),
                          ] else ...[
                            if (_filteredQuestions.isEmpty)
                              _buildEmptyReviewState(cs, tt)
                            else
                              ..._filteredQuestions.map((entry) {
                                // Truyền đủ tập đáp án cho câu nhiều lựa chọn
                                return QuestionReviewCard(
                                  index: entry.key + 1,
                                  question: entry.value,
                                  userAnswer: widget.userAnswers[entry.key],
                                );
                              }),
                          ],
                        ],
                      ],
                    ),
                  ),
                ),
                _buildFooter(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    return SizedBox(
      height: kToolbarHeight,
      child: Row(
        children: [
          const SizedBox(width: AppSpacing.xs),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close_rounded),
            tooltip: l10n.close,
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  l10n.studentQuizResultTitle,
                  style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  widget.title,
                  style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _shareTranscript(context),
            icon: const Icon(Icons.ios_share_rounded),
            tooltip: l10n.studentQuizResultShareTooltip,
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
    );
  }

  Widget _buildVerdict(
    BuildContext context,
    int percent,
    bool passed,
    Color tone,
  ) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context)!;
    final (String title, String desc) = switch (percent) {
      100 => (
        l10n.studentQuizFeedbackPerfectTitle,
        l10n.studentQuizFeedbackPerfectDesc,
      ),
      >= 90 => (
        l10n.studentQuizFeedbackExcellentTitle,
        l10n.studentQuizFeedbackExcellentDesc,
      ),
      >= 70 => (
        l10n.studentQuizFeedbackPassedTitle,
        l10n.studentQuizFeedbackPassedDesc,
      ),
      >= 50 => (
        l10n.studentQuizFeedbackAlmostTitle,
        l10n.studentQuizFeedbackAlmostDesc,
      ),
      _ => (
        l10n.studentQuizFeedbackFailedTitle,
        l10n.studentQuizFeedbackFailedDesc,
      ),
    };

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: passed ? tokens.successContainer : tokens.streakContainer,
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
          child: Text(
            passed
                ? l10n.studentQuizStatusPassed
                : l10n.studentQuizStatusFailed,
            style: tt.labelLarge?.copyWith(
              color: passed ? tokens.onSuccessContainer : tone,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        AppSpacing.vGap8,
        Text(
          title,
          style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
          textAlign: TextAlign.center,
        ),
        AppSpacing.vGap4,
        Text(
          desc,
          style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildFilterTabs(BuildContext context, int wrong) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: cs.outlineVariant)),
      ),
      child: Row(
        children: [
          _FilterTab(
            label: l10n.studentQuizFilterTotal,
            count: _total,
            selected: _selectedFilter == QuizReviewFilterType.total,
            color: cs.primary,
            onTap: () =>
                setState(() => _selectedFilter = QuizReviewFilterType.total),
          ),
          _FilterTab(
            label: l10n.studentQuizFilterCorrect,
            count: _correct,
            selected: _selectedFilter == QuizReviewFilterType.correct,
            color: context.tokens.success,
            onTap: () =>
                setState(() => _selectedFilter = QuizReviewFilterType.correct),
          ),
          _FilterTab(
            label: l10n.studentQuizFilterWrong,
            count: wrong,
            selected: _selectedFilter == QuizReviewFilterType.wrong,
            color: cs.error,
            onTap: () =>
                setState(() => _selectedFilter = QuizReviewFilterType.wrong),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(top: BorderSide(color: cs.outlineVariant)),
      ),
      child: Row(
        children: [
          Expanded(
            child: AppButton(
              label: l10n.studentQuizResultRetake,
              icon: Icons.replay_rounded,
              variant: AppButtonVariant.secondary,
              onPressed: _retake,
            ),
          ),
          AppSpacing.hGap12,
          Expanded(
            child: AppButton(
              key: const Key('quiz_result_back_to_lesson'),
              label: l10n.studentQuizResultBackToLesson,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(int seconds) {
    if (seconds <= 0) return '--:--';
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  String _pace(AppLocalizations l10n) {
    final seconds = widget.timeSpentSeconds;
    if (seconds <= 0 || _total <= 0) return l10n.studentQuizPaceDefault;
    return l10n.studentQuizPacePerQuestion((seconds / _total).round());
  }

  Widget _buildSkeletonReviewItems() {
    return Column(
      children: List.generate(
        3,
        (_) => const Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppSkeleton(width: 80, height: 14),
              AppSpacing.vGap8,
              AppSkeleton(),
              AppSpacing.vGap12,
              AppSkeleton(height: 44, radius: AppRadius.md),
            ],
          ),
        ),
      ),
    );
  }

  // Không in message kỹ thuật từ server, chỉ báo chung + thử lại
  Widget _buildReviewError(ColorScheme cs, TextTheme tt) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      child: Row(
        children: [
          Icon(Icons.cloud_off_rounded, color: cs.error),
          AppSpacing.hGap12,
          Expanded(
            child: Text(
              AppLocalizations.of(context)!.studentQuizResultReviewLoadFailed,
              style: tt.bodyMedium?.copyWith(color: cs.onSurface),
            ),
          ),
          TextButton(
            onPressed: _loadReviewDetails,
            child: Text(AppLocalizations.of(context)!.tryAgainButton),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyReviewState(ColorScheme cs, TextTheme tt) {
    final l10n = AppLocalizations.of(context)!;
    final (String label, IconData icon) = switch (_selectedFilter) {
      QuizReviewFilterType.correct => (
        l10n.studentQuizResultEmptyCorrect,
        Icons.cancel_outlined,
      ),
      QuizReviewFilterType.wrong => (
        l10n.studentQuizResultEmptyWrong,
        Icons.check_circle_outline_rounded,
      ),
      QuizReviewFilterType.total => (
        l10n.studentQuizResultEmptyAll,
        Icons.quiz_outlined,
      ),
    };

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: Column(
        children: [
          Icon(icon, size: 36, color: cs.onSurfaceVariant),
          AppSpacing.vGap8,
          Text(
            label,
            style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Vạch ngưỡng đạt: thanh điểm + vạch mốc tại ngưỡng.
class _ThresholdBar extends StatelessWidget {
  const _ThresholdBar({required this.score, required this.passing});

  final double score;
  final double passing;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context)!;
    final percent = score.clamp(0.0, 100.0);
    final diff = percent - passing;
    final above = diff >= 0;
    final tone = above ? tokens.success : tokens.streak;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, c) => SizedBox(
            height: 18,
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                AppProgressBar(value: percent / 100, color: tone, height: 10),
                Positioned(
                  left: (c.maxWidth * passing / 100) - 1.5,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: 3,
                    decoration: BoxDecoration(
                      color: cs.onSurface,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        AppSpacing.vGap4,
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: AppSpacing.sm,
          children: [
            Text(
              l10n.studentQuizBenchmarkLabel(passing.round()),
              style: tt.labelMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
            Text(
              above
                  ? l10n.studentQuizBenchmarkAbove(diff.round())
                  : l10n.studentQuizBenchmarkBelow(diff.abs().round()),
              style: tt.labelMedium?.copyWith(
                color: tone,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Trạng thái bài tiếp: mở khoá (đạt) hoặc đang khoá (chưa đạt).
class _NextLessonState extends StatelessWidget {
  const _NextLessonState({required this.passed});

  final bool passed;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context)!;
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: passed ? tokens.successContainer : tokens.streakContainer,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Icon(
            passed ? Icons.lock_open_rounded : Icons.lock_rounded,
            size: 20,
            color: passed ? tokens.success : tokens.streak,
          ),
        ),
        AppSpacing.hGap12,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                passed
                    ? l10n.studentQuizNextUnlocked
                    : l10n.studentQuizNextLocked,
                style: tt.labelMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              Text(
                passed
                    ? l10n.studentQuizNextUnlockedDesc
                    // Số lượt còn lại: giữ giá trị cũ (chưa có từ server)
                    : l10n.studentQuizNextLockedDesc(2),
                style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FilterTab extends StatelessWidget {
  const _FilterTab({
    required this.label,
    required this.count,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final ink = selected ? color : cs.onSurfaceVariant;
    return Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: selected ? color : Colors.transparent,
                  width: 3,
                ),
              ),
            ),
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4,
              children: [
                Text(
                  label,
                  style: tt.labelLarge?.copyWith(
                    color: ink,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
                Text(
                  '$count',
                  style: tt.labelMedium?.copyWith(
                    color: ink,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ghi chú "Giáo viên đã ẩn đáp án" (dòng phẳng, không card).
class _AnswersHiddenNote extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    return MergeSemantics(
      child: Row(
        key: const Key('quiz_result_answers_hidden'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.visibility_off_outlined, color: cs.onSurfaceVariant),
          AppSpacing.hGap12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.quizAnswersHiddenTitle,
                  style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(
                  l10n.quizAnswersHiddenBody,
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Một câu khi đáp án bị ẩn: số thứ tự, đề, "Đã trả lời"/"Bỏ qua" màu trung tính.
class _HiddenAnswerRow extends StatelessWidget {
  const _HiddenAnswerRow({required this.item});

  final QuizReviewItemModel item;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        AppListRow(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          leading: SizedBox(
            width: 28,
            child: Text(
              '${item.index}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: cs.onSurfaceVariant,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          title: item.questionText,
          subtitle: item.isSkipped
              ? l10n.quizReviewSkipped
              : l10n.quizReviewAnswered,
        ),
        Divider(height: 1, color: cs.outlineVariant),
      ],
    );
  }
}
