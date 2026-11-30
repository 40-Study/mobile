import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_conversation_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/theme/theme.dart';
import 'package:url_launcher/url_launcher.dart';

import 'widgets/student_list_tile.dart';

/// Grouped student data - gộp các dòng có cùng student id.
class _GroupedStudent {
  _GroupedStudent({
    required this.id,
    required this.name,
    this.phone,
  });

  final String id;
  final String name;
  final String? phone;
  final List<String> classes = [];
}

class TeacherStudentsScreen extends StatefulWidget {
  const TeacherStudentsScreen({super.key, required this.api});
  final TeacherApi api;

  @override
  State<TeacherStudentsScreen> createState() => _TeacherStudentsScreenState();
}

class _TeacherStudentsScreenState extends State<TeacherStudentsScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  int _revision = 0;
  bool _busy = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Fetch all pages và group theo student id.
  Future<List<_GroupedStudent>> _loadStudents() async {
    final rows = await teacherAllPages(
      widget.api,
      '/teachers/me/students',
      'students',
    );

    // Group students by id để tránh duplicate
    final byId = <String, _GroupedStudent>{};
    for (final row in rows) {
      final id = row['id']?.toString() ?? '';
      if (id.isEmpty) continue;

      var student = byId[id];
      if (student == null) {
        student = _GroupedStudent(
          id: id,
          name: row['name']?.toString() ??
              row['full_name']?.toString() ??
              'Học viên',
          phone: row['parent_phone']?.toString() ?? row['phone']?.toString(),
        );
        byId[id] = student;
      }

      // Collect class/course names
      final className = row['class_name']?.toString();
      final courseName = row['course_name']?.toString();
      final displayName = className ?? courseName;
      if (displayName != null &&
          displayName.isNotEmpty &&
          !student.classes.contains(displayName)) {
        student.classes.add(displayName);
      }
    }

    final result = byId.values.toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    return result;
  }

  List<_GroupedStudent> _filteredStudents(List<_GroupedStudent> students) {
    if (_searchQuery.isEmpty) return students;
    final query = _searchQuery.toLowerCase();
    return students
        .where((s) => s.name.toLowerCase().contains(query))
        .toList();
  }

  Future<void> _openConversation(_GroupedStudent student) async {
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
    // Tăng revision để TeacherAsyncView reload
    setState(() => _revision++);
    // Đợi frame để TeacherAsyncView start load
    await Future<void>.delayed(Duration.zero);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tra cứu học viên')),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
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
          ),
          // Student list
          Expanded(
            child: TeacherAsyncView<List<_GroupedStudent>>(
              key: ValueKey(_revision),
              load: _loadStudents,
              builder: (context, students) {
                final filtered = _filteredStudents(students);
                if (filtered.isEmpty) {
                  return TeacherEmptyState(
                    icon: _searchQuery.isNotEmpty
                        ? Icons.search_off
                        : Icons.people_outline,
                    title: _searchQuery.isNotEmpty
                        ? 'Không tìm thấy học viên'
                        : 'Chưa có học viên',
                    subtitle: _searchQuery.isNotEmpty
                        ? 'Thử từ khóa khác'
                        : 'Học viên sẽ hiển thị khi bạn được phân công lớp',
                    actionLabel: 'Tải lại',
                    onAction: _refresh,
                  );
                }

                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => AppSpacing.vGap12,
                    itemBuilder: (context, index) {
                      final student = filtered[index];
                      return Opacity(
                        opacity: _busy ? 0.6 : 1.0,
                        child: AbsorbPointer(
                          absorbing: _busy,
                          child: StudentListTile(
                            name: student.name,
                            classes: student.classes,
                            phone: student.phone,
                            onMessage: () => _openConversation(student),
                            onTap: () => _showStudentActions(context, student),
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

  void _showStudentActions(BuildContext context, _GroupedStudent student) {
    final cs = Theme.of(context).colorScheme;
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: AppSpacing.paddingLg,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: cs.primaryContainer,
                    child: Text(
                      _initials(student.name),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: cs.onPrimaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                  AppSpacing.hGap12,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          student.name,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                        if (student.classes.isNotEmpty)
                          Text(
                            student.classes.join(', '),
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: cs.onSurfaceVariant),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              AppSpacing.vGap24,
              // Actions
              ListTile(
                leading: const Icon(Icons.message_outlined),
                title: const Text('Nhắn tin'),
                onTap: () {
                  Navigator.pop(context);
                  _openConversation(student);
                },
              ),
              if (student.phone != null && student.phone!.isNotEmpty)
                ListTile(
                  leading: const Icon(Icons.phone_outlined),
                  title: const Text('Gọi phụ huynh'),
                  subtitle: Text(student.phone!),
                  onTap: () async {
                    Navigator.pop(context);
                    final phoneNumber =
                        student.phone!.replaceAll(RegExp(r'\s+'), '');
                    final uri = Uri(scheme: 'tel', path: phoneNumber);
                    if (await canLaunchUrl(uri)) {
                      await launchUrl(uri);
                    }
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _initials(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '?';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
