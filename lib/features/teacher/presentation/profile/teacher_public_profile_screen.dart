import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/student/presentation/learning/instructor_reviews_screen.dart';
import 'package:study/features/teacher/bloc/common/teacher_load_cubit.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/courses/course_detail_screen.dart';
import 'package:study/features/teacher/presentation/earnings/wallet_format.dart';
import 'package:study/features/teacher/presentation/profile/teacher_professional_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_load_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/repository/teacher_account_repository.dart';
import 'package:study/features/teacher/repository/teacher_account_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';
import 'package:study/widgets/cached_avatar.dart';

/// Xem trước trang hồ sơ học viên thấy — GET /teachers/:id/public-profile.
class TeacherPublicProfileScreen extends StatefulWidget {
  const TeacherPublicProfileScreen({super.key, this.api, this.userId});
  final TeacherApi? api;

  /// User id của GV; null → lấy từ phiên đăng nhập.
  final String? userId;
  @override
  State<TeacherPublicProfileScreen> createState() =>
      _TeacherPublicProfileScreenState();
}

class _TeacherPublicProfileScreenState
    extends State<TeacherPublicProfileScreen> {
  // Màn con (sửa hồ sơ, khoá học) dùng chung api
  late final TeacherApi _api = teacherRepo<TeacherApi>(widget.api, (a) => a);
  late final String _userId = _currentUserId();
  late final _cubit = TeacherLoadCubit<TeacherPublicProfileData>(
    () => teacherRepo<TeacherAccountRepository>(
      widget.api,
      TeacherAccountRepositoryImpl.new,
    ).publicProfile(_userId),
  )..load();

  String _currentUserId() {
    if (widget.userId != null) return widget.userId!;
    final auth = context.read<AuthBloc>().state;
    return auth is AuthAuthenticated ? auth.user.id : '';
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _edit() async {
    await teacherPush<Object?>(context, TeacherProfessionalScreen(api: _api));
    if (mounted) await _cubit.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.teacherAccountPublicProfile),
        actions: [
          IconButton(
            key: const Key('teacher_public_profile_edit'),
            tooltip: l10n.teacherPublicEdit,
            onPressed: _edit,
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body:
          BlocBuilder<
            TeacherLoadCubit<TeacherPublicProfileData>,
            TeacherLoadState<TeacherPublicProfileData>
          >(
            bloc: _cubit,
            builder: (context, state) =>
                TeacherLoadView<TeacherPublicProfileData>(
                  state: state,
                  onRetry: _cubit.load,
                  builder: (context, data) => _Body(
                    api: _api,
                    userId: _userId,
                    page: data.page,
                    reviews: data.reviews,
                  ),
                ),
          ),
    );
  }
}

String _rating(dynamic v) =>
    NumberFormat('0.0', 'vi').format(num.tryParse('${v ?? ''}') ?? 0);

class _Body extends StatelessWidget {
  const _Body({
    required this.api,
    required this.userId,
    required this.page,
    required this.reviews,
  });
  final TeacherApi api;
  final String userId;
  final Map<String, dynamic> page;
  final List<Map<String, dynamic>> reviews;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final name = '${page['full_name'] ?? page['user_name'] ?? ''}';
    final years = int.tryParse('${page['experience_years']}');
    final headline = [
      if ('${page['specialization'] ?? ''}'.isNotEmpty)
        '${page['specialization']}',
      if (years != null) l10n.teacherPublicYears(years),
    ].join(' · ');
    final stats = page['stats'] is Map
        ? Map<String, dynamic>.from(page['stats'] as Map)
        : null;
    final courses = teacherList(page['courses']);
    final bio = '${page['bio'] ?? ''}'.trim();
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            0,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: tt.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    if (headline.isNotEmpty)
                      Text(
                        headline,
                        style: tt.bodyMedium?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              CachedAvatar(
                url: page['avatar_url']?.toString(),
                radius: 28,
                backgroundColor: cs.primaryContainer,
                name: name,
              ),
            ],
          ),
        ),
        // Hồ sơ không public: BE chỉ trả tên + khoá
        if (page['profile_hidden'] == true)
          TeacherNote(
            tone: TeacherTone.neutral,
            icon: Icons.visibility_off_outlined,
            text: l10n.teacherPublicHidden,
          ),
        if (stats != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              0,
            ),
            child: TeacherInlineStats(
              items: [
                ('${_rating(stats['average_rating'])} ★', ''),
                ('${stats['student_count'] ?? 0}', l10n.teacherPublicStudents),
                ('${stats['course_count'] ?? 0}', l10n.teacherPublicCourses),
              ],
            ),
          ),
        if (bio.isNotEmpty)
          TeacherSection(
            title: l10n.teacherPublicAbout,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(bio, style: tt.bodyMedium),
              ),
            ],
          ),
        TeacherSection(
          title: l10n.teacherPublicCoursesTitle,
          children: [
            if (courses.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: Text(
                  l10n.teacherPublicNoCourses,
                  style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                ),
              ),
            for (final c in courses)
              AppListRow(
                key: Key('teacher_public_course_${c['id']}'),
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                title: '${c['title'] ?? ''}',
                subtitle: l10n.teacherPublicCourseSub(
                  _rating(c['average_rating']),
                  (num.tryParse('${c['total_students']}') ?? 0).toInt(),
                ),
                trailing: Text(
                  c['is_free'] == true
                      ? l10n.teacherPublicFree
                      : teacherMoney(c['discount_price'] ?? c['price']),
                  style: tt.titleSmall?.copyWith(
                    color: cs.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                onTap: () => teacherPush<void>(
                  context,
                  TeacherCourseDetailScreen(api: api, courseId: '${c['id']}'),
                ),
              ),
          ],
        ),
        TeacherSection(
          title: l10n.teacherPublicReviewsTitle,
          actionLabel: reviews.isEmpty ? null : l10n.teacherEarningsAll,
          onAction: () => teacherPush<void>(
            context,
            InstructorReviewsScreen(instructorId: userId, instructorName: name),
          ),
          children: [
            if (reviews.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: Text(
                  l10n.teacherPublicNoReviews,
                  style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                ),
              ),
            for (final r in reviews) _ReviewRow(review: r),
          ],
        ),
      ],
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({required this.review});
  final Map<String, dynamic> review;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final name = '${review['user_name'] ?? ''}';
    final date = DateTime.tryParse('${review['created_at']}')?.toLocal();
    final rating = (num.tryParse('${review['rating']}') ?? 0).toInt().clamp(
      0,
      5,
    );
    final comment = '${review['comment'] ?? ''}'.trim();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CachedAvatar(
            url: review['avatar_url']?.toString(),
            radius: 16,
            backgroundColor: cs.surfaceContainerHighest,
            name: name,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: name,
                        style: tt.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (date != null)
                        TextSpan(
                          text: ' · ${DateFormat('dd/MM/yyyy').format(date)}',
                          style: tt.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                if (comment.isNotEmpty)
                  Text(
                    comment,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: tt.bodyMedium,
                  ),
              ],
            ),
          ),
          Text(
            '★' * rating,
            semanticsLabel: '$rating/5',
            style: tt.labelLarge?.copyWith(color: context.tokens.streak),
          ),
        ],
      ),
    );
  }
}
