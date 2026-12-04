import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/course/repository/course_repository.dart';
import 'package:study/features/student/bloc/commerce/cart_badge_cubit.dart';
import 'package:study/features/student/bloc/commerce/checkout_cubit.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_bloc.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_event.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_state.dart';
import 'package:study/features/student/bloc/course_intake/course_intake_cubit.dart';
import 'package:study/features/student/bloc/course_intake/course_intake_state.dart';
import 'package:study/features/student/bloc/course_reviews/course_reviews_cubit.dart';
import 'package:study/features/student/bloc/lesson/lesson_bloc.dart';
import 'package:study/features/student/bloc/lesson/lesson_event.dart';
import 'package:study/features/student/data/commerce/commerce_models.dart';
import 'package:study/features/student/data/commerce/commerce_repository.dart';
import 'package:study/features/student/presentation/achievement/certificate_detail_screen.dart';
import 'package:study/features/student/presentation/commerce/cart/cart_screen.dart';
import 'package:study/features/student/presentation/commerce/cart/class_picker_sheet.dart';
import 'package:study/features/student/presentation/commerce/cart/commerce_ui.dart';
import 'package:study/features/student/presentation/commerce/checkout/order_confirm_screen.dart';
import 'package:study/features/student/presentation/learning/lesson_detail_screen.dart';
import 'package:study/features/student/presentation/learning/widgets/course_detail/course_detail_widgets.dart';
import 'package:study/features/student/presentation/learning/widgets/learning_failure_message.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/routes/router.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

