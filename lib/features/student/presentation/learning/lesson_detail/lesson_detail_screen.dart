import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/presentation/ai/open_ai_assistant.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/course/repository/note_repository.dart';
import 'package:study/features/student/bloc/bookmark/course_wishlist_cubit.dart';
import 'package:study/features/student/bloc/discussions/discussion_list_cubit.dart';
import 'package:study/features/student/bloc/lesson/lesson_bloc.dart';
import 'package:study/features/student/bloc/lesson/lesson_event.dart';
import 'package:study/features/student/bloc/lesson/lesson_state.dart';
import 'package:study/features/student/bloc/lesson_notes/lesson_notes_cubit.dart';
import 'package:study/features/student/data/discussions/discussions_repository.dart';
import 'package:study/features/student/presentation/discussions/lesson_qna_section.dart';
import 'package:study/features/student/presentation/learning/lesson_detail/widgets/widgets.dart';
import 'package:study/features/student/presentation/learning/widgets/learning_failure_message.dart';
import 'package:study/features/student/presentation/learning/widgets/lesson_video_player.dart';
import 'package:study/features/student/presentation/learning/widgets/open_lesson_certificate.dart';
import 'package:study/features/student/repository/student_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

class LessonDetailScreen extends StatefulWidget {
  const LessonDetailScreen({
    super.key,
    this.currentIndex = 0,
    this.totalLessons = 1,
    this.sectionNumber = 1,
    this.lessonInSection = 1,
    this.onNavigate,
    this.courseId,
    this.enrollmentId,
    this.returnCertificateRequest = false,
    this.previousTitle,
  });

  final String? courseId;

  /// Tên bài trước để hiện ở thanh đáy; null thì dùng nhãn chung.
  final String? previousTitle;
  final String? enrollmentId;
  final bool returnCertificateRequest;
  final int currentIndex;
  final int totalLessons;
  final int sectionNumber;
  final int lessonInSection;
  final void Function(int direction)? onNavigate;

  @override
  State<LessonDetailScreen> createState() => _LessonDetailScreenState();
}

