import 'package:flutter/material.dart';
import 'package:study/data/daily_goals_storage.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Map category đã lưu (vi cố định) sang nhãn l10n; tên tự nhập giữ nguyên.
String goalCategoryLabel(AppLocalizations l10n, String category) {
  return switch (category) {
    'Học tập' => l10n.studentGoalCategoryStudy,
    'Bài tập' => l10n.studentGoalCategoryExercise,
    'Khóa học' => l10n.studentGoalCategoryCourse,
    'Ôn tập' => l10n.studentGoalCategoryReview,
    'Khác' => l10n.studentGoalCategoryOther,
    _ => category,
  };
}

class GoalTile extends StatelessWidget {
  const GoalTile({
    super.key,
    required this.goal,
    required this.onToggle,
    required this.onDelete,
  });

  final DailyGoalItem goal;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  String _deriveCategory(String title) {
    final lower = title.toLowerCase();
    if (lower.contains('quiz') ||
        lower.contains('bài tập') ||
        lower.contains('kiểm tra')) {
      return 'Bài tập';
    }
    if (lower.contains('ôn') || lower.contains('review')) {
      return 'Ôn tập';
    }
    if (lower.contains('bài') ||
        lower.contains('video') ||
        lower.contains('học')) {
      return 'Khóa học';
    }
    return 'Học tập';
  }

  Color _categoryColor(BuildContext context, String cat) {
    final cs = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    return switch (cat) {
      'Bài tập' => tokens.streak,
      'Ôn tập' => cs.tertiary,
      'Khóa học' => cs.primary,
      'Học tập' => tokens.success,
      // Mục 'Khác' hoặc tên tự nhập
      _ => cs.secondary,
    };
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final tokens = context.tokens;
    final isDone = goal.isCompleted;
    final category = goal.category.trim().isNotEmpty
        ? goal.category
        : _deriveCategory(goal.title);
    final catColor = _categoryColor(context, category);
    final l10n = AppLocalizations.of(context)!;
    final duration = AppMotion.of(context, AppMotion.medium);

    return Dismissible(
      key: Key(goal.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: ColoredBox(
        color: cs.error,
        child: Padding(
          padding: const EdgeInsets.only(right: AppSpacing.lg),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Flexible(
                child: Text(
                  l10n.studentGoalDelete,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tt.titleSmall?.copyWith(color: cs.onError),
                ),
              ),
              AppSpacing.hGap8,
              Icon(Icons.delete_outline_rounded, color: cs.onError),
            ],
          ),
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onToggle,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Row(
                children: [
                  // Ô tròn đánh dấu xong
                  Semantics(
                    checked: isDone,
                    child: AnimatedContainer(
                      duration: duration,
                      curve: AppMotion.standard,
                      width: AppSpacing.xxl + AppSpacing.xs,
                      height: AppSpacing.xxl + AppSpacing.xs,
                      decoration: BoxDecoration(
                        color: isDone
                            ? tokens.successContainer
                            : cs.surfaceContainerHigh,
                        borderRadius: AppRadius.borderMd,
                      ),
                      child: Icon(
                        isDone
                            ? Icons.check_rounded
                            : Icons.track_changes_rounded,
                        size: AppIconSize.md,
                        color: isDone
                            ? tokens.onSuccessContainer
                            : cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                  AppSpacing.hGap12,

                  // Tên mục tiêu + phân loại · trạng thái
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          goal.title,
                          style: tt.titleSmall?.copyWith(
                            decoration: isDone
                                ? TextDecoration.lineThrough
                                : null,
                            decorationColor: cs.onSurfaceVariant,
                            color: isDone ? cs.onSurfaceVariant : cs.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: goalCategoryLabel(l10n, category),
                                style: TextStyle(
                                  color: catColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const TextSpan(text: ' · '),
                              TextSpan(
                                text: isDone
                                    ? l10n.studentGoalStatusDone
                                    : l10n.studentGoalStatusInProgress,
                              ),
                            ],
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: tt.bodySmall?.copyWith(
                            color: isDone
                                ? tokens.success
                                : cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.studentGoalDelete,
                    onPressed: onDelete,
                    color: cs.onSurfaceVariant,
                    icon: const Icon(Icons.close_rounded, size: AppIconSize.md),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
