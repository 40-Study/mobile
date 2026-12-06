import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/teacher/bloc/courses/teacher_courses_cubit.dart';
import 'package:study/features/teacher/data/course_rules.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_contests_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_load_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/repository/teacher_course_repository.dart';
import 'package:study/features/teacher/repository/teacher_course_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/widgets/empty_state.dart';

import '../widgets/teacher_ui.dart';
import 'course_detail_screen.dart';
import 'widgets/teacher_course_card.dart';

class TeacherCoursesScreen extends StatelessWidget {
  const TeacherCoursesScreen({super.key, this.api});
  final TeacherApi? api;
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => TeacherCoursesCubit(
      courses: teacherRepo<TeacherCourseRepository>(
        api,
        TeacherCourseRepositoryImpl.new,
      ),
    )..load(),
    child: _TeacherCoursesView(api: api),
  );
}

class _TeacherCoursesView extends StatefulWidget {
  const _TeacherCoursesView({this.api});
  final TeacherApi? api;
  @override
  State<_TeacherCoursesView> createState() => _TeacherCoursesViewState();
}

class _TeacherCoursesViewState extends State<_TeacherCoursesView> {
  // Màn con (cuộc thi, chi tiết khoá) cần TeacherApi; lấy từ DI/tham số
  late final TeacherApi _api = teacherRepo<TeacherApi>(widget.api, (a) => a);
  final _search = TextEditingController();
  final _scroll = ScrollController();
  static const _statuses = [
    '',
    'draft',
    'pending_review',
    'published',
    'rejected',
    'archived',
  ];
  bool _moneyHidden = true;
  TeacherCoursesCubit get _cubit => context.read<TeacherCoursesCubit>();
  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  // Đổi bộ lọc → về đầu danh sách
  void _toTop() {
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _searchNow() {
    _toTop();
    _cubit.search(_search.text);
  }

  Future<void> _open(Widget page) async {
    await teacherPush<Object?>(context, page);
    if (mounted) await _cubit.refresh();
  }

  void _clearFilters() {
    _search.clear();
    _toTop();
    _cubit.clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Tiêu đề "Khoá học" đã có ở TeacherTopBar của shell → không lặp AppBar
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              AppSpacing.sm,
              AppSpacing.screenPadding,
              AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Mobile chỉ xem khoá học: tạo/sửa/upload video làm trên web
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.teacherCoursesEditOnWeb,
                        key: const Key('teacher_courses_edit_on_web'),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    OutlinedButton(
                      onPressed: () => _open(TeacherContestsScreen(api: _api)),
                      child: Text(l10n.teacherDrawerContests),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _search,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => _searchNow(),
                        decoration: InputDecoration(
                          labelText: l10n.teacherCoursesSearchLabel,
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: IconButton(
                            tooltip: l10n.drawerSearch,
                            onPressed: _searchNow,
                            icon: const Icon(Icons.arrow_forward),
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: _moneyHidden
                          ? l10n.teacherMoneyShow
                          : l10n.teacherMoneyHide,
                      onPressed: () =>
                          setState(() => _moneyHidden = !_moneyHidden),
                      icon: Icon(
                        _moneyHidden
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.reload,
                      onPressed: _cubit.refresh,
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Chip đầu "Tất cả" = không lọc status
          BlocSelector<TeacherCoursesCubit, TeacherCoursesState, String>(
            selector: (state) => state.status,
            builder: (context, status) => TeacherFilterChips(
              labels: [
                l10n.all,
                for (final status in _statuses.skip(1))
                  teacherCourseStatus(status, l10n: l10n),
              ],
              selected: _statuses.indexOf(status),
              onSelected: (index) {
                _toTop();
                _cubit.setStatus(_statuses[index]);
              },
            ),
          ),
          Expanded(
            child: BlocBuilder<TeacherCoursesCubit, TeacherCoursesState>(
              builder: (context, state) => TeacherLoadView<TeacherCoursePage>(
                state: state.load,
                onRetry: _cubit.load,
                loading: const TeacherListPlaceholder(),
                builder: (context, data) =>
                    _list(context, state, data.items, state.total),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _list(
    BuildContext context,
    TeacherCoursesState state,
    List<Map<String, dynamic>> courses,
    int total,
  ) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final filtered = state.filtered;
    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenPadding,
        AppSpacing.sm,
        AppSpacing.screenPadding,
        104,
      ),
      itemCount: courses.isEmpty ? 1 : courses.length + 2,
      itemBuilder: (context, index) {
        if (courses.isEmpty) {
          return EmptyState(
            style: EmptyStateStyle.inline,
            title: filtered
                ? l10n.teacherCoursesEmptyFilteredTitle
                : l10n.teacherCoursesEmptyTitle,
            message: filtered
                ? l10n.teacherCoursesEmptyFilteredMessage
                : l10n.teacherCoursesEditOnWeb,
            actionLabel: filtered ? l10n.teacherCoursesClearFilters : null,
            onAction: filtered ? _clearFilters : null,
          );
        }
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Text(
              l10n.teacherCoursesTotalPersonal(total),
              style: theme.textTheme.labelLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          );
        }
        if (index == courses.length + 1) {
          return Padding(
            padding: const EdgeInsets.only(top: AppSpacing.md),
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                TextButton(
                  onPressed: state.hasPrevious ? _cubit.previousPage : null,
                  child: Text(l10n.teacherPreviousPage),
                ),
                Text(
                  l10n.teacherPage('${state.page}/${state.pageCount}'),
                  textAlign: TextAlign.center,
                ),
                TextButton(
                  onPressed: state.hasNext ? _cubit.nextPage : null,
                  child: Text(l10n.teacherNextPage),
                ),
              ],
            ),
          );
        }
        final item = courses[index - 1];
        return TeacherCourseCard(
          course: item,
          moneyHidden: _moneyHidden,
          onTap: () => _open(
            TeacherCourseDetailScreen(api: _api, courseId: '${item['id']}'),
          ),
        );
      },
    );
  }
}
