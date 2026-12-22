import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/course/data/models/review_model.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_state.dart';
import 'package:study/features/student/bloc/course_reviews/course_reviews_cubit.dart';
import 'package:study/features/student/presentation/report/report_sheet.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/utils/network_failure_text.dart';

const _maxCommentLength = 2000;

String courseReviewFailureText(AppLocalizations l10n, Failure failure) {
  return switch (failure) {
    NetworkFailure() => networkFailureText(l10n, failure),
    UnauthorizedFailure() => l10n.studentSessionExpired,
    // 403 phân biệt theo `code`, không đoán theo message
    ServerFailure(code: 'OWN_COURSE') => l10n.studentReviewOwnCourse,
    ServerFailure(code: 'NOT_ENROLLED') => l10n.studentReviewNeedEnrollment,
    ServerFailure(statusCode: 403) => l10n.studentReviewNotEnrolled,
    ServerFailure(statusCode: 409) => l10n.studentReviewAlreadyReviewed,
    ServerFailure(statusCode: 404) => l10n.studentReviewNotFound,
    _ => l10n.studentReviewActionFailed,
  };
}

/// Tab Đánh giá: điểm trung bình, list phân trang, viết/sửa/xoá review của mình.
/// Cần `CourseReviewsCubit` ở context (screen provide theo course).
class CourseReviewsTab extends StatefulWidget {
  const CourseReviewsTab({super.key, required this.state});

  final CourseDetailSuccess state;

  @override
  State<CourseReviewsTab> createState() => _CourseReviewsTabState();
}

