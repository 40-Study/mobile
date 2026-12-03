import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/course_rules.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_contests_screen.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_video_upload_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/widgets/empty_state.dart';

import 'course_detail_screen.dart';
import 'course_metadata_editor.dart';
import '../widgets/teacher_ui.dart';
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
  static const _statuses = [
    '',
    'draft',
    'pending_review',
    'published',
    'rejected',
    'archived',
  ];
  bool _moneyHidden = true;
  int _page = 1;
  int _generation = 0;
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

  Future<void> _create() async {
    final l10n = AppLocalizations.of(context)!;
    final kind = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(l10n.teacherCoursesCreate),
              onTap: () => Navigator.pop(context, 'course'),
            ),
            ListTile(
              title: Text(l10n.teacherContentVideo),
              onTap: () => Navigator.pop(context, 'video'),
            ),
            ListTile(
              title: Text(l10n.teacherDrawerContests),
              onTap: () => Navigator.pop(context, 'contest'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || kind == null) return;
    await _open(switch (kind) {
      'video' => TeacherVideoUploadScreen(api: _api),
      'contest' => TeacherContestEditor(api: _api),
      _ => CourseMetadataEditor(api: _api),
    });
  }

  void _clearFilters() {
    _search.clear();
    _status = '';
    _reload(reset: true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () =>
                            _open(TeacherVideoUploadScreen(api: _api)),
                        child: Text(l10n.teacherContentVideo),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () =>
                            _open(TeacherContestsScreen(api: _api)),
                        child: Text(l10n.teacherDrawerContests),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _create,
                        child: Text(l10n.teacherCreateShort),
                      ),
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
                        onSubmitted: (_) => _reload(reset: true),
                        decoration: InputDecoration(
                          labelText: l10n.teacherCoursesSearchLabel,
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: IconButton(
                            tooltip: l10n.drawerSearch,
                            onPressed: () => _reload(reset: true),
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
                      onPressed: _reload,
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Chip đầu "Tất cả" = không lọc status
          TeacherFilterChips(
            labels: [
              l10n.all,
              for (final status in _statuses.skip(1))
                teacherCourseStatus(status, l10n: l10n),
            ],
            selected: _statuses.indexOf(_status),
            onSelected: (index) {
              _status = _statuses[index];
              _reload(reset: true);
            },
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
                final filtered =
                    _status.isNotEmpty || _search.text.trim().isNotEmpty;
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
                            : l10n.teacherCoursesEmptyMessage,
                        actionLabel: filtered
                            ? l10n.teacherCoursesClearFilters
                            : l10n.teacherCoursesCreateFirst,
                        onAction: filtered
                            ? _clearFilters
                            : () => _open(CourseMetadataEditor(api: _api)),
                      );
                    }
                    if (index == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: Text(
                          l10n.teacherCoursesTotalPersonal(total),
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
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
                              child: Text(l10n.teacherPreviousPage),
                              onPressed: _page > 1
                                  ? () {
                                      _page--;
                                      _reload();
                                    }
                                  : null,
                            ),
                            Text(
                              l10n.teacherPage('$_page/${(total / 20).ceil()}'),
                              textAlign: TextAlign.center,
                            ),
                            TextButton(
                              child: Text(l10n.teacherNextPage),
                              onPressed: _page * 20 < total
                                  ? () {
                                      _page++;
                                      _reload();
                                    }
                                  : null,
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
