import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/bloc/bookmark/bookmark_bloc.dart';
import 'package:study/features/student/bloc/bookmark/bookmark_event.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_bloc.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_event.dart';
import 'package:study/features/student/data/models/wishlist_item_model.dart';
import 'package:study/features/student/presentation/learning/course_detail/course_detail_screen.dart';
import 'package:study/features/student/presentation/learning/widgets/learning_list_parts.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

class BookmarkItem extends StatelessWidget {
  const BookmarkItem({super.key, required this.item});

  final WishlistItemModel item;

  void _openCourse(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) =>
              diContainer<CourseDetailBloc>()
                ..add(CourseDetailStarted(item.courseId, isEnrollment: false)),
          child: const CourseDetailScreen(),
        ),
      ),
    );
  }

  void _remove(BuildContext context) {
    context.read<BookmarkBloc>().add(BookmarkRemoved(item.courseId));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final subtitle = item.course?.instructorName;
    final l10n = AppLocalizations.of(context)!;
    final title = item.title.isNotEmpty
        ? item.title
        : l10n.studentBookmarkUntitledCourse;

    return Dismissible(
      key: Key('wishlist_${item.courseId}'),
      direction: DismissDirection.endToStart,
      background: ColoredBox(
        color: cs.error,
        child: Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(right: AppSpacing.lg + 4),
            child: Icon(Icons.delete_outline, color: cs.onError),
          ),
        ),
      ),
      onDismissed: (_) => _remove(context),
      child: Material(
        color: context.surfaceBg,
        child: InkWell(
          onTap: () => _openCourse(context),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm + 2,
              AppSpacing.xs,
              AppSpacing.sm + 2,
            ),
            child: Row(
              children: [
                LearningThumb(url: item.course?.thumbnailUrl),
                AppSpacing.hGap12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: tt.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: tt.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  key: Key('wishlist_remove_${item.courseId}'),
                  icon: Icon(Icons.favorite_rounded, color: cs.primary),
                  onPressed: () => _remove(context),
                  tooltip: l10n.studentBookmarkRemoveTooltip,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
