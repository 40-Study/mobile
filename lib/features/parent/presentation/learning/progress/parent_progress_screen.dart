import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_cubit.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/data/models/parent_course_progress_model.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';
import 'package:study/features/parent/presentation/learning/course_detail/parent_course_detail_screen.dart';
import 'package:study/features/parent/presentation/learning/recommended_courses/parent_recommended_courses_screen.dart';
import 'package:study/features/parent/presentation/learning/widgets/learning_rows.dart';
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';
import 'package:study/features/parent/presentation/widgets/parent_section.dart';
import 'package:study/features/parent/presentation/widgets/parent_status_row.dart';
import 'package:study/features/parent/presentation/widgets/parent_summary_block.dart';
import 'package:study/features/parent/presentation/widgets/parent_tab_hero.dart';
import 'package:study/features/parent/presentation/widgets/parent_theme.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';
import 'package:study/features/parent/repository/parent_learning_repository_impl.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

enum _CourseFilter { all, studying, completed }

/// Tiến độ khoá học của con đang chọn: 1 dải số liệu, mỗi khoá 1 khối phẳng.
///
/// Con lấy từ [ParentChildScopeCubit] (đổi con → tải lại); không có cubit
/// thì dùng [initialChildId] hoặc con đầu tiên.
class ParentProgressScreen extends StatefulWidget {
  const ParentProgressScreen({super.key, this.initialChildId, this.repository});

  final String? initialChildId;
  final ParentLearningRepository? repository;

  @override
  State<ParentProgressScreen> createState() => _ParentProgressScreenState();
}

class _ParentProgressScreenState extends State<ParentProgressScreen> {
  late final ParentLearningRepository _repo;
  ParentChildScopeCubit? _scope;

