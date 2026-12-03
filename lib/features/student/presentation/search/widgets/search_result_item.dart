import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_bloc.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_event.dart';
import 'package:study/features/student/bloc/lesson/lesson_bloc.dart';
import 'package:study/features/student/bloc/lesson/lesson_event.dart';
import 'package:study/features/student/bloc/search/search_event.dart';
import 'package:study/features/student/bloc/search/search_state.dart';
import 'package:study/features/student/presentation/learning/course_detail/course_detail_screen.dart';
import 'package:study/features/student/presentation/learning/lesson_detail/lesson_detail_screen.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Một dòng kết quả tìm kiếm (dòng phẳng)
class SearchResultItem extends StatelessWidget {
  const SearchResultItem({super.key, required this.result, this.onOpen});

  final SearchResult result;

  /// Gọi trước khi mở kết quả (lưu từ khoá vào lịch sử)
  final VoidCallback? onOpen;

  void _onTap(BuildContext context) {
    onOpen?.call();
    final lessonId = result.lessonId;
    // Bài học thử / đã ghi danh → mở thẳng bài; còn lại mở chi tiết khoá
    if (result.type != SearchFilter.course &&
        result.canOpenLesson &&
        lessonId != null) {
      final lessonCourseId = result.courseId;
      // Đi qua course detail để bài học có index/total/next đúng
      if (lessonCourseId != null && lessonCourseId.isNotEmpty) {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => BlocProvider(
              create: (_) => diContainer<CourseDetailBloc>()
                ..add(CourseDetailStarted(lessonCourseId, isEnrollment: false)),
              child: CourseDetailScreen(initialLessonId: lessonId),
            ),
          ),
        );
        return;
      }
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => BlocProvider(
            create: (_) =>
                diContainer<LessonBloc>()..add(LessonStarted(lessonId)),
            child: LessonDetailScreen(courseId: result.courseId),
          ),
        ),
      );
      return;
    }
    final courseId = result.courseId ?? result.id;
    if (courseId.isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) =>
              diContainer<CourseDetailBloc>()
                ..add(CourseDetailStarted(courseId, isEnrollment: false)),
          child: const CourseDetailScreen(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final typeColor = _getTypeColor(result.type, cs);
    final hasImage =
        result.imageUrl != null && result.imageUrl!.trim().isNotEmpty;

    return InkWell(
      onTap: () => _onTap(context),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: hasImage
                      ? CachedNetworkImage(
                          imageUrl: result.imageUrl!,
                          fit: BoxFit.cover,
                          memCacheWidth: 120,
                          memCacheHeight: 120,
                          placeholder: (_, _) => _buildFallbackIcon(typeColor),
                          errorWidget: (_, _, _) =>
                              _buildFallbackIcon(typeColor),
                        )
                      : _buildFallbackIcon(typeColor),
                ),
              ),
              AppSpacing.hGap12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      result.title,
                      style: tt.titleSmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    AppSpacing.vGap4,
                    Row(
                      children: [
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: typeColor.withValues(alpha: 0.12),
                            borderRadius: AppRadius.borderFull,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: 2,
                            ),
                            child: Text(
                              _getTypeLabel(context, result.type),
                              style: tt.labelSmall?.copyWith(
                                color: typeColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        AppSpacing.hGap8,
                        Expanded(
                          child: Text(
                            _subtitle(context),
                            style: tt.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }

  // Quiz mở bài học chứa nó (không có màn quiz riêng) → ghi rõ cho người dùng
  String _subtitle(BuildContext context) {
    if (result.type != SearchFilter.quiz) return result.subtitle;
    final l10n = AppLocalizations.of(context)!;
    return result.lessonId != null
        ? l10n.studentSearchQuizInLesson(result.subtitle)
        : l10n.studentSearchInCourse(result.subtitle);
  }

  Widget _buildFallbackIcon(Color typeColor) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: typeColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Icon(_getTypeIcon(result.type), color: typeColor, size: 22),
    );
  }

  IconData _getTypeIcon(SearchFilter type) {
    return switch (type) {
      SearchFilter.all => Icons.search,
      SearchFilter.course => Icons.school_rounded,
      SearchFilter.lesson => Icons.play_circle_rounded,
      SearchFilter.quiz => Icons.quiz_rounded,
    };
  }

  Color _getTypeColor(SearchFilter type, ColorScheme cs) {
    return switch (type) {
      SearchFilter.all => cs.primary,
      SearchFilter.course => cs.primary,
      SearchFilter.lesson => cs.secondary,
      SearchFilter.quiz => cs.tertiary,
    };
  }

  String _getTypeLabel(BuildContext context, SearchFilter type) {
    return switch (type) {
      SearchFilter.all => '',
      SearchFilter.course => AppLocalizations.of(context)!.studentSearchCourse,
      SearchFilter.lesson => AppLocalizations.of(context)!.studentSearchLesson,
      SearchFilter.quiz => AppLocalizations.of(context)!.studentSearchQuiz,
    };
  }
}
