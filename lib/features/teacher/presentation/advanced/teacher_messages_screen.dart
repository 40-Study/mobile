import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/utils/string_resources.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_swipe_action.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/widgets/empty_state.dart';

import 'teacher_contact_picker_screen.dart';
import 'teacher_conversation_screen.dart';
export 'teacher_contact_picker_screen.dart' show TeacherContactPickerScreen;
export 'teacher_conversation_screen.dart' show TeacherConversationScreen;

String _conversationName(Map<String, dynamic> item, AppLocalizations l10n) {
  final name = item['name'];
  if (name is String && name.isNotEmpty) return name;
  return teacherList(item, keys: const ['participants'])
      .map(
        (e) => e['full_name'] ?? e['user_name'] ?? l10n.teacherStudentFallback,
      )
      .join(', ');
}

class TeacherMessagesScreen extends StatefulWidget {
  const TeacherMessagesScreen({super.key, this.api});
  final TeacherApi? api;
  @override
  State<TeacherMessagesScreen> createState() => _TeacherMessagesScreenState();
}

class _TeacherMessagesScreenState extends State<TeacherMessagesScreen> {
  late final api = widget.api ?? TeacherApi();
  int page = 1, revision = 0;
  Future<void> _newConversation() async {
    await teacherPush<void>(context, TeacherContactPickerScreen(api: api));
    if (mounted) setState(() => revision++);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(context.l10n.teacherAdvancedMessagesTitle),
      actions: [
        IconButton(
          tooltip: context.l10n.reload,
          onPressed: () => setState(() => revision++),
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: _newConversation,
      icon: const Icon(Icons.edit_outlined),
      label: Text(context.l10n.teacherMessagesNew),
    ),
    body: TeacherAsyncView<dynamic>(
      refreshToken: revision,
      loading: const TeacherListPlaceholder(),
      load: () => api.get('/conversations', query: {'page': page, 'limit': 20}),
      builder: (context, raw) {
        final items = teacherList(raw, keys: const ['conversations']);
        final total =
            (teacherMap(raw)['total_count'] as num?)?.toInt() ?? items.length;
        return ListView(
          padding: const EdgeInsets.only(bottom: 90),
          children: [
            if (items.isEmpty)
              EmptyState(
                style: EmptyStateStyle.inline,
                title: context.l10n.teacherMessagesEmptyTitle,
                message: context.l10n.teacherMessagesEmptyMessage,
                actionLabel: context.l10n.teacherMessagesChooseStudent,
                onAction: _newConversation,
              ),
            ...items.map((e) {
              final unread = (e['unread_count'] as num? ?? 0) > 0;
              final tile = ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person_outline)),
                title: Text(
                  _conversationName(e, context.l10n).isEmpty
                      ? context.l10n.teacherMessagesConversation
                      : _conversationName(e, context.l10n),
                ),
                subtitle: Text(
                  '${teacherMap(e['last_message'])['content'] ?? 'Chưa có tin nhắn'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: unread
                    ? Badge(label: Text('${e['unread_count']}'))
                    : null,
                onTap: () async {
                  await teacherPush<void>(
                    context,
                    TeacherConversationScreen(
                      api: api,
                      conversationId: '${e['id']}',
                      title: _conversationName(e, context.l10n),
                    ),
                  );
                  if (mounted) setState(() => revision++);
                },
              );
              if (!unread) return tile;
              return TeacherSwipeToAction(
                itemKey: ValueKey('msg-${e['id']}'),
                icon: Icons.mark_email_read_outlined,
                label: 'Đánh dấu đã đọc',
                color: Theme.of(context).colorScheme.primary,
                foregroundColor: Theme.of(context).colorScheme.onPrimary,
                onAction: () async {
                  try {
                    await api.post('/conversations/${e['id']}/read');
                    if (mounted) setState(() => revision++);
                    return true;
                  } catch (_) {
                    return false;
                  }
                },
                child: tile,
              );
            }),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: page > 1
                      ? () => setState(() {
                          page--;
                          revision++;
                        })
                      : null,
                  icon: const Icon(Icons.chevron_left),
                ),
                Text(context.l10n.teacherPage('$page')),
                IconButton(
                  onPressed: page * 20 < total
                      ? () => setState(() {
                          page++;
                          revision++;
                        })
                      : null,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ],
        );
      },
    ),
  );
}
