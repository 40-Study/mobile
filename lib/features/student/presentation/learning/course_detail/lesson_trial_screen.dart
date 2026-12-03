import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/course/repository/course_repository.dart';
import 'package:study/features/student/presentation/learning/course_detail/bloc/lesson_trial_cubit.dart';
import 'package:study/features/student/presentation/learning/lesson_detail/widgets/lesson_article_view.dart';
import 'package:study/features/student/presentation/learning/widgets/lesson_video_player.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';
import 'package:study/utils/network_failure_text.dart';

/// Xem thử bài `is_preview` cho người chưa ghi danh: tải nội dung qua
/// GET /courses/:slug/preview-lessons/:lesson_id/contents, không gọi API tiến độ.
class LessonTrialScreen extends StatelessWidget {
  const LessonTrialScreen({
    super.key,
    required this.lesson,
    this.courseSlug,
    this.repository,
  });

  final LessonModel lesson;

  /// Slug khoá; null thì chỉ dùng nội dung nhúng sẵn trong [lesson]
  final String? courseSlug;

  /// Inject cho test; mặc định lấy từ DI khi có slug
  final CourseRepository? repository;

  @override
  Widget build(BuildContext context) {
    final slug = courseSlug?.trim() ?? '';
    return BlocProvider(
      create: (_) => LessonTrialCubit(
        repository ??
            (slug.isEmpty || !diContainer.isRegistered<CourseRepository>()
                ? null
                : diContainer<CourseRepository>()),
        courseSlug: slug,
        lesson: lesson,
      )..load(),
      child: _LessonTrialView(lesson: lesson),
    );
  }
}

class _LessonTrialView extends StatelessWidget {
  const _LessonTrialView({required this.lesson});

  final LessonModel lesson;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(lesson.title)),
      body: BlocBuilder<LessonTrialCubit, LessonTrialState>(
        builder: (context, state) => switch (state.status) {
          LessonTrialStatus.loading => const Center(
            child: CircularProgressIndicator(),
          ),
          LessonTrialStatus.failure => SingleChildScrollView(
            child: AppStateView(
              icon: Icons.cloud_off_rounded,
              title: _failureText(l10n, state.failure),
              isError: true,
              actionLabel: l10n.tryAgainButton,
              onAction: () => context.read<LessonTrialCubit>().load(),
            ),
          ),
          LessonTrialStatus.success => _content(context, state.contents),
        },
      ),
    );
  }

  static String _failureText(AppLocalizations l10n, Failure? failure) =>
      switch (failure) {
        final NetworkFailure f => networkFailureText(l10n, f),
        _ => l10n.studentLessonPreviewFailed,
      };

  Widget _content(BuildContext context, List<LessonContentModel> raw) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final contents = [...raw]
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
    return ListView(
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
    );
  }
}
