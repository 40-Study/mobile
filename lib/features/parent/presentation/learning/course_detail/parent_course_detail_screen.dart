import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/course/data/models/enrollment_model.dart';
import 'package:study/features/course/repository/course_repository.dart';
import 'package:study/features/parent/bloc/course_detail/parent_course_detail_cubit.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/presentation/payment/checkout/parent_child_checkout_screen.dart';
import 'package:study/features/parent/presentation/payment/qr/parent_payment_qr_screen.dart';
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';
import 'package:study/features/parent/presentation/widgets/parent_section.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_state.dart';
import 'package:study/features/student/bloc/course_reviews/course_reviews_cubit.dart';
import 'package:study/features/student/presentation/learning/course_detail/widgets/course_hero.dart';
import 'package:study/features/student/presentation/learning/course_detail/widgets/course_instructor_tab.dart';
import 'package:study/features/student/presentation/learning/course_detail/widgets/course_overview_tab.dart';
import 'package:study/features/student/presentation/learning/course_detail/widgets/course_reviews_tab.dart';
import 'package:study/features/student/presentation/learning/widgets/course_detail/course_detail_tab_bar_delegate.dart';
import 'package:study/features/student/presentation/learning/widgets/thumbnail_placeholder.dart';
import 'package:study/features/student/repository/student_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Chi tiết khoá cho phụ huynh: giống màn học sinh (bìa, số liệu, 4 tab),
/// đáy chỉ hiện giá; con có đơn chờ → "Thanh toán hộ".
class ParentCourseDetailScreen extends StatelessWidget {
  const ParentCourseDetailScreen({
    super.key,
    required this.courseId,
    required this.childName,
    this.childId,
    this.courseSource,
    this.learningRepository,
    this.paymentRepository,
  });

  final String courseId;
  final String childName;
  final String? childId;

  /// Nguồn `GET /courses/:id`; mặc định lấy từ DI.
  final StudentRepository? courseSource;
  final ParentLearningRepository? learningRepository;
  final ParentPaymentRepository? paymentRepository;

  T? _di<T extends Object>() =>
      diContainer.isRegistered<T>() ? diContainer<T>() : null;

  @override
  Widget build(BuildContext context) {
    final payment = paymentRepository ?? _di<ParentPaymentRepository>();
    return BlocProvider(
      create: (_) => ParentCourseDetailCubit(
        courseSource: courseSource ?? diContainer<StudentRepository>(),
        courseId: courseId,
        childId: childId,
        childName: childName,
        learningRepository:
            learningRepository ?? _di<ParentLearningRepository>(),
        paymentRepository: payment,
      )..load(),
      child: _CourseDetailView(
        childName: childName,
        payment: payment,
        childId: childId,
      ),
    );
  }
}

class _CourseDetailView extends StatelessWidget {
  const _CourseDetailView({
    required this.childName,
    required this.payment,
    this.childId,
  });

  final String childName;
  final ParentPaymentRepository? payment;
  final String? childId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<ParentCourseDetailCubit, ParentCourseDetailState>(
      builder: (context, state) {
        final cubit = context.read<ParentCourseDetailCubit>();
        final course = state.course;
        final Widget body;
        if (course != null) {
          body = _CourseTabs(state: state, childName: childName);
        } else if (state.status == ParentCourseDetailStatus.failure) {
          body = AppStateView(
            icon: Icons.error_outline_rounded,
            isError: true,
            title: _failureText(l10n, state.failure),
            actionLabel: l10n.tryAgainButton,
            onAction: cubit.load,
          );
        } else {
          body = const Center(child: CircularProgressIndicator());
        }
        return Scaffold(
          appBar: AppBar(),
          body: body,
          bottomNavigationBar: course == null || state.isOwned
              ? null
              : _PriceBar(
                  course: course,
                  order: state.pendingOrder,
                  onPay: payment == null || state.pendingOrder == null
                      ? null
                      : () => _openPayment(
                          context,
                          state.pendingOrder!,
                          payment!,
                        ),
                  // Chưa có đơn chờ → "Mua cho con" mở màn mua khoá
                  onBuy: payment == null || state.pendingOrder != null
                      ? null
                      : () => _openCheckout(context, course, payment!),
                ),
        );
      },
    );
  }

  static String _failureText(AppLocalizations l10n, Failure? failure) =>
      switch (failure) {
        NetworkFailure() => l10n.parentNetworkErrorRetry,
        UnauthorizedFailure() => l10n.parentSessionExpired,
        _ => l10n.parentCourseLoadFailed,
      };

  Future<void> _openCheckout(
    BuildContext context,
    CourseModel course,
    ParentPaymentRepository repo,
  ) async {
    final cubit = context.read<ParentCourseDetailCubit>();
    await openParentChildCheckout(
      context,
      childId: childId,
      initialCourses: [course],
      paymentRepository: repo,
    );
    // Có đơn mới → hiện "Thanh toán hộ" thay vì mua lại
    if (!cubit.isClosed) await cubit.load();
  }

  Future<void> _openPayment(
    BuildContext context,
    ParentChildOrder order,
    ParentPaymentRepository repo,
  ) async {
    final cubit = context.read<ParentCourseDetailCubit>();
    await Navigator.of(context).push(
      parentScopedRoute<void>(
        context,
        (_) => ParentPaymentQrScreen(order: order, repository: repo),
      ),
    );
    // Trả xong thì đơn không còn chờ → tải lại để ẩn nút
    if (!cubit.isClosed) await cubit.load();
  }
}

