import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_cubit.dart';
import 'package:study/features/parent/data/models/parent_course_recommendation_models.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';
import 'package:study/features/parent/presentation/learning/course_detail/parent_course_detail_screen.dart';
import 'package:study/features/parent/presentation/learning/widgets/learning_rows.dart';
import 'package:study/features/parent/presentation/payment/widgets/payment_formatters.dart';
import 'package:study/features/parent/presentation/widgets/parent_api_error_message.dart';
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';
import 'package:study/features/parent/repository/parent_learning_repository_impl.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

enum _PriceFilter { all, free }

/// Khoá học gợi ý cho con đang chọn: dòng phẳng, giá bên phải, chạm mở
/// chi tiết khoá. Phụ huynh không mua ở đây (backend chặn).
///
/// Con lấy từ [ParentChildScopeCubit] (đổi con → tải lại); không có cubit
/// thì dùng [childId].
class ParentRecommendedCoursesScreen extends StatefulWidget {
  const ParentRecommendedCoursesScreen({
    super.key,
    this.childId,
    this.childName,
    this.className,
    this.repository,
  });

  final String? childId;
  final String? childName;
  // Giữ để tương thích call site cũ; màn mới không hiện lớp
  final String? className;
  final ParentLearningRepository? repository;

  @override
  State<ParentRecommendedCoursesScreen> createState() =>
      _ParentRecommendedCoursesScreenState();
}

class _ParentRecommendedCoursesScreenState
    extends State<ParentRecommendedCoursesScreen> {
  late final ParentLearningRepository _repo;
  ParentChildScopeCubit? _scope;
  String? _childId;
  List<ParentRecommendedCourseItem> _courses = [];
  bool _isLoading = true;
  Object? _error;
  int _session = 0;
  _PriceFilter _filter = _PriceFilter.all;

  @override
  void initState() {
    super.initState();
    _repo =
        widget.repository ??
        (diContainer.isRegistered<ParentLearningRepository>()
            ? diContainer<ParentLearningRepository>()
            : ParentLearningRepositoryImpl(
                apiClient: diContainer.isRegistered<ParentHomeApiClient>()
                    ? diContainer<ParentHomeApiClient>()
                    : null,
              ));
    _scope = context.read<ParentChildScopeCubit?>();
    _childId = _scope?.state.singleChildId ?? widget.childId;
    _load();
  }

  Future<void> _load() async {
    final session = ++_session;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    final childId = _childId;
    if (childId == null || childId.isEmpty) {
      setState(() {
        _courses = [];
        _isLoading = false;
      });
      return;
    }
    try {
      final items = await _repo.getRecommendedCourses(childId);
      if (!mounted || session != _session) return;
      setState(() {
        _courses = items;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted || session != _session) return;
      setState(() {
        _error = e;
        _isLoading = false;
      });
    }
  }

  void _onScopeChanged(ParentChildScopeState scope) {
    final id = scope.singleChildId;
    if (id == null || id == _childId) return;
    _childId = id;
    _filter = _PriceFilter.all;
    _load();
  }

  String get _childName =>
      _scope?.state.childById(_childId)?.name ??
      widget.childName ??
      AppLocalizations.of(context)!.parentChildDefaultName;

  void _openCourse(ParentRecommendedCourseItem course) {
    Navigator.of(context).push<void>(
      parentScopedRoute<void>(
        context,
        (_) => ParentCourseDetailScreen(
          courseId: course.id,
          childId: _childId,
          childName: _childName,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scaffold = Scaffold(
      appBar: AppBar(
        title: Text(l10n.parentLearnRecommendedTitle),
        bottom: _scope == null ? null : const ParentChildBar(),
      ),
      body: _buildBody(context, l10n),
    );
    final scope = _scope;
    if (scope == null) return scaffold;
    return BlocListener<ParentChildScopeCubit, ParentChildScopeState>(
      bloc: scope,
      listenWhen: (a, b) => a.singleChildId != b.singleChildId,
      listener: (_, s) => _onScopeChanged(s),
      child: scaffold,
    );
  }

  Widget _buildBody(BuildContext context, AppLocalizations l10n) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_error case final error?) {
      return AppStateView(
        icon: Icons.cloud_off_rounded,
        isError: true,
        title: parentApiErrorMessage(l10n, error),
        actionLabel: l10n.tryAgainButton,
        onAction: _load,
      );
    }
    // API trả rỗng => empty state, không dựng banner mẫu
    if (_courses.isEmpty) {
      return RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            AppStateView(
              icon: Icons.menu_book_outlined,
              title: l10n.parentRecommendedEmptyTitle(_childName),
              message: l10n.parentRecommendedEmptyMessage,
            ),
          ],
        ),
      );
    }
    final isPreview = _courses.every((c) => c.isPreview);
    final hasFree = _courses.any((c) => c.isFree);
    final courses = _filter == _PriceFilter.free
        ? _courses.where((c) => c.isFree).toList()
        : _courses;
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: [
          if (isPreview) LearningMutedLine(l10n.parentPreviewDataDefault),
          // Một câu nói lý do gợi ý
          LearningMutedLine(
            isPreview
                ? l10n.parentRecommendedSkillSubtitle
                : l10n.parentRecommendedRuleSubtitle,
          ),
          if (hasFree)
            LearningFilterChips<_PriceFilter>(
              values: _PriceFilter.values,
              selected: _filter,
              labelOf: (f) => switch (f) {
                _PriceFilter.all => l10n.parentHomeworkFilterAll,
                _PriceFilter.free => l10n.parentRecommendedFree,
              },
              onSelected: (f) => setState(() => _filter = f),
            ),
          for (final (i, course) in courses.indexed) ...[
            if (i > 0) const LearningRowDivider(),
            _CourseRow(course: course, onTap: () => _openCourse(course)),
          ],
        ],
      ),
    );
  }
}

/// Dòng khoá gợi ý: tên, số bài · giảng viên, lý do; giá bên phải.
class _CourseRow extends StatelessWidget {
  const _CourseRow({required this.course, required this.onTap});

  final ParentRecommendedCourseItem course;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final lessons = course.totalLessons;
    final meta = [
      if (lessons != null && lessons > 0)
        l10n.parentRecommendedLessons(lessons),
      if ((course.teacherName ?? '').isNotEmpty) course.teacherName!,
    ].join(' · ');
    final price = course.isFree || course.tuitionFee <= 0
        ? l10n.parentRecommendedFree
        : formatVnd(course.tuitionFee);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(course.title, style: tt.titleSmall),
                  if (meta.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      meta,
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                  if (course.reasonDescription.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      course.reasonDescription,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              price,
              style: tt.titleSmall?.copyWith(
                color: cs.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
