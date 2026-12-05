import 'package:flutter/material.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/student/presentation/code_editor/open_code_editor.dart';
import 'package:study/features/student/presentation/learning/lesson_detail/widgets/lesson_article_view.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Item hiển thị 1 content trong lesson (video, article, etc.)
class LessonContentItem extends StatelessWidget {
  const LessonContentItem({
    super.key,
    required this.index,
    required this.content,
    this.isCompleted = false,
    this.lessonId,
  });

  final int index;

  /// Có → bài tập code (`exercise`) hiện nút "Làm bài" mở editor.
  final String? lessonId;
  final LessonContentModel content;

  /// Chỉ true khi cả bài đã hoàn thành — API chưa có tiến độ từng content.
  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final typeLabel = lessonContentTypeLabel(l10n, content.type);
    // Duration = 0 nghĩa là chưa có dữ liệu → ẩn
    final meta = content.duration > 0
        ? '$typeLabel • ${formatContentDuration(content.duration)}'
        : typeLabel;
    final articleBody = content.type == 'article' ? content.articleBody : null;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StatusIcon(isCompleted: isCompleted),
          AppSpacing.hGap12,
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: cs.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: Border.all(
                  color: cs.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(AppRadius.xs),
                        ),
                        child: Icon(
                          _typeIcon(content.type),
                          size: 18,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      AppSpacing.hGap12,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${index + 1}. ${content.title}',
                              style: tt.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              meta,
                              style: tt.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isCompleted) ...[
                        AppSpacing.hGap4,
                        Text(
                          l10n.studentLessonContentViewed,
                          style: tt.labelSmall?.copyWith(color: cs.primary),
                        ),
                      ],
                    ],
                  ),
                  if (_exerciseLesson case final lesson?) ...[
                    AppSpacing.vGap8,
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: FilledButton.tonalIcon(
                        key: Key('lesson_code_exercise_${content.id}'),
                        onPressed: () => openLessonCodeExercise(
                          context,
                          lessonId: lesson,
                          exerciseId: content.exerciseId!,
                          title: content.title,
                          contentId: content.id,
                        ),
                        icon: const Icon(Icons.code_rounded, size: 18),
                        label: Text(l10n.studentCodeStartWork),
                      ),
                    ),
                  ],
                  if (articleBody != null && articleBody.trim().isNotEmpty) ...[
                    AppSpacing.vGap12,
                    LessonArticleView(body: articleBody),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Lesson id cho bài tập code; null khi không phải exercise
  String? get _exerciseLesson {
    final id = content.exerciseId;
    if (content.type != 'exercise' || id == null || id.isEmpty) return null;
    final lesson = lessonId ?? content.lessonId;
    return lesson == null || lesson.isEmpty ? null : lesson;
  }

  IconData _typeIcon(String type) => switch (type) {
    'video' => Icons.play_circle_outline_rounded,
    'article' => Icons.description_outlined,
    'exercise' => Icons.edit_note_rounded,
    'quiz' => Icons.help_outline_rounded,
    'livestream' => Icons.live_tv_rounded,
    _ => Icons.article_outlined,
  };
}

/// Nhãn loại content theo l10n.
String lessonContentTypeLabel(AppLocalizations l10n, String type) =>
    switch (type) {
      'video' => l10n.studentLessonContentTypeVideo,
      'article' => l10n.studentLessonContentTypeArticle,
      'exercise' => l10n.studentLessonContentTypeExercise,
      'quiz' => l10n.studentLessonContentTypeQuiz,
      'livestream' => l10n.studentLessonContentTypeLivestream,
      _ => l10n.studentLessonContentTypeOther,
    };

/// Format giây → m:ss (hoặc h:mm:ss).
String formatContentDuration(int seconds) {
  final h = seconds ~/ 3600;
  final m = (seconds % 3600) ~/ 60;
  final s = (seconds % 60).toString().padLeft(2, '0');
  if (h > 0) return '$h:${m.toString().padLeft(2, '0')}:$s';
  return '$m:$s';
}

/// Icon trạng thái content: đã xong hoặc trung tính.
class StatusIcon extends StatelessWidget {
  const StatusIcon({super.key, required this.isCompleted});

  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    if (isCompleted) {
      return Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(color: cs.primary, shape: BoxShape.circle),
        child: Icon(Icons.check_rounded, size: 14, color: cs.onPrimary),
      );
    }

    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: cs.surface,
        shape: BoxShape.circle,
        border: Border.all(color: cs.outlineVariant),
      ),
    );
  }
}