/// Đầu màn + 4 tab gạch chân (dùng lại tab của màn học sinh).
class _CourseTabs extends StatelessWidget {
  const _CourseTabs({required this.state, required this.childName});

  final ParentCourseDetailState state;
  final String childName;

  @override
  Widget build(BuildContext context) {
    final course = state.course!;
    // Tab học sinh đọc CourseDetailSuccess; bọc khoá như bản xem trước
    final view = CourseDetailSuccess(
      enrollment: EnrollmentModel(
        id: '',
        courseId: course.id,
        course: course,
        status: 'preview',
      ),
    );
    return DefaultTabController(
      length: 4,
      child: Builder(
        builder: (context) {
          final tabs = DefaultTabController.of(context);
          void toLessons([Object? _]) => tabs.animateTo(1);
          return NestedScrollView(
            headerSliverBuilder: (context, _) => [
              SliverToBoxAdapter(
                child: _CourseHeader(state: state, childName: childName),
              ),
              SliverPersistentHeader(
                pinned: true,
                delegate: CourseDetailTabBarDelegate(
                  tabController: tabs,
                  cs: Theme.of(context).colorScheme,
                ),
              ),
            ],
            body: TabBarView(
              children: [
                CourseOverviewTab(
                  state: view,
                  showStats: false,
                  onViewAllContent: toLessons,
                  onLessonTap: toLessons,
                ),
                _LessonsTab(course: course),
                CourseInstructorTab(state: view),
                _ReviewsTab(view: view),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CourseHeader extends StatelessWidget {
  const _CourseHeader({required this.state, required this.childName});

  final ParentCourseDetailState state;
  final String childName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final course = state.course!;
    final progress = state.childProgress;
    final url = course.thumbnailUrl;
    final placeholder = ThumbnailPlaceholder(cs: cs);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: LayoutBuilder(
              builder: (context, c) => SizedBox(
                width: double.infinity,
                // Bìa 16:9, chặn cao để không đẩy nội dung xuống
                height: (c.maxWidth * 9 / 16).clamp(120.0, 180.0),
                child: url == null || url.isEmpty
                    ? placeholder
                    : CachedNetworkImage(
                        imageUrl: url,
                        fit: BoxFit.cover,
                        memCacheWidth: 720,
                        placeholder: (_, _) => placeholder,
                        errorWidget: (_, _, _) => placeholder,
                      ),
              ),
            ),
          ),
          AppSpacing.vGap12,
          if (progress != null && childName.isNotEmpty) ...[
            Text(
              l10n.parentCourseChildLearning(
                childName,
                '${(progress * 100).round()}',
              ),
              // Đang học = thông tin → teal; xanh lá chỉ cho "xong"
              style: tt.labelLarge?.copyWith(
                color: cs.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
            AppSpacing.vGap4,
          ],
          Text(
            course.title,
            style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          AppSpacing.vGap4,
          CourseMetaLine(course: course),
          if (state.pendingOrder != null && childName.isNotEmpty) ...[
            AppSpacing.vGap12,
            Row(
              children: [
                Icon(
                  Icons.schedule_rounded,
                  size: 18,
                  color: context.tokens.warningText,
                ),
                AppSpacing.hGap8,
                Expanded(
                  child: Text(
                    l10n.parentCoursePendingOrder(childName),
                    style: tt.bodyMedium?.copyWith(
                      color: context.tokens.warningText,
                    ),
                  ),
                ),
              ],
            ),
          ],
          AppSpacing.vGap16,
          CourseStatStrip(course: course),
        ],
      ),
    );
  }
}

/// Tab Bài học: chương → bài (thời lượng, "Học thử"); phụ huynh không mở bài.
class _LessonsTab extends StatelessWidget {
  const _LessonsTab({required this.course});

  final CourseModel course;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final sections = course.sections ?? const <SectionModel>[];
    if (sections.isEmpty) {
      return AppStateView(
        icon: Icons.menu_book_outlined,
        title: l10n.parentP3NoData,
      );
    }
    String minutes(int m) => l10n.parentP3MinutesValue(m);
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      children: [
        for (final s in sections) ...[
          Padding(
            // Tiêu đề mục v7: Nunito 900 17, padding 14/18/6
            padding: const EdgeInsets.fromLTRB(
              kParentSectionHPadding,
              14,
              kParentSectionHPadding,
              6,
            ),
            child: Semantics(
              header: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.title,
                    style: tt.titleMedium?.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: cs.onSurface,
                    ),
                  ),
                  Text(
                    [
                      l10n.studentLessonCount(
                        s.lessons?.length ?? s.totalLessons,
                      ),
                      if (s.totalDurationMins > 0) minutes(s.totalDurationMins),
                    ].join(' · '),
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
          AppRowGroup(
            surface: false,
            children: [
              for (final lesson in s.lessons ?? const <LessonModel>[])
                AppListRow(
                  title: lesson.title,
                  subtitle: lesson.durationMinutes > 0
                      ? minutes(lesson.durationMinutes)
                      : null,
                  trailing: lesson.isPreview
                      ? Text(
                          l10n.parentCourseTrialLesson,
                          style: tt.labelLarge?.copyWith(color: cs.primary),
                        )
                      : null,
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Tab Đánh giá của học sinh; phụ huynh chỉ xem (tab tự ẩn ô viết).
class _ReviewsTab extends StatelessWidget {
  const _ReviewsTab({required this.view});

  final CourseDetailSuccess view;

  @override
  Widget build(BuildContext context) {
    if (!diContainer.isRegistered<CourseRepository>()) {
      return AppStateView(
        icon: Icons.star_outline_rounded,
        title: AppLocalizations.of(context)!.parentP3NoData,
      );
    }
    final auth = context.read<AuthBloc?>()?.state;
    final viewerId = auth is AuthAuthenticated ? auth.user.id : null;
    final courseId = view.course?.id ?? '';
    return BlocProvider<CourseReviewsCubit>(
      key: ValueKey('reviews-$courseId-$viewerId'),
      create: (_) => CourseReviewsCubit(
        diContainer<CourseRepository>(),
        courseId: courseId,
        viewerId: viewerId,
      )..load(),
      child: CourseReviewsTab(state: view),
    );
  }
}

/// Đáy: chỉ giá; con có đơn chờ → "Thanh toán hộ".
class _PriceBar extends StatelessWidget {
  const _PriceBar({required this.course, this.order, this.onPay, this.onBuy});

  final CourseModel course;
  final ParentChildOrder? order;
  final VoidCallback? onPay;
  final VoidCallback? onBuy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final discount = course.discountPrice;
    final hasDiscount =
        discount != null && discount > 0 && discount < course.price;
    final price = hasDiscount ? discount : course.price;
    final free = course.price <= 0;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(top: BorderSide(color: cs.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: AppSpacing.sm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      free ? l10n.freeCourse : formatCoursePrice(price),
                      style: tt.titleLarge?.copyWith(
                        color: cs.primary,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    if (hasDiscount && !free)
                      Text(
                        formatCoursePrice(course.price),
                        style: tt.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                  ],
                ),
              ),
              if (onPay != null) ...[
                AppSpacing.hGap12,
                Flexible(
                  child: AppButton(
                    key: const Key('parent_course_pay_on_behalf'),
                    label: l10n.parentPayOnBehalf,
                    onPressed: onPay,
                    expand: false,
                  ),
                ),
              ] else if (onBuy != null) ...[
                AppSpacing.hGap12,
                Flexible(
                  child: AppButton(
                    key: const Key('parent_course_buy_for_child'),
                    label: l10n.parentBuyForChildCta,
                    onPressed: onBuy,
                    expand: false,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
