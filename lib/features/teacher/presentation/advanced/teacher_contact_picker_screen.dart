import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/messaging/teacher_contacts_cubit.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_load_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/repository/teacher_messaging_repository.dart';
import 'package:study/features/teacher/repository/teacher_messaging_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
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
  late final _repo = teacherRepo<TeacherMessagingRepository>(
    widget.api,
    TeacherMessagingRepositoryImpl.new,
  );
  late final _cubit = TeacherContactsCubit(messaging: _repo)..load();
  bool busy = false;
  // Tìm theo tên trong danh bạ đã tải (UI thuần)
  String query = '';

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  // Một hành động → gọi repository trực tiếp, khoá dòng bằng cờ cục bộ
  Future<void> _open(Map<String, dynamic> c) async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => busy = true);
    final result = await _repo.directConversation(c['user_id']);
    if (!mounted) return;
    switch (result) {
      case Success(value: final id):
        await teacherPush<void>(
          context,
          TeacherConversationScreen(
            api: widget.api,
            conversationId: id,
            title: '${c['name'] ?? ''}',
            subtitle: teacherContactSubtitle(l10n, c),
          ),
        );
      case FailureResult(error: final failure):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(teacherFailureMessage(failure, l10n: l10n))),
        );
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<TeacherContactsCubit, TeacherContactsState>(
        bloc: _cubit,
        builder: _scaffold,
      );

  Widget _scaffold(BuildContext context, TeacherContactsState state) {
    final l10n = AppLocalizations.of(context)!;
    final classes = state.classes;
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
            selected: _kinds.indexOf(state.kind),
            onSelected: (i) => _cubit.setKind(_kinds[i]),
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
                initialValue: state.classId,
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
                onChanged: busy ? null : _cubit.setClass,
              ),
            ),
          Expanded(
            child: TeacherLoadView<Map<String, dynamic>>(
              state: state.load,
              onRetry: _cubit.load,
              loading: const TeacherListPlaceholder(),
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