class _CourseReviewsTabState extends State<CourseReviewsTab>
    with AutomaticKeepAliveClientMixin {
  bool _editingOwn = false;

  // Giữ draft khi đổi tab
  @override
  bool get wantKeepAlive => true;

  void _onAction(BuildContext context, CourseReviewsState state) {
    final l10n = AppLocalizations.of(context)!;
    final failure = state.actionFailure;
    final action = state.lastAction;
    if (action == null) return;
    if (failure == null && action != CourseReviewsAction.reacted) {
      setState(() => _editingOwn = false);
    }
    final message = failure != null
        ? courseReviewFailureText(l10n, failure)
        : switch (action) {
            CourseReviewsAction.created => l10n.studentReviewCreated,
            CourseReviewsAction.updated => l10n.studentReviewUpdated,
            CourseReviewsAction.deleted => l10n.studentReviewDeleted,
            CourseReviewsAction.reacted => null,
          };
    if (message == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final cubit = context.read<CourseReviewsCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final l10n = AppLocalizations.of(ctx)!;
        return AlertDialog(
          title: Text(l10n.studentReviewDeleteConfirmTitle),
          content: Text(l10n.studentReviewDeleteConfirmMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              key: const Key('course_review_delete_confirm'),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.studentReviewDelete),
            ),
          ],
        );
      },
    );
    if (confirmed == true && !cubit.isClosed) await cubit.deleteOwn();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final auth = context.watch<AuthBloc?>()?.state;
    final isSignedIn = auth is AuthAuthenticated;
    // Khách / phụ huynh không viết review; chỉ học viên đã ghi danh
    final isLearner = isSignedIn && !auth.isParent;
    final canWrite = isLearner && widget.state.isEnrolled;

    return BlocConsumer<CourseReviewsCubit, CourseReviewsState>(
      listenWhen: (prev, curr) => prev.actionSeq != curr.actionSeq,
      listener: _onAction,
      builder: (context, reviews) {
        final l10n = AppLocalizations.of(context)!;
        final own = reviews.ownReview;
        return ListView(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          children: [
            _RatingSummary(course: widget.state, reviews: reviews),
            AppSpacing.vGap16,
            if (canWrite && reviews.status == CourseReviewsStatus.success)
              if (own == null || _editingOwn)
                _ReviewComposer(
                  key: ValueKey('composer-${own?.id}'),
                  initial: _editingOwn ? own : null,
                  isSubmitting: reviews.isSubmitting,
                  onCancel: _editingOwn
                      ? () => setState(() => _editingOwn = false)
                      : null,
                  onSubmit: (rating, comment) => context
                      .read<CourseReviewsCubit>()
                      .submit(rating: rating, comment: comment),
                ),
            if (isLearner &&
                !widget.state.isEnrolled &&
                reviews.status == CourseReviewsStatus.success)
              Text(
                l10n.studentReviewEnrollToWrite,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            AppSpacing.vGap16,
            ..._buildList(context, reviews, canWrite: canWrite),
          ],
        );
      },
    );
  }

  List<Widget> _buildList(
    BuildContext context,
    CourseReviewsState reviews, {
    required bool canWrite,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    switch (reviews.status) {
      case CourseReviewsStatus.initial:
      case CourseReviewsStatus.loading:
        return const [
          Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
        ];
      case CourseReviewsStatus.failure:
        final failure = reviews.failure ?? const UnknownFailure();
        return [
          Center(
            child: Text(
              failure is NetworkFailure || failure is UnauthorizedFailure
                  ? courseReviewFailureText(l10n, failure)
                  : l10n.studentReviewLoadFailed,
              textAlign: TextAlign.center,
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
          Center(
            child: TextButton.icon(
              key: const Key('course_reviews_retry'),
              onPressed: () => context.read<CourseReviewsCubit>().load(),
              icon: const Icon(Icons.refresh),
              label: Text(l10n.tryAgainButton),
            ),
          ),
        ];
      case CourseReviewsStatus.success:
        final own = reviews.ownReview;
        // Review của mình ghim đầu, không phụ thuộc trang đã tải
        final ordered = [
          ?own,
          ...reviews.reviews.where((r) => r.id != own?.id),
        ];
        if (ordered.isEmpty) {
          return [
            Center(
              child: Text(
                l10n.studentReviewEmpty,
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
            ),
          ];
        }
        return [
          for (final review in ordered)
            _ReviewItem(
              key: ValueKey(review.id),
              review: review,
              isOwn: review.id == reviews.ownReviewId,
              canReact: context.read<AuthBloc?>()?.state is AuthAuthenticated,
              isReacting: reviews.reactingIds.contains(review.id),
              isDeleting: reviews.deletingId == review.id,
              onHelpful: () =>
                  context.read<CourseReviewsCubit>().toggleHelpful(review.id),
              onEdit: canWrite && !_editingOwn && !reviews.isSubmitting
                  ? () => setState(() => _editingOwn = true)
                  : null,
              onDelete:
                  canWrite &&
                      reviews.deletingId == null &&
                      !reviews.isSubmitting
                  ? () => _confirmDelete(context)
                  : null,
            ),
          if (reviews.loadMoreFailure case final failure?)
            Center(
              child: Text(
                courseReviewFailureText(l10n, failure),
                style: tt.bodySmall?.copyWith(color: cs.error),
              ),
            ),
          if (reviews.hasMore)
            Center(
              child: reviews.isLoadingMore
                  ? const Padding(
                      padding: EdgeInsets.all(8),
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : TextButton(
                      key: const Key('course_reviews_load_more'),
                      onPressed: () =>
                          context.read<CourseReviewsCubit>().loadMore(),
                      child: Text(l10n.studentReviewLoadMore),
                    ),
            ),
        ];
    }
  }
}

class _RatingSummary extends StatelessWidget {
  const _RatingSummary({required this.course, required this.reviews});

  final CourseDetailSuccess course;
  final CourseReviewsState reviews;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    // List đã tải là nguồn đúng; chưa có/lỗi thì dùng cột lưu sẵn trên course
    final loaded = reviews.status == CourseReviewsStatus.success;
    final average = loaded
        ? reviews.averageRating
        : course.course?.averageRating ?? 0;
    final total = loaded ? reviews.total : course.course?.totalRatings ?? 0;
    if (total <= 0) return const SizedBox.shrink();
    return Row(
      children: [
        Text(
          average.toStringAsFixed(1),
          style: tt.displaySmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        AppSpacing.hGap16,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // scaleDown khi số điểm to (text scale lớn) chiếm hết chỗ
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: _Stars(value: average.round(), size: 20),
              ),
              AppSpacing.vGap4,
              Text(
                l10n.studentReviewCount(total),
                style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Stars extends StatelessWidget {
  const _Stars({required this.value, this.size = 16});

  final int value;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppLocalizations.of(context)!.studentReviewStarLabel(value),
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 1; i <= 5; i++)
              Icon(
                i <= value ? Icons.star_rounded : Icons.star_outline_rounded,
                color: context.learningPalette.goldAccent,
                size: size,
              ),
          ],
        ),
      ),
    );
  }
}

class _ReviewComposer extends StatefulWidget {
  const _ReviewComposer({
    super.key,
    required this.isSubmitting,
    required this.onSubmit,
    this.initial,
    this.onCancel,
  });

  final ReviewModel? initial;
  final bool isSubmitting;
  final void Function(int rating, String comment) onSubmit;
  final VoidCallback? onCancel;

  @override
  State<_ReviewComposer> createState() => _ReviewComposerState();
}

class _ReviewComposerState extends State<_ReviewComposer> {
  late int _rating = widget.initial?.rating ?? 0;
  late final TextEditingController _comment = TextEditingController(
    text: widget.initial?.comment ?? '',
  );

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final isEdit = widget.initial != null;
    final enabled = !widget.isSubmitting;

    return BlocListener<CourseReviewsCubit, CourseReviewsState>(
      // Tạo thành công thì reset form; lỗi thì giữ draft
      listenWhen: (prev, curr) =>
          prev.actionSeq != curr.actionSeq &&
          curr.lastAction == CourseReviewsAction.created &&
          curr.actionFailure == null,
      listener: (_, _) => setState(() {
        _rating = 0;
        _comment.clear();
      }),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          border: Border.all(color: cs.outlineVariant),
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isEdit
                  ? l10n.studentReviewEditTitle
                  : l10n.studentReviewWriteTitle,
              style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            AppSpacing.vGap8,
            Row(
              children: [
                for (var star = 1; star <= 5; star++)
                  IconButton(
                    key: Key('course_review_star_$star'),
                    tooltip: l10n.studentReviewStarLabel(star),
                    onPressed: enabled
                        ? () => setState(() => _rating = star)
                        : null,
                    icon: Icon(
                      star <= _rating
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: context.learningPalette.goldAccent,
                    ),
                  ),
              ],
            ),
            if (_rating == 0)
              Text(
                l10n.studentReviewRatingRequired,
                style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              ),
            AppSpacing.vGap8,
            TextField(
              key: const Key('course_review_comment'),
              controller: _comment,
              enabled: enabled,
              minLines: 2,
              maxLines: 5,
              maxLength: _maxCommentLength,
              decoration: InputDecoration(
                hintText: l10n.studentReviewCommentHint,
                border: const OutlineInputBorder(),
              ),
            ),
            // Wrap để nút xuống dòng khi màn hẹp / text scale lớn
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              children: [
                if (widget.onCancel case final cancel?)
                  TextButton(
                    onPressed: enabled ? cancel : null,
                    child: Text(l10n.studentReviewCancel),
                  ),
                FilledButton(
                  key: const Key('course_review_submit'),
                  onPressed: enabled && _rating > 0
                      ? () => widget.onSubmit(_rating, _comment.text)
                      : null,
                  child: widget.isSubmitting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          isEdit
                              ? l10n.studentReviewUpdate
                              : l10n.studentReviewSubmit,
                        ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewItem extends StatelessWidget {
  const _ReviewItem({
    super.key,
    required this.review,
    required this.isOwn,
    required this.canReact,
    required this.isReacting,
    required this.isDeleting,
    required this.onHelpful,
    this.onEdit,
    this.onDelete,
  });

  final ReviewModel review;
  final bool isOwn;
  final bool canReact;
  final bool isReacting;
  final bool isDeleting;
  final VoidCallback onHelpful;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final name = (review.userName?.trim().isNotEmpty ?? false)
        ? review.userName!.trim()
        : l10n.studentReviewAnonymous;
    final createdAt = review.createdAt;
    final comment = review.comment?.trim() ?? '';
    final helpful = review.userReaction == 'helpful';

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                child: Text(name.characters.first.toUpperCase()),
              ),
              AppSpacing.hGap8,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isOwn ? '$name · ${l10n.studentReviewYourReview}' : name,
                      style: tt.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _Stars(value: review.rating),
                        if (createdAt != null) ...[
                          Text(
                            MaterialLocalizations.of(
                              context,
                            ).formatShortDate(createdAt.toLocal()),
                            style: tt.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              // Báo cáo đánh giá của người khác (cần đăng nhập)
              if (!isOwn && canReact)
                ReportMenuButton(
                  key: Key('course_review_report_${review.id}'),
                  type: ReportTargetType.review,
                  id: review.id,
                  iconSize: 20,
                ),
            ],
          ),
          if (comment.isNotEmpty) ...[
            AppSpacing.vGap8,
            Text(comment, style: tt.bodyMedium),
          ],
          Row(
            children: [
              // Không tự bấm hữu ích cho review của mình
              if (!isOwn)
                Flexible(
                  child: TextButton.icon(
                    key: Key('course_review_helpful_${review.id}'),
                    onPressed: canReact && !isReacting ? onHelpful : null,
                    icon: Icon(
                      helpful
                          ? Icons.thumb_up_alt
                          : Icons.thumb_up_alt_outlined,
                      size: 16,
                    ),
                    label: Text(
                      l10n.studentReviewHelpful(review.helpfulCount),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
              else ...[
                Expanded(
                  child: review.helpfulCount > 0
                      ? Text(
                          l10n.studentReviewHelpful(review.helpfulCount),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: tt.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
                // Wrap để nút sửa/xoá xuống dòng khi màn hẹp
                Flexible(
                  flex: 2,
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    children: [
                      if (onEdit != null)
                        TextButton(
                          key: const Key('course_review_edit'),
                          onPressed: onEdit,
                          child: Text(l10n.studentReviewEdit),
                        ),
                      TextButton(
                        key: const Key('course_review_delete'),
                        onPressed: isDeleting ? null : onDelete,
                        child: isDeleting
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(l10n.studentReviewDelete),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