  bool _isLoading = true;
  List<FamilyScopeChild> _children = [];
  String? _childId;
  ParentProgressScreenData? _data;
  // Lỗi API tách riêng, không hiển thị như tổng quan rỗng
  String? _errorMessage;
  int _session = 0;
  _CourseFilter _filter = _CourseFilter.all;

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
    _childId = _scope?.state.singleChildId ?? widget.initialChildId;
    _load();
  }

  // Chỉ phiên tải mới nhất được ghi state, chống response cũ khi đổi con
  bool _isCurrent(int session) => mounted && session == _session;

  bool get _hasChild =>
      _childId != null && _childId!.isNotEmpty ||
      (_scope?.state.hasChildren ?? _children.isNotEmpty);

  Future<void> _load() async {
    final session = ++_session;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      // Xoá data con cũ để không hiện dưới tên con mới
      _data = null;
    });
    try {
      if (_scope == null && _childId == null) {
        _children = await _repo.getChildren();
        if (!_isCurrent(session)) return;
        _childId = _children.firstOrNull?.id;
      }
      final childId = _childId;
      // Chưa liên kết con => không gọi API với id rỗng
      if (childId == null || childId.isEmpty) {
        setState(() => _isLoading = false);
        return;
      }
      final data = await _repo.getProgressOverview(childId);
      if (!_isCurrent(session)) return;
      setState(() {
        _data = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!_isCurrent(session)) return;
      setState(() {
        _errorMessage = _formatError(e);
        _isLoading = false;
      });
    }
  }

  void _onScopeChanged(ParentChildScopeState scope) {
    final id = scope.singleChildId;
    if (id == null || id == _childId) return;
    _childId = id;
    _load();
  }

  String _formatError(Object error) {
    final l10n = AppLocalizations.of(context)!;
    if (error is TimeoutException) return l10n.parentProgressTimeout;
    if (error is DioException) {
      final code = error.response?.statusCode;
      if (code == 403) return l10n.parentProgressForbidden;
      if (code == 404) return l10n.parentProgressChildNotFound;
    }
    return l10n.parentProgressLoadFailed;
  }

  String get _childName {
    final scoped = _scope?.state.childById(_childId)?.name;
    if (scoped != null) return scoped;
    for (final c in _children) {
      if (c.id == _childId) return c.name;
    }
    return AppLocalizations.of(context)!.parentChildDefaultName;
  }

  void _openCourse(ParentCourseProgressItem course) {
    Navigator.of(context).push<void>(
      parentScopedRoute<void>(
        context,
        (_) => ParentCourseDetailScreen(
          courseId: course.courseId,
          childId: _childId,
          childName: _childName,
        ),
      ),
    );
  }

  void _openRecommended() {
    final childId = _childId;
    if (childId == null) return;
    Navigator.of(context).push<void>(
      parentScopedRoute<void>(
        context,
        (_) => ParentRecommendedCoursesScreen(
          childId: childId,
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
        title: Text(l10n.parentProgressTitle),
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
    if (_errorMessage case final message?) {
      return AppStateView(
        icon: Icons.cloud_off_rounded,
        isError: true,
        title: l10n.parentProgressLoadFailedTitle,
        message: message,
        actionLabel: l10n.tryAgainButton,
        onAction: _load,
      );
    }
    if (!_hasChild) {
      return AppStateView(
        icon: Icons.family_restroom_rounded,
        title: l10n.parentProgressNoChildTitle,
        message: l10n.parentProgressNoChildMessage,
      );
    }
    final data = _data;
    if (data == null) {
      return AppStateView(
        icon: Icons.insights_outlined,
        title: l10n.parentProgressNoData,
        message: l10n.parentProgressNoDataMessage,
      );
    }
    final courses = data.courses.where((c) {
      return switch (_filter) {
        _CourseFilter.all => true,
        _CourseFilter.studying => !c.isCompleted,
        _CourseFilter.completed => c.isCompleted,
      };
    }).toList();
    final total = data.totalCourseCount ?? 0;
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: [
          if (data.isPreview) LearningMutedLine(l10n.parentPreviewDataDefault),
          _Overview(overview: data.overview, childName: _childName),
          if (data.courses.isEmpty)
            AppStateView(
              icon: Icons.menu_book_outlined,
              title: l10n.parentProgressNoCourses,
              message: l10n.parentProgressNoCoursesBody(_childName),
              actionLabel: data.isPreview
                  ? null
                  : l10n.parentLearnViewSuggested,
              onAction: data.isPreview ? null : _openRecommended,
            )
          else ...[
            LearningFilterChips<_CourseFilter>(
              values: _CourseFilter.values,
              selected: _filter,
              labelOf: (f) => switch (f) {
                _CourseFilter.all => l10n.parentHomeworkFilterAll,
                _CourseFilter.studying => l10n.parentCourseStudying,
                _CourseFilter.completed => l10n.parentHomeworkStatusCompleted,
              },
              onSelected: (f) => setState(() => _filter = f),
            ),
            if (courses.isEmpty)
              LearningMutedLine(l10n.parentHomeworkEmptyFilterMessage)
            else
              ParentStatusRows(
                children: [
                  for (final course in courses)
                    _CourseBlock(
                      course: course,
                      // Course id preview là id mẫu → không mở chi tiết
                      onTap: data.isPreview ? null : () => _openCourse(course),
                    ),
                ],
              ),
            // Báo rõ khi danh sách bị cắt so với total
            if (total > data.courses.length)
              LearningMutedLine(
                l10n.parentProgressShowingCourses(data.courses.length, total),
              ),
          ],
          if (data.homeroomNote case final note?) ...[
            ParentSectionHeader(l10n.parentLearnHomeroomNote),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: kParentSectionHPadding,
              ),
              child: Text(
                note.content,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Khối tóm tắt: tên con, dòng đang học/hoàn thành, tiến độ TB · số khoá.
class _Overview extends StatelessWidget {
  const _Overview({required this.overview, required this.childName});

  final ParentProgressOverviewModel overview;
  final String childName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final average = overview.averageProgressPercent;
    // Bộ đếm chỉ trên phần đã tải => ghi rõ phạm vi
    final scope = overview.isPartial
        ? l10n.parentProgressLoadedScope(
            overview.loadedCourseCount ?? 0,
            overview.activeCourseCount,
          )
        : '';
    return ParentSummaryBlock(
      title: childName,
      subtitle:
          scope +
          l10n.parentProgressStudyingCompleted(
            overview.studyingCourseCount,
            overview.completedCourseCount,
          ),
      stats: [
        // null = chưa có khoá để tính; 0% vẫn là số thật
        ParentSummaryStat(
          value: average == null ? null : '${(average * 100).round()}%',
          label: l10n.parentLearnStatAverage,
        ),
        ParentSummaryStat(
          value: '${overview.activeCourseCount}',
          label: l10n.parentLearnStatEnrolled,
        ),
      ],
    );
  }
}

/// Khối phẳng 1 khoá: tên + giảng viên, thanh tiến độ, ghi chú/cảnh báo.
class _CourseBlock extends StatelessWidget {
  const _CourseBlock({required this.course, this.onTap});

  final ParentCourseProgressItem course;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final done = course.completedSessions;
    final total = course.totalSessions;
    final meta = [
      if (course.teacherName.isNotEmpty) course.teacherName,
      if (done != null && total != null && total > 0)
        '$done/$total ${l10n.parentLearnStatSessions}',
      ?course.remainingSessionsText,
    ].join(' · ');
    final tone = course.isCompleted
        ? ParentTone.success
        : course.warningNote != null
        ? ParentTone.warning
        : ParentTone.info;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: kParentSectionHPadding,
          vertical: 10,
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 4,
                decoration: BoxDecoration(
                  color: tone.barColor(context),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: _content(context, l10n, tt, cs, meta)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _content(
    BuildContext context,
    AppLocalizations l10n,
    TextTheme tt,
    ColorScheme cs,
    String meta,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                course.courseName.isEmpty
                    ? l10n.parentCourseDefaultName
                    : course.courseName,
                style: tt.bodyMedium?.copyWith(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (onTap != null)
              Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
          ],
        ),
        if (meta.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(meta, style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
        ],
        const SizedBox(height: AppSpacing.sm),
        LearningProgressLine(value: course.progressPercent),
        if (course.progressNote case final note?) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(note, style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
        ],
        if (course.warningNote case final warning?) ...[
          const SizedBox(height: AppSpacing.xs),
          LearningStatusText(label: warning, tone: LearningTone.warning),
        ],
        if (course.certificateText case final cert?) ...[
          const SizedBox(height: AppSpacing.xs),
          LearningStatusText(label: cert, tone: LearningTone.success),
        ],
      ],
    );
  }
}