import 'lesson_trial_screen.dart';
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
  const CourseDetailScreen({
    super.key,
    this.openCertificate = false,
    this.initialLessonId,
  });

  final bool openCertificate;

  // Mở thẳng bài này sau khi load xong để có index/total/navigation đúng
  final String? initialLessonId;

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen>
    with SingleTickerProviderStateMixin {
  TabController? _tabController;
  bool _certificateRequested = false;
  bool _initialLessonOpened = false;
  bool _loginPending = false;

  @override
  void dispose() {
    _tabController?.dispose();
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

    // Bài khoá theo server (học tuần tự); vừa học xong bài trước thì bỏ qua
    if (lesson.locked && !previousCompleted) {
      _showLockReason(context, lesson);
      return;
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
            previousTitle: index > 0 ? allLessons[index - 1].title : null,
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

  void _showLockReason(BuildContext context, LessonModel lesson) {
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.lock_rounded, size: 18),
              AppSpacing.hGap8,
              Expanded(
                child: Text(lessonLockText(l10n, lesson) ?? l10n.lessonLocked),
              ),
            ],
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  bool _isStudent(AuthState? auth) =>
      auth is AuthAuthenticated && !auth.isParent && auth.roleName != null;

  // Khách bấm mua/thêm giỏ → đăng nhập trước
  Future<bool> _ensureStudent(BuildContext context, CourseModel course) async {
    final auth = context.read<AuthBloc?>();
    if (_isStudent(auth?.state)) return true;
    if (auth != null && auth.state is AuthUnauthenticated) {
      await _signInForCourse(context, auth, course.id);
    }
    return false;
  }

  /// Khoá theo lớp: hỏi lớp trước; null = huỷ
  Future<({String? id, String? name})?> _pickClassFor(
    BuildContext context,
    CourseModel course,
    String actionLabel,
  ) async {
    if (!course.isCohort) return (id: null, name: null);
    final picked = await showClassPickerSheet(
      context,
      courseId: course.id,
      courseTitle: course.title,
      actionLabel: actionLabel,
    );
    return picked == null ? null : (id: picked.id, name: picked.name);
  }

  Future<void> _addToCart(BuildContext context, CourseModel course) async {
    if (!await _ensureStudent(context, course) || !context.mounted) return;
    final cubit = context.read<CartBadgeCubit>();
    final cls = await _pickClassFor(
      context,
      course,
      AppLocalizations.of(context)!.studentCourseAddToCart,
    );
    if (cls == null) return;
    await cubit.add(course.id, classId: cls.id);
  }

  Future<void> _buyNow(BuildContext context, CourseModel course) async {
    if (!await _ensureStudent(context, course) || !context.mounted) return;
    final cls = await _pickClassFor(
      context,
      course,
      AppLocalizations.of(context)!.studentClassPickerContinue,
    );
    if (cls == null || !context.mounted) return;
    final price = effectiveCoursePrice(course.price, course.discountPrice);
    await openOrderConfirm(
      context,
      source: OrderSource.buyNow,
      lines: [
        CheckoutLine(
          courseId: course.id,
          title: course.title,
          price: price,
          oldPrice: price < course.price ? course.price : null,
          thumbnailUrl: course.thumbnailUrl,
          classId: cls.id,
          className: cls.name,
        ),
      ],
    );
    // Có thể đã mua xong → tải lại để hiện nút Học
    if (context.mounted) {
      context.read<CourseDetailBloc>().add(const CourseDetailRefreshed());
    }
  }

  void _openInitialLesson(
    BuildContext context,
    CourseDetailSuccess state,
    String lessonId,
  ) {
    final allLessons = state.sections
        .expand((s) => s.lessons ?? <LessonModel>[])
        .toList();
    final lesson = allLessons.where((l) => l.id == lessonId).firstOrNull;
    // Bài không còn trong khóa thì ở lại trang khóa học
    if (lesson == null) return;
    // Caller (search/home/schedule) đã check quyền mở nên bỏ lock check
    _navigateToLesson(
      context,
      lesson,
      allLessons,
      state.sections,
      courseId: _courseIdOf(state),
      previousCompleted: true,
    );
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
    // Không có AppBar: tự set status bar để không kế thừa icon trắng
    final overlay = Theme.of(context).brightness == Brightness.dark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: _buildScaffold(context),
    );
  }

  Widget _buildScaffold(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<CourseDetailBloc, CourseDetailState>(
        listenWhen: (prev, curr) {
          if (curr is! CourseDetailSuccess) return false;
          if (widget.openCertificate && !_certificateRequested) return true;
          if (widget.initialLessonId != null && !_initialLessonOpened) {
            return true;
          }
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
          if (widget.initialLessonId != null && !_initialLessonOpened) {
            _initialLessonOpened = true;
            _openInitialLesson(context, state, widget.initialLessonId!);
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
            CourseDetailInitial() ||
            CourseDetailInProgress() => _buildLoading(context),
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

  Widget _buildLoading(BuildContext context) {
    return const SafeArea(
      child: SingleChildScrollView(
        physics: NeverScrollableScrollPhysics(),
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppSkeleton(width: 40, height: 40),
            AppSpacing.vGap16,
            AppSkeleton(height: 180, radius: AppRadius.lg),
            AppSpacing.vGap16,
            AppSkeleton(width: 220, height: 22),
            AppSpacing.vGap8,
            AppSkeleton(width: 160),
            AppSpacing.vGap24,
            AppSkeleton(height: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context, String message) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xs),
            child: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: cs.errorContainer,
                        borderRadius: BorderRadius.circular(AppRadius.xl),
                      ),
                      child: Icon(
                        Icons.cloud_off_rounded,
                        size: 36,
                        color: cs.onErrorContainer,
                      ),
                    ),
                    AppSpacing.vGap16,
                    Text(
                      AppLocalizations.of(context)!.courseLoadError,
                      style: tt.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    AppSpacing.vGap8,
                    Text(
                      message,
                      style: tt.bodyMedium?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    AppSpacing.vGap24,
                    FilledButton.icon(
                      onPressed: () => context.read<CourseDetailBloc>().add(
                        const CourseDetailRefreshed(),
                      ),
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(AppLocalizations.of(context)!.tryAgainButton),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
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

  /// Bọc cubit "Nhận thông báo khai giảng" (khoá cohort, học sinh đã login).
  /// Header lẫn nút chính đáy đều cần trạng thái lớp mở nên bọc cả màn.
  Widget _withIntake(
    BuildContext context,
    CourseDetailSuccess state,
    Widget Function(BuildContext context, _IntakeView intake) builder,
  ) {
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

    if (!canSubscribe) {
      return builder(context, (
        noOpenClass: false,
        enrollPending: false,
        toggle: null,
      ));
    }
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
          return builder(context, (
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
          ));
        },
      ),
    );
  }

  bool _isClosed(CourseDetailSuccess state, _IntakeView intake) {
    final access = state.accessStatus;
    return access == CourseAccessStatus.noOpenClass ||
        (intake.noOpenClass &&
            (access == CourseAccessStatus.free ||
                access == CourseAccessStatus.paid));
  }

  /// Nút chính ở đáy theo trạng thái khoá; null → không có hành động.
  Widget? _primaryAction(
    BuildContext context,
    CourseDetailSuccess state,
    _IntakeView intake, {
    required VoidCallback onContinue,
    required VoidCallback? onEnroll,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final access = state.accessStatus;
    final cs = Theme.of(context).colorScheme;

    if (access == CourseAccessStatus.enrolled) {
      if (state.enrollment.progressPercentage >= 100) {
        return FilledButton.icon(
          key: const Key('course_view_certificate_button'),
          onPressed:
              state.certificateStatus == CourseCertificateStatus.inProgress
              ? null
              : () => _onViewCertificate(context, state),
          icon: const Icon(Icons.workspace_premium_rounded),
          label: Text(
            l10n.viewCertificateButton,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          style: courseCtaStyle(context),
        );
      }
      return FilledButton.icon(
        onPressed: onContinue,
        icon: const Icon(Icons.play_arrow_rounded),
        label: Text(
          l10n.continueLearning,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        style: courseCtaStyle(context),
      );
    }

    // Chỉ khóa free có CTA ghi danh; paid chưa có order/payment trên app
    if (access == CourseAccessStatus.free &&
        onEnroll != null &&
        !_isClosed(state, intake)) {
      final busy = state.isEnrolling || intake.enrollPending;
      return FilledButton(
        key: const Key('course_enroll_button'),
        onPressed: busy ? null : onEnroll,
        style: courseCtaStyle(context),
        child: busy
            ? SizedBox.square(
                dimension: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: cs.onSurfaceVariant,
                ),
              )
            : Text(
                l10n.enrollNow,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
      );
    }

    final course = state.course;
    if (access == CourseAccessStatus.paid &&
        !_isClosed(state, intake) &&
        course != null &&
        onEnroll != null &&
        _canBuy(context)) {
      return FilledButton(
        key: const Key('course_buy_now_button'),
        onPressed: () => _buyNow(context, course),
        style: courseCtaStyle(context),
        child: Text(
          l10n.studentCourseBuyNow,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      );
    }
    return null;
  }

  // Mua trên app cần repo commerce; khách vẫn thấy nút (bấm thì đăng nhập)
  bool _canBuy(BuildContext context) =>
      diContainer.isRegistered<CommerceRepository>();

  /// Giá + nút thêm giỏ thay nút tim khi khoá trả phí còn bán
  Widget? _paidLeading(BuildContext context, CourseDetailSuccess state) {
    final course = state.course;
    if (course == null || state.accessStatus != CourseAccessStatus.paid) {
      return null;
    }
    final l10n = AppLocalizations.of(context)!;
    final price = effectiveCoursePrice(course.price, course.discountPrice);
    final hasCart = _hasCartCubit(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CourseBarPrice(
          price: formatMoney(price),
          oldPrice: price < course.price ? formatMoney(course.price) : null,
        ),
        AppSpacing.hGap12,
        if (hasCart)
          BlocSelector<CartBadgeCubit, CartBadgeState, bool>(
            selector: (s) => s.adding,
            builder: (context, adding) => CourseBarIconButton(
              key: const Key('course_add_to_cart_button'),
              icon: Icons.add_shopping_cart_rounded,
              tooltip: l10n.studentCourseAddToCart,
              busy: adding,
              onPressed: () => _addToCart(context, course),
            ),
          )
        else
          CourseBarIconButton(
            key: const Key('course_add_to_cart_button'),
            icon: Icons.add_shopping_cart_rounded,
            tooltip: l10n.studentCourseAddToCart,
            onPressed: () => _ensureStudent(context, course),
          ),
      ],
    );
  }

  bool _hasCartCubit(BuildContext context) {
    try {
      context.read<CartBadgeCubit>();
      return true;
    } on ProviderNotFoundException {
      return false;
    }
  }

  void _onCartChanged(BuildContext context, CartBadgeState cart) {
    final l10n = AppLocalizations.of(context)!;
    final failure = cart.failure;
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    if (failure != null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            commerceFailureText(
              l10n,
              failure,
              fallback: l10n.studentCartActionFailed,
            ),
          ),
        ),
      );
      return;
    }
    if (!cart.added) return;
    // Snackbar sống lâu hơn màn: giữ navigator thay vì context của màn
    final navigator = Navigator.of(context);
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.studentCartAdded),
        action: SnackBarAction(
          label: l10n.studentCartView,
          onPressed: () {
            if (navigator.mounted) openStudentCart(navigator.context);
          },
        ),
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
    final auth = context.watch<AuthBloc?>()?.state;
    if (!_isStudent(auth) || !diContainer.isRegistered<CommerceRepository>()) {
      return _buildBody(context, state);
    }
    final userId = (auth! as AuthAuthenticated).user.id;
    // Badge giỏ + thêm giỏ theo user đang đăng nhập
    return BlocProvider<CartBadgeCubit>(
      key: ValueKey('cart-$userId'),
      create: (_) =>
          CartBadgeCubit(diContainer<CommerceRepository>())..refresh(),
      child: BlocListener<CartBadgeCubit, CartBadgeState>(
        listenWhen: (p, c) => p.revision != c.revision,
        listener: _onCartChanged,
        child: Builder(builder: (context) => _buildBody(context, state)),
      ),
    );
  }

  Widget _buildBody(BuildContext context, CourseDetailSuccess state) {
    final cs = Theme.of(context).colorScheme;
    final enrolled = state.accessStatus == CourseAccessStatus.enrolled;
    // Tab mặc định theo trạng thái đăng ký lần tải đầu: đã học → Bài học
    final tabController = _tabController ??= TabController(
      length: 4,
      vsync: this,
      initialIndex: enrolled ? 1 : 0,
    );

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

    void onContinue() {
      if (nextLesson != null) {
        _navigateToLesson(
          context,
          nextLesson,
          allLessons,
          state.sections,
          courseId: _courseIdOf(state),
        );
      }
    }

    void openLesson(LessonModel lesson) {
      if (lesson.locked) {
        _showLockReason(context, lesson);
        return;
      }
      // Chưa ghi danh: chỉ bài học thử, mở trình xem trước không lưu tiến độ
      if (!enrolled) {
        if (lesson.isPreview) {
          Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (_) => LessonTrialScreen(
                lesson: lesson,
                courseSlug: state.course?.slug,
              ),
            ),
          );
        } else {
          _showLockReason(context, lesson.copyWith(locked: true));
        }
        return;
      }
      _navigateToLesson(
        context,
        lesson,
        allLessons,
        state.sections,
        courseId: _courseIdOf(state),
      );
    }

    return _withIntake(
      context,
      state,
      (context, intake) => Column(
        children: [
          SafeArea(
            bottom: false,
            child: CourseDetailHeader(
              isBookmarked: state.isBookmarked,
              onBack: () => Navigator.of(context).pop(),
              onBookmark: toggle,
              isBookmarkKnown: state.isBookmarkKnown,
              cart: _hasCartCubit(context) ? const CourseCartButton() : null,
              reportCourseId: auth is AuthAuthenticated
                  ? state.course?.id
                  : null,
              // Chưa có web URL/share API → báo rõ thay vì nút im lặng
              onShare: () => ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(
                      AppLocalizations.of(
                        context,
                      )!.studentCourseShareUnavailable,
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
                SliverToBoxAdapter(
                  child: enrolled
                      ? CourseCompactHeader(state: state)
                      : CourseHero(
                          state: state,
                          closed: _isClosed(state, intake),
                          intakeToggle: intake.toggle,
                        ),
                ),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: CourseDetailTabBarDelegate(
                    tabController: tabController,
                    cs: cs,
                  ),
                ),
              ],
              body: TabBarView(
                controller: tabController,
                children: [
                  CourseOverviewTab(
                    state: state,
                    showStats: enrolled,
                    onViewAllContent: () => tabController.animateTo(1),
                    onLessonTap: openLesson,
                  ),
                  CourseContentTab(state: state, onLessonTap: openLesson),
                  CourseInstructorTab(state: state),
                  _buildReviewsTab(context, state),
                ],
              ),
            ),
          ),
          CourseEnrollmentBar(
            leading: allowEnroll && _canBuy(context)
                ? _paidLeading(context, state)
                : null,
            isBookmarked: state.isBookmarked,
            isBookmarkUpdating: state.isBookmarkUpdating,
            onBookmark: toggle,
            isBookmarkKnown: state.isBookmarkKnown,
            action: _primaryAction(
              context,
              state,
              intake,
              onContinue: onContinue,
              onEnroll: allowEnroll ? () => _enroll(context, state) : null,
            ),
          ),
        ],
      ),
    );
  }
}

typedef _IntakeView = ({bool noOpenClass, bool enrollPending, Widget? toggle});
