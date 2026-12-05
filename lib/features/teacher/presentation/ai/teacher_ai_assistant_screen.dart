import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/bloc/ai/ai_assistant_cubit.dart';
import 'package:study/features/student/data/ai/ai_models.dart';
import 'package:study/features/student/data/ai/ai_repository.dart';
import 'package:study/features/student/presentation/ai/ai_action_cards.dart';
import 'package:study/features/student/presentation/ai/ai_failure_text.dart';
import 'package:study/features/student/presentation/ai/ai_markdown_view.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/ai/teacher_ai_actions.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Tạo cubit chat (test thay repository giả); [page]/[attachments] rỗng khi
/// hỏi chung.
typedef TeacherAiCubitFactory =
    AiAssistantCubit Function(
      AiChatPage? page,
      List<AiChatAttachment> attachments,
    );

/// Chạy thẻ hành động; true = đã làm xong (thẻ chuyển "Đã …").
typedef TeacherAiActionRunner =
    Future<bool> Function(BuildContext context, AiChatAction action);

/// `page` gửi backend (`resolveChatPage` kind teacher_class): chỉ lớp giảng
/// viên được phân công, backend tự kiểm.
AiChatPage teacherAiClassPage(String classId) => AiChatPage(
  kind: 'teacher_class',
  id: classId,
  path: '/teacher/classes/$classId',
);

AiAssistantCubit _defaultCubit(
  AiChatPage? page,
  List<AiChatAttachment> attachments,
) => AiAssistantCubit(
  diContainer<AiRepository>(),
  page: page,
  attachments: attachments,
);

/// Mở trợ lý; có [classId] thì hỏi về lớp đó (chip lớp, bấm ✕ để hỏi chung).
Future<void> openTeacherAiAssistant(
  BuildContext context, {
  required TeacherApi api,
  String? classId,
  String? className,
  String workplaceLabel = '',
}) => teacherPush<void>(
  context,
  TeacherAiAssistantScreen(
    api: api,
    classId: classId,
    className: className,
    workplaceLabel: workplaceLabel,
  ),
);

/// Trợ lý AI của giảng viên (POST /ai/chat/stream, vai TEACHER theo JWT).
/// Thẻ hành động chỉ là đề xuất: giảng viên xác nhận trong sheet rồi mobile
/// gọi API sẵn có ([runTeacherAiAction]).
class TeacherAiAssistantScreen extends StatelessWidget {
  const TeacherAiAssistantScreen({
    super.key,
    required this.api,
    this.classId,
    this.className,
    this.workplaceLabel = '',
    this.createCubit,
    this.runAction,
  });

  final TeacherApi api;
  final String? classId;
  final String? className;
  final String workplaceLabel;
  final TeacherAiCubitFactory? createCubit;
  final TeacherAiActionRunner? runAction;

  bool get _hasClass => classId != null && classId!.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final id = classId?.trim();
    return BlocProvider<AiAssistantCubit>(
      create: (_) => (createCubit ?? _defaultCubit)(
        _hasClass ? teacherAiClassPage(id!) : null,
        _hasClass ? [AiChatAttachment(kind: 'class', id: id!)] : const [],
      )..checkHealth(),
      child: _TeacherAiChatView(
        className: _hasClass ? (className ?? '') : null,
        runAction:
            runAction ??
            (context, action) => runTeacherAiAction(
              context,
              action,
              gateway: AppTeacherAiActionGateway(
                api,
                workplaceLabel: workplaceLabel,
              ),
            ),
      ),
    );
  }
}

class _TeacherAiChatView extends StatefulWidget {
  const _TeacherAiChatView({required this.className, required this.runAction});

  /// null = hỏi chung (không có lớp).
  final String? className;
  final TeacherAiActionRunner runAction;

  @override
  State<_TeacherAiChatView> createState() => _TeacherAiChatViewState();
}

class _TeacherAiChatViewState extends State<_TeacherAiChatView> {
  final _input = TextEditingController();
  late String? _className = widget.className;

