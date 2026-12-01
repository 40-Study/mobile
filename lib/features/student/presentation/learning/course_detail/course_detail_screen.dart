import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/course/repository/course_repository.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_bloc.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_event.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_state.dart';
import 'package:study/features/student/bloc/course_intake/course_intake_cubit.dart';
import 'package:study/features/student/bloc/course_intake/course_intake_state.dart';
import 'package:study/features/student/bloc/course_reviews/course_reviews_cubit.dart';
import 'package:study/features/student/bloc/lesson/lesson_bloc.dart';
import 'package:study/features/student/bloc/lesson/lesson_event.dart';
import 'package:study/features/student/presentation/achievement/certificate_detail_screen.dart';
import 'package:study/features/student/presentation/learning/lesson_detail_screen.dart';
import 'package:study/features/student/presentation/learning/widgets/course_detail/course_detail_widgets.dart';
import 'package:study/features/student/presentation/learning/widgets/learning_failure_message.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/routes/router.dart';
import 'package:study/theme/theme.dart';

import 'widgets/widgets.dart';

MaterialPageRoute<void> courseDetailRoute(
  String id, {
  required bool isEnrollment,
  bool openCertificate = false,
}) => MaterialPageRoute<void>(
  builder: (_) => BlocProvider(
    create: (_) =>
        diContainer<CourseDetailBloc>()
          ..add(CourseDetailStarted(id, isEnrollment: isEnrollment)),
    child: CourseDetailScreen(openCertificate: openCertificate),
  ),
);

class CourseDetailScreen extends StatefulWidget {
  const CourseDetailScreen({super.key, this.openCertificate = false});

