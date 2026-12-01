import 'package:flutter/material.dart';
import 'package:study/utils/string_resources.dart';
import 'package:study/features/teacher/data/course_rules.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/theme/theme.dart';
import 'package:study/widgets/empty_state.dart';

import 'course_detail_screen.dart';
import 'widgets/teacher_course_card.dart';

class TeacherCoursesScreen extends StatefulWidget {
  const TeacherCoursesScreen({super.key, this.api});
  final TeacherApi? api;
  @override
  State<TeacherCoursesScreen> createState() => _TeacherCoursesScreenState();
}

class _TeacherCoursesScreenState extends State<TeacherCoursesScreen> {
  late final TeacherApi _api = widget.api ?? TeacherApi();
  final _search = TextEditingController();
  final _scroll = ScrollController();
  String _status = '';
  int _page = 1;
  int _generation = 0;
  bool _showSearch = false;
  bool _showFilters = false;
  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _reload({bool reset = false}) => setState(() {
    if (reset) {
      _page = 1;
      if (_scroll.hasClients) _scroll.jumpTo(0);
    }
    _generation++;
  });
  Future<void> _open(Widget page) async {
    await teacherPush<Object?>(context, page);
    if (mounted) _reload();
  }

  void _clearFilters() {
    _search.clear();
    _status = '';
    _reload(reset: true);
  }

  bool get _hasActiveFilters =>
      _status.isNotEmpty || _search.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          context.l10n.teacherNavCourses,
          style: theme.textTheme.titleMedium,
        ),
        actions: [
          IconButton(
            tooltip: context.l10n.drawerSearch,
            onPressed: () => setState(() => _showSearch = !_showSearch),
            icon: Icon(_showSearch ? Icons.search_off : Icons.search),
          ),
          IconButton(
            tooltip: 'Bộ lọc',
            onPressed: () => setState(() => _showFilters = !_showFilters),
            icon: Badge(
              isLabelVisible: _status.isNotEmpty,
              child: Icon(
                _showFilters ? Icons.filter_list_off : Icons.filter_list,
              ),
            ),
          ),
          IconButton(
            tooltip: context.l10n.reload,
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar - collapsible
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            child: _showSearch
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screenPadding,
                      AppSpacing.sm,
                      AppSpacing.screenPadding,
                      AppSpacing.sm,
                    ),
                    child: TextField(
                      controller: _search,
                      autofocus: true,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => _reload(reset: true),
                      decoration: InputDecoration(
                        hintText: 'Tìm khóa học của tôi...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _search.text.isNotEmpty
                            ? IconButton(
                                tooltip: context.l10n.teacherDelete,
                                onPressed: () {
                                  _search.clear();
                                  _reload(reset: true);
                                },
                                icon: const Icon(Icons.clear),
                              )
                            : null,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          // Filter chips - collapsible
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            child: _showFilters
                ? SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screenPadding,
                      AppSpacing.xs,
                      AppSpacing.screenPadding,
                      AppSpacing.sm,
                    ),
                    child: Row(
                      children: [
                        for (final status in [
                          '',
                          'draft',
                          'pending_review',
                          'published',
                          'rejected',
                          'archived',
                        ])
                          Padding(
                            padding: const EdgeInsets.only(
                              right: AppSpacing.sm,
                            ),
                            child: ChoiceChip(
                              label: Text(
                                status.isEmpty
                                    ? context.l10n.all
                                    : teacherCourseStatus(status),
                              ),
                              selected: _status == status,
                              onSelected: (_) {
                                _status = status;
                                _reload(reset: true);
                              },
                            ),
                          ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          Expanded(
            child: TeacherAsyncView<dynamic>(
              refreshToken: _generation,
              loading: const TeacherListPlaceholder(),
              load: () => _api.get(
                '/courses/mine',
                query: {
                  'status': _status,
                  'keyword': _search.text.trim(),
                  'page': _page,
                  'page_size': 20,
                },
              ),
              builder: (context, raw) {
                final data = teacherMap(raw),
                    courses = teacherList(raw, keys: const ['courses']);
                final total =
                    int.tryParse('${data['total']}') ?? courses.length;
                final filtered = _hasActiveFilters;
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
                    if (courses.isEmpty)
                      return EmptyState(
                        style: EmptyStateStyle.inline,
                        title: filtered
                            ? context.l10n.teacherCoursesEmptyFilteredTitle
                            : 'Chưa có khóa học',
                        message: filtered
                            ? context.l10n.teacherCoursesEmptyFilteredMessage
                            : 'Tạo khóa học trên web để bắt đầu. Khóa học luôn thuộc tài khoản cá nhân.',
                        actionLabel: filtered
                            ? context.l10n.teacherCoursesClearFilters
                            : null,
                        onAction: filtered ? _clearFilters : null,
                      );
                    if (index == 0)
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: Text(
                          context.l10n.teacherCoursesTotalPersonal(total),
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      );
                    if (index == courses.length + 1)
                      return Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.md),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              tooltip: context.l10n.teacherPreviousPage,
                              onPressed: _page > 1
                                  ? () {
                                      _page--;
                                      _reload();
                                    }
                                  : null,
                              icon: const Icon(Icons.chevron_left),
                            ),
                            Flexible(
                              child: Text(
                                context.l10n.teacherCoursesPageSummary(
                                  _page,
                                  total,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            IconButton(
                              tooltip: context.l10n.teacherNextPage,
                              onPressed: _page * 20 < total
                                  ? () {
                                      _page++;
                                      _reload();
                                    }
                                  : null,
                              icon: const Icon(Icons.chevron_right),
                            ),
                          ],
                        ),
                      );
                    final item = courses[index - 1];
                    return TeacherCourseCard(
                      course: item,
                      onTap: () => _open(
                        TeacherCourseDetailScreen(
                          api: _api,
                          courseId: '${item['id']}',
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