  // Thẻ đang chạy (messageId, key) → chống bấm trùng
  (int, String)? _busy;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _send(String raw) {
    final cubit = context.read<AiAssistantCubit>();
    final text = raw.trim();
    if (text.isEmpty || !cubit.state.canSend) return;
    if (text.runes.length > aiMessageMaxRunes) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.studentAiInvalidMessage),
        ),
      );
      return;
    }
    _input.clear();
    cubit.send(text);
  }

  void _removeClass() {
    context.read<AiAssistantCubit>().clearPageContext();
    setState(() => _className = null);
  }

  Future<void> _onAction(AiChatMessage message, AiChatAction action) async {
    if (_busy != null) return;
    final cubit = context.read<AiAssistantCubit>();
    setState(() => _busy = (message.id, action.key));
    var done = false;
    try {
      done = await widget.runAction(context, action);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
    if (done && teacherAiActionMarksDone(action.kind) && !cubit.isClosed) {
      cubit.markActionSent(message.id, action.key);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: Text(l10n.teacherAiTitle),
        actions: [
          BlocSelector<AiAssistantCubit, AiAssistantState, bool>(
            selector: (s) => s.messages.isNotEmpty && !s.isResponding,
            builder: (context, enabled) => IconButton(
              key: const Key('teacher_ai_new_chat'),
              tooltip: l10n.studentAiNewChat,
              icon: const Icon(Icons.edit_square),
              onPressed: enabled
                  ? context.read<AiAssistantCubit>().newConversation
                  : null,
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: cs.outlineVariant),
        ),
      ),
      body: BlocBuilder<AiAssistantCubit, AiAssistantState>(
        builder: (context, state) => Column(
          children: [
            if (state.health == AiHealthStatus.down) const _UnavailableBanner(),
            Expanded(
              child: state.messages.isEmpty
                  ? _EmptyView(enabled: state.canSend, onSuggestion: _send)
                  : _MessageList(
                      state: state,
                      busy: _busy,
                      onAction: _onAction,
                    ),
            ),
            _Composer(
              controller: _input,
              state: state,
              className: _className,
              onRemoveClass: _removeClass,
              onSubmit: () => _send(_input.text),
            ),
          ],
        ),
      ),
    );
  }
}

/// Avatar tròn phẳng của trợ lý (không gradient).
class _AiAvatar extends StatelessWidget {
  const _AiAvatar({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: cs.primaryContainer,
        ),
        child: Icon(
          Icons.auto_awesome_rounded,
          size: size * 0.55,
          color: cs.onPrimaryContainer,
        ),
      ),
    );
  }
}

class _UnavailableBanner extends StatelessWidget {
  const _UnavailableBanner();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.errorContainer,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.lg,
          AppSpacing.xs,
          AppSpacing.xs,
          AppSpacing.xs,
        ),
        child: Row(
          children: [
            Icon(Icons.cloud_off_rounded, size: 20, color: cs.onErrorContainer),
            AppSpacing.hGap12,
            Expanded(
              child: Text(
                l10n.studentAiUnavailable,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: cs.onErrorContainer),
              ),
            ),
            TextButton(
              key: const Key('teacher_ai_health_retry'),
              style: TextButton.styleFrom(foregroundColor: cs.onErrorContainer),
              onPressed: context.read<AiAssistantCubit>().checkHealth,
              child: Text(l10n.studentAiRetry),
            ),
          ],
        ),
      ),
    );
  }
}

/// Màn trống: tiêu đề + 4 câu gợi ý (bấm là gửi).
class _EmptyView extends StatelessWidget {
  const _EmptyView({required this.enabled, required this.onSuggestion});

