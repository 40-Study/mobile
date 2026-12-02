import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

import 'teacher_conversation_screen.dart';

/// Dòng phụ của một người trong danh bạ: vai trò · lớp/con.
String teacherContactSubtitle(AppLocalizations l10n, Map<String, dynamic> c) {
  if (c['kind'] == 'parent') {
    final children = teacherList(
      c,
      keys: const ['children'],
    ).map((e) => '${e['name'] ?? ''}').where((e) => e.isNotEmpty).join(', ');
    return children.isEmpty
        ? l10n.roleParent
        : l10n.teacherContactParentOf(children);
  }
  final classes = teacherList(c, keys: const ['contexts'])
      .map((e) => '${e['class_name'] ?? e['course_name'] ?? ''}')
      .where((e) => e.isNotEmpty)
      .toSet()
      .join(', ');
  return [l10n.roleStudent, if (classes.isNotEmpty) classes].join(' · ');
}

/// Chọn người nhắn: GET /teachers/me/contacts (cùng luật với guard tạo DM).
class TeacherContactPickerScreen extends StatefulWidget {
  const TeacherContactPickerScreen({super.key, required this.api});
  final TeacherApi api;
  @override
  State<TeacherContactPickerScreen> createState() =>
      _TeacherContactPickerScreenState();
}

class _TeacherContactPickerScreenState
    extends State<TeacherContactPickerScreen> {
  static const _kinds = ['all', 'student', 'parent'];
  bool busy = false;
  int revision = 0, kind = 0;
  String? selectedClass;
  String query = '';
  // Giữ danh sách lớp từ lần tải đầu để bộ lọc không mất khi đổi lớp
  List<Map<String, dynamic>> classes = const [];

  Future<Map<String, dynamic>> _load() async {
    final raw = teacherMap(
      await widget.api.get(
        '/teachers/me/contacts',
        query: {
          'kind': _kinds[kind],
          if (selectedClass != null) 'class_id': selectedClass,
        },
      ),
    );
    final found = teacherList(
      teacherMap(raw['filters']),
      keys: const ['classes'],
    );
    if (found.isNotEmpty && classes.isEmpty && mounted) {
      setState(() => classes = found);
    }
    return raw;
  }

  Future<void> _open(Map<String, dynamic> c) async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => busy = true);
    try {
      final item = teacherMap(
        await widget.api.post(
          '/conversations/direct',
          data: {'user_id': c['user_id']},
        ),
      );
      if (!mounted) return;
      await teacherPush<void>(
        context,
        TeacherConversationScreen(
          api: widget.api,
          conversationId: '${item['id']}',
          title: '${c['name'] ?? ''}',
          subtitle: teacherContactSubtitle(l10n, c),
        ),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(teacherErrorMessage(error, l10n: l10n))),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.teacherMessagesNew)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              0,
            ),
            child: TextField(
              decoration: InputDecoration(
                hintText: l10n.teacherContactSearch,
                prefixIcon: const Icon(Icons.search_rounded),
              ),
              onChanged: (v) => setState(() => query = v),
            ),
          ),
          TeacherFilterChips(
            labels: [l10n.all, l10n.roleStudent, l10n.roleParent],
            selected: kind,
            onSelected: (i) => setState(() {
              kind = i;
              revision++;
            }),
          ),
          if (classes.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                0,
              ),
              child: DropdownButtonFormField<String?>(
                isExpanded: true,
                initialValue: selectedClass,
                decoration: InputDecoration(
                  labelText: l10n.teacherLiveClassLabel,
                ),
                items: [
                  DropdownMenuItem<String?>(
                    child: Text(l10n.teacherContactAllClasses),
                  ),
                  for (final c in classes)
                    DropdownMenuItem<String?>(
                      value: '${c['id']}',
                      child: Text(
                        '${c['name'] ?? ''}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: busy
                    ? null
                    : (value) => setState(() {
                        selectedClass = value;
                        revision++;
                      }),
              ),
            ),
          Expanded(
            child: TeacherAsyncView<Map<String, dynamic>>(
              refreshToken: revision,
              loading: const TeacherListPlaceholder(),
              load: _load,
              builder: (context, raw) {
                final q = query.trim().toLowerCase();
                // Tìm theo tên trong danh bạ đã tải (tối đa 200 người)
                final contacts = teacherList(raw, keys: const ['contacts'])
                    .where(
                      (c) =>
                          q.isEmpty ||
                          '${c['name'] ?? ''} ${c['user_name'] ?? ''}'
                              .toLowerCase()
                              .contains(q),
                    )
                    .toList();
                if (contacts.isEmpty) {
                  return ListView(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.xxl),
                        child: AppStateView(
                          icon: Icons.person_search_outlined,
                          title: l10n.teacherContactEmpty,
                        ),
                      ),
                    ],
                  );
                }
                return ListView(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                  children: [
                    TeacherSection(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.sm,
                        AppSpacing.lg,
                        0,
                      ),
                      children: [
                        for (final c in contacts)
                          AppListRow(
                            key: Key('teacher_contact_${c['user_id']}'),
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.md,
                            ),
                            title: '${c['name'] ?? c['user_name'] ?? ''}',
                            subtitle: teacherContactSubtitle(l10n, c),
                            trailing: c['is_blocked'] == true
                                ? TeacherStatus(l10n.teacherContactBlocked)
                                : null,
                            showChevron: false,
                            onTap: busy || c['is_blocked'] == true
                                ? null
                                : () => _open(c),
                          ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
