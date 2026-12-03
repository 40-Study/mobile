import 'package:flutter/material.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/student/presentation/learning/lesson_detail/widgets/lesson_article_view.dart';
import 'package:study/features/student/presentation/learning/widgets/lesson_video_player.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Xem thử bài `is_preview` cho người chưa ghi danh: chỉ phát nội dung từ
/// GET /courses/:id, không gọi API tiến độ.
class LessonTrialScreen extends StatelessWidget {
  const LessonTrialScreen({super.key, required this.lesson});

  final LessonModel lesson;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final contents = [...?lesson.contents]
      ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
    final video = contents
        .where((c) => c.type == 'video')
        .map((c) => c.videoHlsUrl ?? c.videoUrl)
        .whereType<String>()
        .firstOrNull;
    final articles = contents
        .where((c) => c.type == 'article')
        .map((c) => c.articleBody)
        .whereType<String>()
        .where((b) => b.trim().isNotEmpty)
        .toList();
    final empty = video == null && articles.isEmpty;
    return Scaffold(
      appBar: AppBar(title: Text(lesson.title)),
      body: ListView(
        children: [
          if (video != null)
            AspectRatio(
              aspectRatio: 16 / 9,
              // Không truyền callback tiến độ → không lưu gì lên server
              child: LessonVideoPlayer(videoUrl: video),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.visibility_outlined,
                  size: AppIconSize.sm,
                  color: cs.primary,
                ),
                AppSpacing.hGap8,
                Expanded(
                  child: Text(
                    l10n.studentLessonPreviewNote,
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),
          if (empty)
            AppStateView(
              icon: Icons.hourglass_empty_rounded,
              title: l10n.studentLessonPreviewEmpty,
            ),
          for (final body in articles)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              child: LessonArticleView(body: body),
            ),
        ],
      ),
    );
  }
}