  final bool enabled;
  final ValueChanged<String> onSuggestion;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final suggestions = [
      l10n.teacherAiSuggestToday,
      l10n.teacherAiSuggestStudents,
      l10n.teacherAiSuggestAbsences,
      l10n.teacherAiSuggestDeadlines,
    ];
    return ListView(
      key: const Key('teacher_ai_empty'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      children: [
        const Align(
          alignment: AlignmentDirectional.centerStart,
          child: _AiAvatar(size: 44),
        ),
        AppSpacing.vGap12,
        Text(
          l10n.teacherAiEmptyTitle,
          style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        AppSpacing.vGap4,
        Text(
          l10n.teacherAiEmptyBody,
          style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
        ),
        AppSpacing.vGap16,
        for (final (i, text) in suggestions.indexed) ...[
          if (i > 0) AppSpacing.vGap8,
          _SuggestionButton(
            key: Key('teacher_ai_suggestion_$i'),
            text: text,
            onTap: enabled ? () => onSuggestion(text) : null,
          ),
        ],
      ],
    );
  }
}

/// Nút viền như thẻ hành động: icon · câu hỏi · ›.
class _SuggestionButton extends StatelessWidget {
  const _SuggestionButton({super.key, required this.text, this.onTap});

  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: text,
      child: Material(
        color: cs.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.borderMd,
          side: BorderSide(color: cs.outlineVariant, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: ExcludeSemantics(
                child: Row(
                  children: [
                    Icon(
                      Icons.chat_bubble_outline_rounded,
                      size: 18,
                      color: cs.primary,
                    ),
                    AppSpacing.hGap8,
                    Expanded(
                      child: Text(
                        text,
                        style: tt.labelLarge?.copyWith(
                          color: cs.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    AppSpacing.hGap8,
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: cs.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

typedef _ActionTap = void Function(AiChatMessage message, AiChatAction action);

class _MessageList extends StatelessWidget {
  const _MessageList({
    required this.state,
    required this.busy,
    required this.onAction,
  });

  final AiAssistantState state;
  final (int, String)? busy;
  final _ActionTap onAction;

  @override
  Widget build(BuildContext context) {
    final messages = state.messages;
    // reverse: tự dính đáy khi câu trả lời dài dần
    return ListView.builder(
      key: const Key('teacher_ai_message_list'),
      reverse: true,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[messages.length - 1 - index];
        final b = busy;
        return _MessageBubble(
          key: ValueKey('teacher-ai-msg-${message.id}'),
          message: message,
          canRetry: index == 0 && state.canSend,
          busyAction: b != null && b.$1 == message.id ? b.$2 : null,
          onAction: (action) => onAction(message, action),
        );
      },
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    super.key,
    required this.message,
    required this.canRetry,
    required this.onAction,
    this.busyAction,
  });

  final AiChatMessage message;
  final bool canRetry;
  final ValueChanged<AiChatAction> onAction;
  final String? busyAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final isUser = message.isUser;
    final failure = message.failure;
    final thinking =
        message.status == AiMessageStatus.streaming && message.text.isEmpty;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isUser)
          Text(
            message.text,
            style: tt.bodyMedium?.copyWith(color: cs.onPrimary),
          )
        else if (message.text.isNotEmpty)
          AiMarkdownView(text: message.text),
        if (message.status == AiMessageStatus.stopped)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Text(
              l10n.studentAiStopped,
              style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
        if (message.status == AiMessageStatus.failed && failure != null) ...[
          if (message.text.isNotEmpty) AppSpacing.vGap8,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.error_outline_rounded, size: 16, color: cs.error),
              AppSpacing.hGap4,
              Expanded(
                child: Text(
                  aiFailureText(l10n, failure),
                  style: tt.bodySmall?.copyWith(color: cs.error),
                ),
              ),
            ],
          ),
          if (canRetry)
            TextButton.icon(
              key: const Key('teacher_ai_retry'),
              onPressed: context.read<AiAssistantCubit>().retryLast,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(l10n.studentAiRetry),
            ),
        ],
      ],
    );
    if (isUser) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs + 2),
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: FractionallySizedBox(
            widthFactor: 0.82,
            alignment: AlignmentDirectional.centerEnd,
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Semantics(
                label: l10n.studentAiYou,
                container: true,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md + 2,
                    vertical: AppSpacing.sm + 2,
                  ),
                  decoration: BoxDecoration(
                    color: cs.primary,
                    borderRadius: const BorderRadiusDirectional.only(
                      topStart: Radius.circular(AppRadius.lg),
                      topEnd: Radius.circular(AppRadius.lg),
                      bottomStart: Radius.circular(AppRadius.lg),
                      bottomEnd: Radius.circular(AppRadius.xs),
                    ),
                  ),
                  child: content,
                ),
              ),
            ),
          ),
        ),
      );
    }
    // Trợ lý: bong bóng cạnh avatar, thẻ hành động ngay dưới
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs + 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _AiAvatar(size: 28),
          AppSpacing.hGap8,
          Expanded(
            child: Semantics(
              label: l10n.teacherAiTitle,
              container: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (thinking)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.xs,
                      ),
                      child: Row(
                        children: [
                          const SizedBox.square(
                            dimension: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          AppSpacing.hGap8,
                          Flexible(
                            child: Text(
                              l10n.teacherAiThinking,
                              style: tt.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md + 2,
                        vertical: AppSpacing.sm + 2,
                      ),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerLow,
                        borderRadius: const BorderRadiusDirectional.only(
                          topStart: Radius.circular(AppRadius.lg),
                          topEnd: Radius.circular(AppRadius.lg),
                          bottomStart: Radius.circular(AppRadius.xs),
                          bottomEnd: Radius.circular(AppRadius.lg),
                        ),
                      ),
                      child: content,
                    ),
                  AiActionList(
                    message: message,
                    busyKey: busyAction,
                    onTap: onAction,
                    teacher: true,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.state,
    required this.className,
    required this.onRemoveClass,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final AiAssistantState state;
  final String? className;
  final VoidCallback onRemoveClass;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final name = className;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(top: BorderSide(color: cs.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.sm,
            AppSpacing.sm,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (name != null) ...[
                _ClassChip(
                  name: name.isEmpty ? l10n.teacherAiThisClass : name,
                  // Đang trả lời thì không đổi bối cảnh giữa chừng
                  onRemove: state.isResponding ? null : onRemoveClass,
                ),
                AppSpacing.vGap8,
              ],
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('teacher_ai_input'),
                      controller: controller,
                      minLines: 1,
                      maxLines: MediaQuery.textScalerOf(context).scale(10) > 15
                          ? 3
                          : 5,
                      maxLength: aiMessageMaxRunes,
                      buildCounter:
                          (
                            context, {
                            required currentLength,
                            required isFocused,
                            required maxLength,
                          }) => currentLength > aiMessageMaxRunes - 200
                          ? Text('$currentLength/$maxLength')
                          : null,
                      textInputAction: TextInputAction.newline,
                      decoration: InputDecoration(
                        hintText: l10n.teacherAiInputHint,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.md,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: AppRadius.borderMd,
                          borderSide: BorderSide(color: cs.outlineVariant),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: AppRadius.borderMd,
                          borderSide: BorderSide(color: cs.primary, width: 1.5),
                        ),
                      ),
                    ),
                  ),
                  AppSpacing.hGap8,
                  if (state.isResponding)
                    IconButton.filledTonal(
                      key: const Key('teacher_ai_stop'),
                      tooltip: l10n.studentAiStop,
                      onPressed: context.read<AiAssistantCubit>().stop,
                      icon: const Icon(Icons.stop_rounded),
                    )
                  else
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: controller,
                      builder: (context, value, _) => IconButton.filled(
                        key: const Key('teacher_ai_send'),
                        tooltip: l10n.studentAiSend,
                        onPressed: state.canSend && value.text.trim().isNotEmpty
                            ? onSubmit
                            : null,
                        icon: const Icon(Icons.send_rounded),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Chip lớp đang hỏi; ✕ bỏ lớp để hỏi chung.
class _ClassChip extends StatelessWidget {
  const _ClassChip({required this.name, required this.onRemove});

  final String name;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        key: const Key('teacher_ai_class_chip'),
        constraints: const BoxConstraints(minHeight: 36),
        padding: const EdgeInsetsDirectional.only(start: AppSpacing.md),
        decoration: BoxDecoration(
          borderRadius: AppRadius.borderFull,
          border: Border.all(color: cs.outlineVariant),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.groups_outlined, size: 16, color: cs.primary),
            AppSpacing.hGap4,
            Flexible(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: tt.labelLarge?.copyWith(color: cs.onSurface),
              ),
            ),
            IconButton(
              key: const Key('teacher_ai_class_remove'),
              tooltip: l10n.teacherAiRemoveClass,
              onPressed: onRemove,
              icon: const Icon(Icons.close_rounded, size: 18),
            ),
          ],
        ),
      ),
    );
  }
}
