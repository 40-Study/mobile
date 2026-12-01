import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/student_profile.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_conversation_screen.dart';
import 'package:study/features/teacher/presentation/students/teacher_student_detail_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_empty_state.dart';
import 'package:study/theme/theme.dart';

import 'widgets/student_list_tile.dart';

class TeacherStudentsScreen extends StatefulWidget {
  const TeacherStudentsScreen({super.key, required this.api});
  final TeacherApi api;

  @override
  State<TeacherStudentsScreen> createState() => _TeacherStudentsScreenState();
}

class _TeacherStudentsScreenState extends State<TeacherStudentsScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String _classFilter = '';
  StudentStatus? _statusFilter;
  int _revision = 0;
  bool _busy = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<List<StudentProfile>> _loadStudents() async {
    final rows = await teacherAllPages(
      widget.api,
      '/teachers/me/students',
      'students',
    );
    return groupStudents(rows);
  }

  List<StudentProfile> _filteredStudents(List<StudentProfile> students) {
    return students.where((s) {
      // Filter theo search
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        if (!s.name.toLowerCase().contains(query)) return false;
      }
      // Filter theo lớp/khoá
      if (_classFilter.isNotEmpty) {
        final hasClass = s.courses.any(
          (c) => (c.className ?? c.courseName) == _classFilter,
        );
        if (!hasClass) return false;
      }
      // Filter theo trạng thái
      if (_statusFilter != null && s.status != _statusFilter) return false;
      return true;
    }).toList();
  }

  Future<void> _openDetail(
    StudentProfile student,
    List<StudentProfile> allFiltered,
  ) async {
    final index = allFiltered.indexWhere((s) => s.id == student.id);
    await teacherPush<void>(
      context,
      allFiltered.length > 1
          ? TeacherStudentPagerScreen(
              api: widget.api,
              students: allFiltered,
              initialIndex: index >= 0 ? index : 0,
            )
          : TeacherStudentDetailScreen(api: widget.api, student: student),
    );
  }

  Future<void> _openConversation(StudentProfile student) async {
    setState(() => _busy = true);
    try {
      final item = teacherMap(
        await widget.api.post(
          '/conversations/direct',
          data: {'user_id': student.id},
        ),
      );
      if (!mounted) return;
      await teacherPush<void>(
        context,
        TeacherConversationScreen(
          api: widget.api,
          conversationId: '${item['id']}',
          title: student.name,
        ),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(teacherErrorMessage(error))),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _refresh() async {
    setState(() => _revision++);
    await Future<void>.delayed(Duration.zero);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tra cứu học viên')),
      body: Column(
        children: [
          // Search + Filters
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              children: [
                // Search bar
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Tìm theo tên học viên...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    filled: true,
                    contentPadding: AppSpacing.paddingHorizontalLg,
                    border: OutlineInputBorder(
                      borderRadius: AppRadius.borderMd,
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (value) => setState(() => _searchQuery = value),
                ),
                AppSpacing.vGap8,
                // Filter row
                _FilterRow(
                  classFilter: _classFilter,
                  statusFilter: _statusFilter,
                  onClassFilterChanged: (v) =>
                      setState(() => _classFilter = v ?? ''),
                  onStatusFilterChanged: (v) =>
                      setState(() => _statusFilter = v),
                  loadClassOptions: () async {
                    final rows = await teacherAllPages(
                      widget.api,
                      '/teachers/me/students',
                      'students',
                    );
                    return courseFilterOptions(groupStudents(rows));
                  },
                ),
              ],
            ),
          ),
          // Student list
          Expanded(
            child: TeacherAsyncView<List<StudentProfile>>(
              key: ValueKey(_revision),
              load: _loadStudents,
              builder: (context, students) {
                final filtered = _filteredStudents(students);
                final hasFilters = _searchQuery.isNotEmpty ||
                    _classFilter.isNotEmpty ||
                    _statusFilter != null;

                if (filtered.isEmpty) {
                  return TeacherEmptyState(
                    icon:
                        hasFilters ? Icons.search_off : Icons.people_outline,
                    title: hasFilters
                        ? 'Không tìm thấy học viên'
                        : 'Chưa có học viên',
                    subtitle: hasFilters
                        ? 'Thử điều chỉnh bộ lọc'
                        : 'Học viên sẽ hiển thị khi bạn được phân công lớp',
                    actionLabel: hasFilters ? 'Xóa bộ lọc' : 'Tải lại',
                    onAction: hasFilters
                        ? () => setState(() {
                              _searchController.clear();
                              _searchQuery = '';
                              _classFilter = '';
                              _statusFilter = null;
                            })
                        : _refresh,
                  );
                }

                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length + 1,
                    separatorBuilder: (_, _) => AppSpacing.vGap12,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return _ResultCount(
                          count: filtered.length,
                          total: students.length,
                          hasFilters: hasFilters,
                        );
                      }
                      final student = filtered[index - 1];
                      return Opacity(
                        opacity: _busy ? 0.6 : 1.0,
                        child: AbsorbPointer(
                          absorbing: _busy,
                          child: StudentListTile(
                            name: student.name,
                            classes: student.classNames,
                            phone: student.parentPhone,
                            onMessage: () => _openConversation(student),
                            onTap: () => _openDetail(student, filtered),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterRow extends StatefulWidget {
  const _FilterRow({
    required this.classFilter,
    required this.statusFilter,
    required this.onClassFilterChanged,
    required this.onStatusFilterChanged,
    required this.loadClassOptions,
  });

  final String classFilter;
  final StudentStatus? statusFilter;
  final ValueChanged<String?> onClassFilterChanged;
  final ValueChanged<StudentStatus?> onStatusFilterChanged;
  final Future<List<String>> Function() loadClassOptions;

  @override
  State<_FilterRow> createState() => _FilterRowState();
}

class _FilterRowState extends State<_FilterRow> {
  List<String>? _classOptions;

  @override
  void initState() {
    super.initState();
    _loadOptions();
  }

  Future<void> _loadOptions() async {
    final options = await widget.loadClassOptions();
    if (mounted) setState(() => _classOptions = options);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Row(
      children: [
        // Class filter
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest,
              borderRadius: AppRadius.borderMd,
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: widget.classFilter.isEmpty ? null : widget.classFilter,
                hint: const Text('Tất cả lớp'),
                isExpanded: true,
                icon: const Icon(Icons.arrow_drop_down),
                items: [
                  const DropdownMenuItem(value: '', child: Text('Tất cả lớp')),
                  if (_classOptions != null)
                    ..._classOptions!.map(
                      (c) => DropdownMenuItem(value: c, child: Text(c)),
                    ),
                ],
                onChanged: widget.onClassFilterChanged,
              ),
            ),
          ),
        ),
        AppSpacing.hGap8,
        // Status filter
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest,
              borderRadius: AppRadius.borderMd,
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<StudentStatus?>(
                value: widget.statusFilter,
                hint: const Text('Trạng thái'),
                isExpanded: true,
                icon: const Icon(Icons.arrow_drop_down),
                items: const [
                  DropdownMenuItem(value: null, child: Text('Tất cả')),
                  DropdownMenuItem(
                    value: StudentStatus.active,
                    child: Text('Đang học'),
                  ),
                  DropdownMenuItem(
                    value: StudentStatus.graduated,
                    child: Text('Hoàn thành'),
                  ),
                  DropdownMenuItem(
                    value: StudentStatus.inactive,
                    child: Text('Ngừng học'),
                  ),
                ],
                onChanged: widget.onStatusFilterChanged,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ResultCount extends StatelessWidget {
  const _ResultCount({
    required this.count,
    required this.total,
    required this.hasFilters,
  });

  final int count;
  final int total;
  final bool hasFilters;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = hasFilters ? '$count / $total học viên' : '$total học viên';

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: cs.onSurfaceVariant,
            ),
      ),
    );
  }
}