class _LessonDetailScreenState extends State<LessonDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _videoWatched = false;
  List<List<int>>? _playedRanges;
  int? _videoDurationSeconds;
  bool _navigateAfterCompletion = false;
  bool _refreshQuizOnReturn = false;

  // Giây video cho mốc ghi chú; player chưa expose position nên còn null
  final ValueNotifier<int?> _videoPosition = ValueNotifier<int?>(null);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _videoPosition.dispose();
    super.dispose();
  }

  void _markComplete(
    BuildContext context,
    String lessonId, {
    List<List<int>>? playedRanges,
    int? durationSeconds,
  }) {
    // Bloc handles repo call, state update triggers dialog via BlocConsumer listener
    context.read<LessonBloc>().add(
      LessonCompleted(
        playedRanges: playedRanges,
        durationSeconds: durationSeconds,
      ),
    );
  }

  void _showCourseCompletedDialog(LessonSuccess state) {
    // Mở từ Course Detail thì chỉ pop(true), course detail tự có enrollment
    final canOpenCertificate =
        widget.returnCertificateRequest ||
        (widget.courseId?.trim().isNotEmpty ?? false) ||
        (widget.enrollmentId?.trim().isNotEmpty ?? false);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(ctx)!.studentLessonCongratsTitle),
        content: Text(
          canOpenCertificate
              ? AppLocalizations.of(
                  ctx,
                )!.studentLessonCourseCompletedWithCertificate
              : AppLocalizations.of(ctx)!.studentLessonCourseCompleted,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppLocalizations.of(ctx)!.studentLessonCloseButton),
          ),
          if (canOpenCertificate)
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx);
                if (widget.returnCertificateRequest) {
                  Navigator.pop(context, true);
                } else {
                  openLessonCertificate(
                    context,
                    state.lesson,
                    courseId: widget.courseId,
                    enrollmentId: widget.enrollmentId,
                  );
                }
              },
              child: Text(AppLocalizations.of(ctx)!.viewCertificateButton),
            ),
        ],
      ),
    );
  }

  void _onQuizFinished() {
    setState(() => _refreshQuizOnReturn = true);
  }

  Future<void> _onNextPressed(
    BuildContext context,
    LessonSuccess state,
    bool hasNext,
  ) async {
    if (state.quizzesUnavailable) {
      _tabController.animateTo(2);
      return;
    }
    if (state.isCompleting) return;
    if (!_videoWatched && state.videoUrl != null) {
      final confirm = await _showSkipVideoDialog();
      if (confirm != true) return;
    }

    final quizzes = state.quizzes;
    if (quizzes.isNotEmpty) {
      if (!context.mounted) return;
      // Chỉ đếm quiz server đã xác nhận đạt, không tin cache
      final latest = context.read<LessonBloc>().state;
      final completed = latest is LessonSuccess
          ? latest.verifiedCompletedQuizCount
          : 0;
      if (completed < quizzes.length) {
        final confirm = await _showSkipQuizDialog(quizzes.length - completed);
        if (confirm != true) return;
      }
    }

    if (!context.mounted) return;
    final latest = context.read<LessonBloc>().state;
    if (latest is! LessonSuccess || latest.lesson.id != state.lesson.id) return;
    if (latest.isCompleted) {
      if (hasNext) widget.onNavigate?.call(1);
      return;
    }
    if (latest.isCompleting || latest.quizzesUnavailable) return;
    _navigateAfterCompletion = hasNext;
    _markComplete(
      context,
      state.lesson.id,
      playedRanges: _playedRanges,
      durationSeconds: _videoDurationSeconds,
    );
  }

  Future<bool?> _showSkipVideoDialog() {
    return showDialog<bool>(
      context: context,
      builder: (ctx) {
        final l10n = AppLocalizations.of(ctx)!;
        return AlertDialog(
          title: Text(l10n.studentLessonVideoUnwatchedTitle),
          content: Text(l10n.studentLessonVideoUnwatchedMessage),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx, false);
                _tabController.animateTo(0);
              },
              child: Text(l10n.studentLessonKeepWatching),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.studentLessonSkip),
            ),
          ],
        );
      },
    );
  }

  Future<bool?> _showSkipQuizDialog(int remaining) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) {
        final l10n = AppLocalizations.of(ctx)!;
        return AlertDialog(
          title: Text(l10n.studentLessonQuizIncompleteTitle),
          content: Text(l10n.studentLessonQuizIncompleteMessage(remaining)),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx, false);
                _tabController.animateTo(2);
              },
              child: Text(l10n.studentLessonDoExercises),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.studentLessonSkip),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCurrent = ModalRoute.isCurrentOf(context) ?? true;
    if (isCurrent && _refreshQuizOnReturn) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted ||
            !_refreshQuizOnReturn ||
            ModalRoute.of(context)?.isCurrent == false) {
          return;
        }
        _refreshQuizOnReturn = false;
        context.read<LessonBloc>().add(
          const LessonQuizProgressRefreshed(completeIfAllPassed: true),
        );
      });
    }
    final auth = context.read<AuthBloc?>();
    final page = Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: BlocConsumer<LessonBloc, LessonState>(
        listenWhen: (prev, curr) =>
            curr is LessonSuccess &&
            ((prev is LessonSuccess &&
                    prev.isCompleting &&
                    !curr.isCompleting) ||
                (curr.courseCompleted &&
                    (prev is! LessonSuccess || !prev.courseCompleted))),
        listener: (context, state) {
          if (state is! LessonSuccess) return;
          final navigate = _navigateAfterCompletion;
          _navigateAfterCompletion = false;
          final error = state.completionError;
          if (error != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(learningFailureMessage(context, error))),
            );
            return;
          }
          if (state.courseCompleted) {
            _showCourseCompletedDialog(state);
          } else if (navigate && state.isCompleted) {
            widget.onNavigate?.call(1);
          } else if (navigate && !state.isCompleted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  AppLocalizations.of(context)!.studentLessonNotCompleted,
                ),
              ),
            );
          }
        },
        builder: (context, state) {
          return switch (state) {
            LessonInitial() || LessonInProgress() => _buildLoading(context),
            LessonFailure(:final failure) => _buildError(
              context,
              learningFailureMessage(context, failure),
            ),
            LessonSuccess() => _buildContent(context, state),
          };
        },
      ),
    );
    if (auth == null) return page;
    return BlocListener<AuthBloc, AuthState>(
      bloc: auth,
      listenWhen: (previous, current) =>
          previous is AuthAuthenticated &&
          (current is! AuthAuthenticated ||
              previous.user.id != current.user.id ||
              previous.activeProfile?.id != current.activeProfile?.id),
      listener: (context, _) {
        _navigateAfterCompletion = false;
        _refreshQuizOnReturn = false;
        context.read<LessonBloc>().add(const LessonSessionChanged());
      },
      child: page,
    );
  }

  Widget _buildLoading(BuildContext context) {
    return SafeArea(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xs),
              child: IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded),
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              ),
            ),
          ),
          const AspectRatio(
            aspectRatio: 16 / 9,
            child: AppSkeleton(height: double.infinity, radius: 0),
          ),
          const Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppSkeleton(width: 220, height: 20),
                AppSpacing.vGap12,
                AppSkeleton(),
                AppSpacing.vGap8,
                AppSkeleton(width: 180),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context, String message) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xs),
            child: IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close_rounded),
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: AppStateView(
                icon: Icons.cloud_off_rounded,
                title: message,
                isError: true,
                actionLabel: AppLocalizations.of(context)!.goBack,
                onAction: () => Navigator.of(context).pop(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Cubit theo lesson + user, lazy nên chỉ gọi API khi mở tab Ghi chú
  Widget _buildNotesTab(BuildContext context, LessonSuccess state) {
    final auth = context.read<AuthBloc?>()?.state;
    final viewerId = auth is AuthAuthenticated ? auth.user.id : '';
    return BlocProvider<LessonNotesCubit>(
      key: ValueKey('notes-${state.lesson.id}-$viewerId'),
      create: (_) =>
          LessonNotesCubit(diContainer<NoteRepository>(), state.lesson.id)
            ..load(),
      child: LessonNotesSection(
        positionSeconds: state.videoUrl != null ? _videoPosition : null,
      ),
    );
  }

  // Hỏi đáp theo lesson + user, lazy như tab Ghi chú
  Widget _buildQnaTab(BuildContext context, LessonSuccess state) {
    final auth = context.read<AuthBloc?>()?.state;
    final viewerId = auth is AuthAuthenticated ? auth.user.id : '';
    return BlocProvider<DiscussionListCubit>(
      key: ValueKey('qna-${state.lesson.id}-$viewerId'),
      create: (_) => DiscussionListCubit(
        diContainer<DiscussionsRepository>(),
        lessonId: state.lesson.id,
      )..load(),
      child: const LessonQnaSection(),
    );
  }

  // Bookmark theo khóa của bài, wishlist gắn với user nên key theo viewer
  Widget? _buildBookmark(BuildContext context, LessonSuccess state) {
    final courseId = widget.courseId?.trim() ?? '';
    if (courseId.isEmpty) return null;
    final viewerId = context.select<AuthBloc?, String>((bloc) {
      final auth = bloc?.state;
      return auth is AuthAuthenticated ? auth.user.id : '';
    });
    return BlocProvider<CourseWishlistCubit>(
      key: ValueKey('bookmark-$courseId-$viewerId'),
      create: (_) => diContainer<CourseWishlistCubit>()..load(),
      child: LessonBookmarkButton(courseId: courseId),
    );
  }

  // Tab bo tròn: icon + chữ trên một hàng, vùng chạm cao 40+
  Widget _pillTab(IconData icon, String label, {Key? key}) {
    return Tab(
      key: key,
      height: 40,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18),
            const SizedBox(width: 6),
            Text(label),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, LessonSuccess state) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final bookmark = _buildBookmark(context, state);

    return Column(
      children: [
        // Thanh trên màn tập trung: ✕ · tên bài · lưu khoá
        SafeArea(
          bottom: false,
          child: SizedBox(
            height: kToolbarHeight,
            child: Row(
              children: [
                const SizedBox(width: AppSpacing.xs),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                ),
                Expanded(
                  child: Text(
                    AppLocalizations.of(context)!.studentW1LessonHeaderTitle(
                      widget.currentIndex + 1,
                      state.lesson.title,
                    ),
                    style: tt.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                // Hỏi AI kèm ngữ cảnh bài đang học
                IconButton(
                  key: const Key('lesson_ask_ai'),
                  onPressed: () => openAiAssistant(
                    context,
                    lessonId: state.lesson.id,
                    lessonTitle: state.lesson.title,
                    lessonContext: state.lesson.description,
                  ),
                  icon: const Icon(Icons.auto_awesome_rounded),
                  tooltip: AppLocalizations.of(context)!.studentAiTitle,
                ),
                // Ghi chú/Hỏi đáp đã có tab riêng nên không cần menu more
                ?bookmark,
                const SizedBox(width: AppSpacing.xs),
              ],
            ),
          ),
        ),

        // Video player
        ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.4,
          ),
          child: LessonVideoPlayer(
            videoUrl: state.videoUrl,
            // Learning session (điểm tập trung phụ huynh xem), lỗi im lặng
            learningLessonId: state.lesson.id,
            resumeFromSeconds: state.lesson.progress?.lastPositionSeconds,
            // Best effort: lỗi lưu vị trí không chặn rời màn
            onExit: (position, duration) {
              if (!diContainer.isRegistered<StudentRepository>()) return;
              unawaited(
                diContainer<StudentRepository>().saveLessonPosition(
                  state.lesson.id,
                  positionSeconds: position,
                  durationSeconds: duration > 0 ? duration : null,
                ),
              );
            },
            // Cập nhật mốc cho ghi chú (ValueNotifier, không rebuild màn)
            onPositionChanged: (seconds) => _videoPosition.value = seconds,
            onProgressThreshold: (ranges, duration) {
              _videoWatched = true;
              _playedRanges = ranges;
              _videoDurationSeconds = duration;
              _markComplete(
                context,
                state.lesson.id,
                playedRanges: ranges,
                durationSeconds: duration,
              );
            },
          ),
        ),

        // Tabs dạng nút bo tròn, cuộn ngang khi hẹp
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: TabBar(
            controller: _tabController,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            labelPadding: const EdgeInsets.symmetric(horizontal: 4),
            dividerColor: Colors.transparent,
            indicatorSize: TabBarIndicatorSize.tab,
            indicator: BoxDecoration(
              color: cs.primary,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
            splashBorderRadius: BorderRadius.circular(AppRadius.full),
            labelColor: cs.onPrimary,
            unselectedLabelColor: cs.onSurfaceVariant,
            labelStyle: tt.labelLarge?.copyWith(fontWeight: FontWeight.w800),
            unselectedLabelStyle: tt.labelLarge,
            tabs: [
              _pillTab(
                Icons.play_circle_outline_rounded,
                AppLocalizations.of(context)!.studentLessonTabContent,
              ),
              _pillTab(
                Icons.description_outlined,
                AppLocalizations.of(context)!.studentLessonTabDocuments,
              ),
              _pillTab(
                Icons.edit_outlined,
                AppLocalizations.of(context)!.studentLessonTabExercises,
                key: const Key('lesson_tab_exercises'),
              ),
              _pillTab(
                Icons.sticky_note_2_outlined,
                AppLocalizations.of(context)!.studentLessonTabNotes,
              ),
              _pillTab(
                Icons.forum_outlined,
                AppLocalizations.of(context)!.studentDiscussionLessonTab,
              ),
            ],
          ),
        ),
        Divider(height: 1, color: cs.outlineVariant),

        // Tab views
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              LessonContentSection(
                state: state,
                sectionNumber: widget.sectionNumber,
                lessonInSection: widget.lessonInSection,
              ),
              LessonDocumentsSection(lessonId: state.lesson.id),
              LessonExerciseSection(
                state: state,
                onQuizComplete: _onQuizFinished,
              ),
              _buildNotesTab(context, state),
              _buildQnaTab(context, state),
            ],
          ),
        ),

        // Bottom bar
        LessonBottomBar(
          currentIndex: widget.currentIndex,
          totalLessons: widget.totalLessons,
          previousTitle: widget.previousTitle,
          onPrevious: () => widget.onNavigate?.call(-1),
          onNext: () => _onNextPressed(
            context,
            state,
            widget.currentIndex < widget.totalLessons - 1,
          ),
        ),
      ],
    );
  }
}