  final bool openCertificate;

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _certificateRequested = false;
  bool _loginPending = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _navigateToLesson(
    BuildContext context,
    LessonModel lesson,
    List<LessonModel> allLessons,
    List<SectionModel> sections, {
    required String courseId,
    bool previousCompleted = false,
  }) async {
    final index = allLessons.indexWhere((l) => l.id == lesson.id);

    // Check bài trước đã hoàn thành chưa
    if (index > 0 && !previousCompleted) {
      final prevLesson = allLessons[index - 1];
      final prevCompleted = prevLesson.progress?.status == 'completed';
      if (!prevCompleted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.lessonUnlockError),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
    }
    // Find section and lesson index within section
    final sectionIndex = sections.indexWhere(
      (s) => s.lessons?.any((l) => l.id == lesson.id) ?? false,
    );
    final sectionNumber = sectionIndex >= 0 ? sectionIndex + 1 : 1;
    final lessonInSection = sectionIndex >= 0
        ? (sections[sectionIndex].lessons?.indexWhere(
                    (l) => l.id == lesson.id,
                  ) ??
                  0) +
              1
        : 1;

    final requestCert = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => BlocProvider(
          create: (_) =>
              diContainer<LessonBloc>()..add(LessonStarted(lesson.id)),
          child: LessonDetailScreen(
            // Cho nút bookmark khóa ở header bài học
            courseId: courseId,
            currentIndex: index >= 0 ? index : 0,
            totalLessons: allLessons.length,
            sectionNumber: sectionNumber,
            returnCertificateRequest: true,
            lessonInSection: lessonInSection,
            onNavigate: (direction) {
              final newIndex = (index >= 0 ? index : 0) + direction;
              if (newIndex >= 0 && newIndex < allLessons.length) {
                Navigator.of(context).pop();
                _navigateToLesson(
                  context,
                  allLessons[newIndex],
                  allLessons,
                  sections,
                  courseId: courseId,
                  previousCompleted: direction > 0,
                );
              }
            },
          ),
        ),
      ),
    );
    // Refresh enrollment data sau khi quay lại
    if (context.mounted) {
      context.read<CourseDetailBloc>().add(const CourseDetailRefreshed());
      // User bấm "Xem chứng chỉ" ở lesson_detail: xin server rồi listener mới mở
      if (requestCert == true) {
        final state = context.read<CourseDetailBloc>().state;
        if (state is CourseDetailSuccess) {
          _onViewCertificate(context, state);
        }
      }
    }
  }

  // Luôn đi qua bloc để chờ server xác nhận đúng chứng chỉ của khóa
  void _onViewCertificate(BuildContext context, CourseDetailSuccess state) {
    context.read<CourseDetailBloc>().add(
      CourseDetailCertificateRequested(state.enrollment.id),
    );
  }

  void _toggleBookmark(BuildContext context) {
    context.read<CourseDetailBloc>().add(const CourseDetailBookmarkToggled());
  }

  LessonModel? _getNextLesson(CourseDetailSuccess state) {
    for (final section in state.sections) {
      for (final lesson in section.lessons ?? <LessonModel>[]) {
        if (lesson.progress == null || lesson.progress!.status != 'completed') {
          return lesson;
        }
      }
    }
    return null;
  }

  Future<void> _enroll(BuildContext context, CourseDetailSuccess state) async {
    final auth = context.read<AuthBloc?>();
    final session = auth?.state;
    if (session is AuthAuthenticated) {
      if (!session.isParent && session.roleName != null) {
        context.read<CourseDetailBloc>().add(
          const CourseDetailEnrollRequested(),
        );
      }
      return;
    }
    if (session is AuthUnauthenticated && auth != null) {
      await _signInForCourse(context, auth, state.course?.id);
    }
  }

  Future<void> _signInForCourse(
    BuildContext context,
    AuthBloc auth,
    String? courseId,
  ) async {
    if (courseId == null || _loginPending) return;
    final navigator = Navigator.of(context, rootNavigator: true);
    final sourceRoute = ModalRoute.of(context);
    _loginPending = true;
    try {
      await navigator.pushNamed(Routes.login, arguments: courseId);
      if (auth.state is! AuthAuthenticated && sourceRoute?.isCurrent == false) {
        // Login replace route trước khi AuthBloc tải xong profile.
        await auth.stream
            .timeout(const Duration(seconds: 15))
            .firstWhere((state) => state is AuthAuthenticated);
      }
      if (navigator.mounted && auth.state is AuthAuthenticated) {
        await navigator.push(courseDetailRoute(courseId, isEnrollment: false));
      }
    } on TimeoutException {
      return;
    } on StateError {
      return;
    } finally {
      _loginPending = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<CourseDetailBloc, CourseDetailState>(
        listenWhen: (prev, curr) {
          if (curr is! CourseDetailSuccess) return false;
          if (widget.openCertificate && !_certificateRequested) return true;
          if (prev is! CourseDetailSuccess) return false;
          // Chỉ react khi request certificate vừa kết thúc hoặc có enrollError mới
          final certificateSettled =
              prev.certificateStatus == CourseCertificateStatus.inProgress &&
              curr.certificateStatus != CourseCertificateStatus.inProgress;
          return certificateSettled ||
              (prev.enrollError == null && curr.enrollError != null) ||
              (prev.bookmarkError == null && curr.bookmarkError != null);
        },
        listener: (context, state) {
          if (state is! CourseDetailSuccess) return;
          if (widget.openCertificate && !_certificateRequested) {
            _certificateRequested = true;
            _onViewCertificate(context, state);
            return;
          }
          final error = state.enrollError ?? state.bookmarkError;
          final auth = context.read<AuthBloc?>();
          if (state.enrollError is UnauthorizedFailure && auth != null) {
            _signInForCourse(context, auth, state.course?.id);
            return;
          }
          if (error != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(_failureMessage(context, error))),
            );
            return;
          }
          final cert = state.certificate;
          if (state.certificateStatus == CourseCertificateStatus.ready &&
              cert != null) {
            Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => CertificateDetailScreen(certificate: cert),
              ),
            );
            return;
          }
          final message = state.certificateFailure;
          if (message != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  state.certificateStatus == CourseCertificateStatus.notReady
                      ? (message is ServerFailure && message.statusCode == 404
                            ? AppLocalizations.of(
                                context,
                              )!.studentCertificateEnrollmentMissing
                            : AppLocalizations.of(
                                context,
                              )!.studentCertificateNotEligible)
                      : learningFailureMessage(context, message),
                ),
              ),
            );
          }
        },
        builder: (context, state) {
          return switch (state) {
            CourseDetailInitial() || CourseDetailInProgress() => const Center(
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
            CourseDetailFailure(:final failure) => _buildError(
              context,
              learningFailureMessage(context, failure),
            ),
            CourseDetailSuccess() => _buildContent(context, state),
          };
        },
      ),
    );
  }

  Widget _buildError(BuildContext context, String message) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return SafeArea(
      child: Center(
        child: Padding(
          padding: AppSpacing.paddingScreenAll,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: cs.errorContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.error_outline, color: cs.onErrorContainer),
              ),
              AppSpacing.vGap16,
              Text(
                AppLocalizations.of(context)!.courseLoadError,
                style: tt.titleMedium,
              ),
              AppSpacing.vGap4,
              Text(
                message,
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
              AppSpacing.vGap16,
              FilledButton.icon(
                onPressed: () => context.read<CourseDetailBloc>().add(
                  const CourseDetailRefreshed(),
                ),
                icon: const Icon(Icons.refresh),
                label: Text(AppLocalizations.of(context)!.tryAgainButton),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Map mã lỗi riêng của khoá cohort trước khi fallback
  String _failureMessage(BuildContext context, Failure failure) {
    final l10n = AppLocalizations.of(context)!;
    return switch (failure) {
      ServerFailure(code: 'COURSE_NO_OPEN_CLASS') =>
        l10n.courseEnrollNoOpenClass,
      _ => learningFailureMessage(context, failure),
    };
  }

  String _intakeFailureMessage(BuildContext context, Failure failure) {
    final l10n = AppLocalizations.of(context)!;
    return switch (failure) {
      ServerFailure(code: 'COURSE_HAS_OPEN_CLASS') =>
        l10n.courseIntakeHasOpenClass,
      ServerFailure(code: 'ALREADY_ENROLLED') =>
        l10n.courseIntakeAlreadyEnrolled,
      ServerFailure(code: 'COURSE_NOT_COHORT') => l10n.courseIntakeNotCohort,
      ServerFailure(statusCode: 404) => l10n.courseIntakeCourseUnavailable,
      NetworkFailure() => l10n.errorNetworkError,
      UnauthorizedFailure() => l10n.studentSessionExpired,
      _ => l10n.courseIntakeUpdateFailed,
    };
  }

  /// Thẻ giá + nút "Nhận thông báo khai giảng" cho khoá cohort (học sinh đã login).
  Widget _buildAccessCard(
    BuildContext context,
    CourseDetailSuccess state, {
    required VoidCallback onContinue,
    required VoidCallback? onEnroll,
  }) {
    final access = state.accessStatus;
    final course = state.course;
    final auth = context.watch<AuthBloc?>()?.state;
    final student =
        auth is AuthAuthenticated && !auth.isParent && auth.roleName != null
        ? auth
        : null;
    final courseId = course?.id ?? '';
    final canSubscribe =
        student != null &&
        courseId.isNotEmpty &&
        (course?.isCohort == true ||
            access == CourseAccessStatus.noOpenClass) &&
        (access == CourseAccessStatus.free ||
            access == CourseAccessStatus.paid ||
            access == CourseAccessStatus.noOpenClass);

    CourseProgressCard card({
      bool noOpenClass = false,
      bool enrollPending = false,
      Widget? toggle,
    }) => CourseProgressCard(
      state: state,
      onContinue: onContinue,
      onViewCertificate: () => _onViewCertificate(context, state),
      onEnroll: onEnroll,
      noOpenClass: noOpenClass,
      enrollPending: enrollPending,
      intakeToggle: toggle,
    );

    if (!canSubscribe) return card();
    final knownNoOpenClass = access == CourseAccessStatus.noOpenClass;
    return BlocProvider<CourseIntakeCubit>(
      // Recreate khi enroll vừa báo COURSE_NO_OPEN_CLASS để bỏ check open-classes
      key: ValueKey('intake-$courseId-${student.user.id}-$knownNoOpenClass'),
      create: (_) =>
          CourseIntakeCubit(diContainer<CourseRepository>(), courseId: courseId)
            ..load(knownNoOpenClass: knownNoOpenClass),
      child: BlocConsumer<CourseIntakeCubit, CourseIntakeState>(
        listenWhen: (prev, curr) => prev.updateRevision != curr.updateRevision,
        listener: (context, intake) {
          final l10n = AppLocalizations.of(context)!;
          final failure = intake.updateFailure;
          final message = failure != null
              ? _intakeFailureMessage(context, failure)
              : intake.subscribed
              ? l10n.courseIntakeSubscribed
              : l10n.courseIntakeUnsubscribed;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(message)));
          // Đã mở lớp / đã ghi danh → tải lại khoá để hiện nút đúng
          if (intake.status == CourseIntakeStatus.hidden) {
            context.read<CourseDetailBloc>().add(const CourseDetailRefreshed());
          }
        },
        builder: (context, intake) {
          final cubit = context.read<CourseIntakeCubit>();
          // Chỉ ẩn ghi danh khi đã biết chắc chưa mở lớp; lỗi → giữ nút
          return card(
            noOpenClass: intake.noOpenClass,
            enrollPending: intake.isResolving,
            toggle: intake.isVisible
                ? CourseIntakeToggle(
                    subscribed: intake.subscribed,
                    isBusy: intake.status == CourseIntakeStatus.updating,
                    hasLoadError: intake.status == CourseIntakeStatus.failure,
                    onToggle: cubit.toggle,
                    onRetry: () => cubit.load(knownNoOpenClass: true),
                  )
                : null,
          );
        },
      ),
    );
  }

  String _courseIdOf(CourseDetailSuccess state) =>
      state.course?.id ?? state.enrollment.courseId ?? '';

  // Cubit theo course + user, lazy nên chỉ gọi API khi mở tab Đánh giá
  Widget _buildReviewsTab(BuildContext context, CourseDetailSuccess state) {
    final auth = context.read<AuthBloc?>()?.state;
    final viewerId = auth is AuthAuthenticated ? auth.user.id : null;
    final courseId = _courseIdOf(state);
    return BlocProvider<CourseReviewsCubit>(
      key: ValueKey('reviews-$courseId-$viewerId'),
      create: (_) => CourseReviewsCubit(
        diContainer<CourseRepository>(),
        courseId: courseId,
        viewerId: viewerId,
      )..load(),
      child: CourseReviewsTab(state: state),
    );
  }

  Widget _buildContent(BuildContext context, CourseDetailSuccess state) {
    final cs = Theme.of(context).colorScheme;

    final allLessons = state.sections
        .expand((s) => s.lessons ?? <LessonModel>[])
        .toList();
    final nextLesson = _getNextLesson(state);
    final auth = context.watch<AuthBloc?>()?.state;
    final allowEnroll =
        auth is AuthUnauthenticated ||
        (auth is AuthAuthenticated && !auth.isParent && auth.roleName != null);
    final toggle = state.isBookmarkKnown && !state.isBookmarkUpdating
        ? () => _toggleBookmark(context)
        : null;

    return Column(
      children: [
        SafeArea(
          bottom: false,
          child: CourseDetailHeader(
            isBookmarked: state.isBookmarked,
            onBack: () => Navigator.of(context).pop(),
            onBookmark: toggle,
            isBookmarkKnown: state.isBookmarkKnown,
            // Chưa có web URL/share API → báo rõ thay vì nút im lặng
            onShare: () => ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(
                    AppLocalizations.of(context)!.studentCourseShareUnavailable,
                  ),
                ),
              ),
          ),
        ),
        if (state.bookmarkLookupFailure case final failure?)
          TextButton.icon(
            onPressed: () => context.read<CourseDetailBloc>().add(
              const CourseDetailRefreshed(),
            ),
            icon: const Icon(Icons.refresh),
            label: Text(
              '${learningFailureMessage(context, failure)} · ${AppLocalizations.of(context)!.tryAgainButton}',
            ),
          ),
        Expanded(
          child: NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) => [
              SliverToBoxAdapter(child: CourseHero(state: state)),
              SliverToBoxAdapter(
                child: _buildAccessCard(
                  context,
                  state,
                  onContinue: () {
                    if (nextLesson != null) {
                      _navigateToLesson(
                        context,
                        nextLesson,
                        allLessons,
                        state.sections,
                        courseId: _courseIdOf(state),
                      );
                    }
                  },
                  onEnroll: allowEnroll ? () => _enroll(context, state) : null,
                ),
              ),
              SliverPersistentHeader(
                pinned: true,
                delegate: CourseDetailTabBarDelegate(
                  tabController: _tabController,
                  cs: cs,
                ),
              ),
            ],
            body: TabBarView(
              controller: _tabController,
              children: [
                CourseOverviewTab(
                  state: state,
                  onViewAllContent: () => _tabController.animateTo(1),
                  onLessonTap: (lesson) => _navigateToLesson(
                    context,
                    lesson,
                    allLessons,
                    state.sections,
                    courseId: _courseIdOf(state),
                  ),
                ),
                CourseContentTab(
                  state: state,
                  onLessonTap: (lesson) => _navigateToLesson(
                    context,
                    lesson,
                    allLessons,
                    state.sections,
                    courseId: _courseIdOf(state),
                  ),
                ),
                CourseInstructorTab(state: state),
                _buildReviewsTab(context, state),
              ],
            ),
          ),
        ),
        CourseEnrollmentBar(
          isBookmarked: state.isBookmarked,
          isBookmarkUpdating: state.isBookmarkUpdating,
          onBookmark: toggle,
          isBookmarkKnown: state.isBookmarkKnown,
        ),
      ],
    );
  }
}
