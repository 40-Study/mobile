import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/bookmark/course_wishlist_cubit.dart';
import 'package:study/features/student/bloc/bookmark/course_wishlist_state.dart';
import 'package:study/features/student/presentation/learning/widgets/learning_failure_message.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Nút lưu khóa học của bài; backend chỉ có wishlist theo khóa, không theo bài.
class LessonBookmarkButton extends StatelessWidget {
  const LessonBookmarkButton({super.key, required this.courseId});

  final String courseId;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<CourseWishlistCubit, CourseWishlistState>(
      // Chỉ báo lỗi toggle của khóa này, lỗi load đã ẩn nút
      listenWhen: (prev, curr) =>
          curr.failure != null &&
          prev.pendingIds.contains(courseId) &&
          !curr.pendingIds.contains(courseId),
      listener: (context, state) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(wishlistFailureMessage(context, state.failure!)),
          ),
        ),
      builder: (context, state) {
        switch (state.status) {
          // Không biết trạng thái lưu thì ẩn, tránh nút bấm không làm gì
          case CourseWishlistStatus.failure:
            return const SizedBox.shrink();
          case CourseWishlistStatus.initial:
          case CourseWishlistStatus.loading:
            return IconButton(
              onPressed: null,
              tooltip: l10n.studentW1LessonBookmarkCourse,
              icon: Icon(Icons.bookmark_outline_rounded, color: cs.slate600),
            );
          case CourseWishlistStatus.success:
            final saved = state.isSaved(courseId);
            final pending = state.pendingIds.contains(courseId);
            return IconButton(
              onPressed: pending
                  ? null
                  : () => context.read<CourseWishlistCubit>().toggle(courseId),
              tooltip: saved
                  ? l10n.studentW1LessonUnbookmarkCourse
                  : l10n.studentW1LessonBookmarkCourse,
              icon: Icon(
                saved ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded,
                color: saved ? cs.primary : cs.slate600,
              ),
            );
        }
      },
    );
  }
}
