import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/teacher/bloc/messaging/teacher_conversation_cubit.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_realtime.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_load_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/repository/teacher_messaging_repository.dart';
import 'package:study/features/teacher/repository/teacher_messaging_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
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
  // Realtime cần base URL của TeacherApi; lấy từ DI/tham số
  late final api = teacherRepo<TeacherApi>(widget.api, (a) => a);
  late final _cubit = TeacherConversationCubit(
    messaging: teacherRepo<TeacherMessagingRepository>(
      widget.api,
      TeacherMessagingRepositoryImpl.new,
    ),
    conversationId: widget.conversationId,
  );
  final input = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cubit.load();
    if (widget.realtime) {
      _cubit.connectRealtime(
        ({required onEvent, required onStatus}) => TeacherRealtime(
          api: api,
          channels: ['conversation:${widget.conversationId}'],
          onEvent: onEvent,
          onStatus: onStatus,
        ),
      );
    }
  }

  @override
  void dispose() {
    // Đóng cubit = đóng socket realtime; lệnh gửi đang chạy về sau bị bỏ
    _cubit.close();
    input.dispose();
    super.dispose();
  }

  Future<void> send() async {
    final result = await _cubit.send(input.text);
    if (!mounted || result == null) return;
    switch (result) {
      case Success():
        input.clear();
      case FailureResult(error: final failure):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              teacherFailureMessage(
                failure,
                l10n: AppLocalizations.of(context),
              ),
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthBloc?>()?.state;
    final myId = auth is AuthAuthenticated ? auth.user.id : null;
    return BlocBuilder<TeacherConversationCubit, TeacherConversationState>(
      bloc: _cubit,
      builder: (context, state) => _scaffold(context, state, myId),
    );
  }

  Widget _scaffold(
    BuildContext context,
    TeacherConversationState state,
    String? myId,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final page = state.page;
    final blocked = state.blocked;
    final sending = state.sending;
    const size = TeacherMessagingRepository.messagePageSize;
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
          if (widget.realtime && !state.connected)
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
                  TextButton(onPressed: _cubit.load, child: Text(l10n.reload)),
                ],
              ),
            ),
          Expanded(
            child: TeacherLoadView<TeacherConversationPage>(
              state: state.load,
              onRetry: _cubit.load,
              builder: (context, data) {
                final messages = data.messages;
                final total = data.total;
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
                          if (page * size < total || page > 1)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                TextButton(
                                  onPressed: page * size < total
                                      ? () => _cubit.goTo(page + 1)
                                      : null,
                                  child: Text(l10n.teacherConversationOlder),
                                ),
                                TextButton(
                                  onPressed: page > 1
                                      ? () => _cubit.goTo(page - 1)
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
