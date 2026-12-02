import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_realtime.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/widgets/chat/chat_bubble.dart';

class TeacherConversationScreen extends StatefulWidget {
  const TeacherConversationScreen({
    super.key,
    required this.conversationId,
    this.title = '',
    this.subtitle = '',
    this.api,
    this.realtime = true,
  });
  final String conversationId, title;

  /// Dòng phụ vai trò dưới tên (vd "Phụ huynh · Minh Anh").
  final String subtitle;
  final TeacherApi? api;
  final bool realtime;
  @override
  State<TeacherConversationScreen> createState() =>
      _TeacherConversationScreenState();
}

class _TeacherConversationScreenState extends State<TeacherConversationScreen> {
  late final api = widget.api ?? TeacherApi();
  final input = TextEditingController();
  TeacherRealtime? socket;
  bool connected = false, sending = false, blocked = false;
  int revision = 0, page = 1;
  @override
  void initState() {
    super.initState();
    if (widget.realtime) {
      socket = TeacherRealtime(
        api: api,
        channels: ['conversation:${widget.conversationId}'],
        onEvent: () {
          if (mounted) setState(() => revision++);
        },
        onStatus: (value) {
          if (mounted) setState(() => connected = value);
        },
      );
      socket!.connect();
    }
  }

  @override
  void dispose() {
    socket?.dispose();
    input.dispose();
    super.dispose();
  }

  Future<Map<String, dynamic>> load() async {
    final detail = teacherMap(
      await api.get('/conversations/${widget.conversationId}'),
    );
    final messages = teacherMap(
      await api.get(
        '/conversations/${widget.conversationId}/messages',
        query: {'page': page, 'limit': 30},
      ),
    );
    blocked = detail['is_blocked'] == true;
    if (page == 1) {
      await api.post('/conversations/${widget.conversationId}/read');
    }
    return messages;
  }

  Future<void> send() async {
    if (sending || blocked || input.text.trim().isEmpty) return;
    setState(() => sending = true);
    try {
      await api.post(
        '/conversations/${widget.conversationId}/messages',
        data: {'type': 'TEXT', 'content': input.text.trim()},
      );
      if (!mounted) return;
      input.clear();
      if (mounted) {
        setState(() {
          page = 1;
          revision++;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              teacherErrorMessage(e, l10n: AppLocalizations.of(context)),
            ),
          ),
        );
        setState(() => revision++);
      }
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final auth = context.read<AuthBloc?>()?.state;
    final myId = auth is AuthAuthenticated ? auth.user.id : null;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.title.isEmpty
                  ? l10n.teacherMessagesConversation
                  : widget.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (widget.subtitle.isNotEmpty)
              Text(
                widget.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
              ),
          ],
        ),
      ),
      body: Column(
        children: [
          if (widget.realtime && !connected)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                0,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.teacherConversationOffline,
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() => revision++),
                    child: Text(l10n.reload),
                  ),
                ],
              ),
            ),
          Expanded(
            child: TeacherAsyncView<Map<String, dynamic>>(
              refreshToken: revision,
              load: load,
              builder: (context, data) {
                final messages = teacherList(data, keys: const ['messages']);
                final total =
                    (data['total_count'] as num?)?.toInt() ?? messages.length;
                final ordered = messages.reversed.toList();
                return Column(
                  children: [
                    if (blocked)
                      TeacherNote(
                        text: l10n.teacherConversationBlocked,
                        tone: TeacherTone.danger,
                        icon: Icons.block_rounded,
                      ),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.sm,
                        ),
                        children: [
                          if (page * 30 < total || page > 1)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                TextButton(
                                  onPressed: page * 30 < total
                                      ? () => setState(() {
                                          page++;
                                          revision++;
                                        })
                                      : null,
                                  child: Text(l10n.teacherConversationOlder),
                                ),
                                TextButton(
                                  onPressed: page > 1
                                      ? () => setState(() {
                                          page--;
                                          revision++;
                                        })
                                      : null,
                                  child: Text(l10n.teacherConversationNewer),
                                ),
                              ],
                            ),
                          for (final (i, e) in ordered.indexed)
                            ChatBubble(
                              text: '${e['content'] ?? ''}'.isEmpty
                                  ? l10n.teacherConversationAttachment
                                  : '${e['content']}',
                              isMine:
                                  myId != null && '${e['sender_id']}' == myId,
                              senderName:
                                  '${e['sender_full_name'] ?? e['sender_name'] ?? ''}',
                              // Chỉ hiện tên ở đầu chuỗi tin của người khác
                              showSender:
                                  '${e['sender_id']}' != myId &&
                                  (i == 0 ||
                                      ordered[i - 1]['sender_id'] !=
                                          e['sender_id']),
                              time: DateTime.tryParse('${e['created_at']}'),
                              edited: e['is_edited'] == true,
                              pinned: e['is_pinned'] == true,
                            ),
                        ],
                      ),
                    ),
                    SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          AppSpacing.xs,
                          AppSpacing.sm,
                          AppSpacing.xs,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: input,
                                enabled: !blocked && !sending,
                                minLines: 1,
                                maxLines: 4,
                                decoration: InputDecoration(
                                  hintText: l10n.teacherConversationHint,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: l10n.teacherSend,
                              onPressed: blocked || sending ? null : send,
                              icon: const Icon(Icons.send_rounded),
                            ),
                          ],
                        ),
                      ),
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
