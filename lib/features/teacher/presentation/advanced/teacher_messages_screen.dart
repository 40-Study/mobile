import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

import 'teacher_contact_picker_screen.dart';
import 'teacher_conversation_screen.dart';
export 'teacher_contact_picker_screen.dart' show TeacherContactPickerScreen;
export 'teacher_conversation_screen.dart' show TeacherConversationScreen;

String? _myId(BuildContext context) {
  final auth = context.read<AuthBloc?>()?.state;
  return auth is AuthAuthenticated ? auth.user.id : null;
}

/// Tên hội thoại: name, hoặc tên người còn lại (bỏ chính mình).
String teacherConversationName(
  Map<String, dynamic> item,
  AppLocalizations l10n, {
  String? myId,
}) {
  final name = item['name'];
  if (name is String && name.isNotEmpty) return name;
  return teacherList(item, keys: const ['participants'])
      .where((e) => myId == null || '${e['user_id']}' != myId)
      .map(
        (e) => e['full_name'] ?? e['user_name'] ?? l10n.teacherStudentFallback,
      )
      .join(', ');
}

/// Giờ tin cuối: hôm nay HH:mm, hôm qua, còn lại dd/MM.
String teacherMessageTime(AppLocalizations l10n, DateTime? at) {
  if (at == null) return '';
  final d = at.toLocal();
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(d.year, d.month, d.day);
  if (day == today) return DateFormat('HH:mm').format(d);
  if (today.difference(day).inDays == 1) return l10n.studentMsgYesterday;
  return DateFormat('dd/MM').format(d);
}

String _initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty);
  if (parts.isEmpty) return '?';
  final last = parts.last;
  return (parts.length > 1 ? parts.first[0] + last[0] : last[0]).toUpperCase();
}

/// Avatar chữ cái nhỏ, nền trung tính (không tô màu theo dòng).
class TeacherInitialsAvatar extends StatelessWidget {
  const TeacherInitialsAvatar(this.name, {super.key});
  final String name;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return CircleAvatar(
      radius: 18,
      backgroundColor: cs.surfaceContainerHighest,
      foregroundColor: cs.onSurfaceVariant,
      child: Text(
        _initials(name),
        style: Theme.of(
          context,
        ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w800),
      ),
    );
  }
}

/// Tin nhắn: tìm + dòng phẳng (đậm khi chưa đọc) + nút "Tin nhắn mới" ở đáy.
class TeacherMessagesScreen extends StatefulWidget {
  const TeacherMessagesScreen({super.key, this.api});
  final TeacherApi? api;
  @override
  State<TeacherMessagesScreen> createState() => _TeacherMessagesScreenState();
}

class _TeacherMessagesScreenState extends State<TeacherMessagesScreen> {
  late final api = widget.api ?? TeacherApi();
  int page = 1, revision = 0;
  String query = '';

  Future<void> _newConversation() async {
    await teacherPush<void>(context, TeacherContactPickerScreen(api: api));
    if (mounted) setState(() => revision++);
  }

  Widget _row(BuildContext context, Map<String, dynamic> e, String name) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final unread = (e['unread_count'] as num? ?? 0) > 0;
    final last = teacherMap(e['last_message']);
    final time = teacherMessageTime(
      l10n,
      DateTime.tryParse('${e['last_message_at'] ?? last['created_at']}'),
    );
    return InkWell(
      key: Key('teacher_conversation_${e['id']}'),
      onTap: () async {
        await teacherPush<void>(
          context,
          TeacherConversationScreen(
            api: api,
            conversationId: '${e['id']}',
            title: name,
          ),
        );
        if (mounted) setState(() => revision++);
      },
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 60),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Row(
            children: [
              TeacherInitialsAvatar(name),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tt.titleSmall?.copyWith(
                        fontWeight: unread ? FontWeight.w900 : null,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${last['content'] ?? l10n.teacherMessagesNoMessages}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tt.bodySmall?.copyWith(
                        color: unread ? cs.onSurface : cs.onSurfaceVariant,
                        fontWeight: unread ? FontWeight.w700 : null,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    time,
                    style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                  if (unread) ...[
                    const SizedBox(height: 4),
                    Badge(label: Text('${e['unread_count']}')),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final myId = _myId(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.teacherAdvancedMessagesTitle)),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          child: FilledButton.icon(
            key: const Key('teacher_messages_new'),
            onPressed: _newConversation,
            icon: const Icon(Icons.edit_outlined),
            label: Text(l10n.teacherMessagesNew),
          ),
        ),
      ),
      body: TeacherAsyncView<dynamic>(
        refreshToken: revision,
        loading: const TeacherListPlaceholder(),
        load: () =>
            api.get('/conversations', query: {'page': page, 'limit': 20}),
        builder: (context, raw) {
          final all = teacherList(raw, keys: const ['conversations']);
          final total =
              (teacherMap(raw)['total_count'] as num?)?.toInt() ?? all.length;
          final named =
              [
                for (final e in all)
                  (e, teacherConversationName(e, l10n, myId: myId)),
              ].map(
                (p) => (
                  p.$1,
                  p.$2.isEmpty ? l10n.teacherMessagesConversation : p.$2,
                ),
              );
          final q = query.trim().toLowerCase();
          // Lọc trong trang đã tải (BE chưa có tham số tìm)
          final items = q.isEmpty
              ? named.toList()
              : named.where((p) => p.$2.toLowerCase().contains(q)).toList();
          return RefreshIndicator(
            onRefresh: () async => setState(() => revision++),
            child: ListView(
              padding: const EdgeInsets.only(bottom: AppSpacing.xl),
              children: [
                if (all.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.md,
                      AppSpacing.lg,
                      0,
                    ),
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: l10n.teacherMessagesSearch,
                        prefixIcon: const Icon(Icons.search_rounded),
                      ),
                      onChanged: (v) => setState(() => query = v),
                    ),
                  ),
                if (all.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xxl),
                    child: AppStateView(
                      icon: Icons.chat_bubble_outline_rounded,
                      title: l10n.teacherMessagesNoMessages,
                    ),
                  )
                else
                  TeacherSection(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.sm,
                      AppSpacing.lg,
                      0,
                    ),
                    children: [
                      for (final (e, name) in items) _row(context, e, name),
                    ],
                  ),
                if (total > 20)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        tooltip: l10n.teacherPrevious,
                        onPressed: page > 1
                            ? () => setState(() {
                                page--;
                                revision++;
                              })
                            : null,
                        icon: const Icon(Icons.chevron_left),
                      ),
                      Text(l10n.teacherPage('$page')),
                      IconButton(
                        tooltip: l10n.teacherNext,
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
            ),
          );
        },
      ),
    );
  }
}
