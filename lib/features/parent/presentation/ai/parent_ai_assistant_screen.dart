import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_cubit.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/presentation/ai/parent_ai_actions.dart';
import 'package:study/features/parent/presentation/ai/parent_ai_child_sheet.dart';
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';
import 'package:study/features/student/bloc/ai/ai_assistant_cubit.dart';
import 'package:study/features/student/data/ai/ai_models.dart';
import 'package:study/features/student/data/ai/ai_repository.dart';
import 'package:study/features/student/presentation/ai/ai_action_cards.dart';
import 'package:study/features/student/presentation/ai/ai_failure_text.dart';
import 'package:study/features/student/presentation/ai/ai_markdown_view.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Tạo cubit chat cho một con (test thay bằng repository giả).
typedef ParentAiCubitFactory =
    AiAssistantCubit Function(FamilyScopeChild child);

/// Chạy thẻ hành động; true = đã gửi xong (thẻ chuyển "Đã …").
typedef ParentAiActionRunner =
    Future<bool> Function(
      BuildContext context,
      AiChatAction action, {
      required String childId,
    });

/// `page` gửi backend (`resolveChatPage` kind parent_child): trợ lý biết
/// đang xem con nào; backend tự kiểm liên kết phụ huynh–con.
AiChatPage parentAiChildPage(String childId) => AiChatPage(
  kind: 'parent_child',
  id: childId,
  path: '/parent/children/$childId',
);

/// Đính kèm con (`attachmentTitle` kind child, chỉ vai PARENT).
List<AiChatAttachment> parentAiChildAttachments(String childId) => [
  AiChatAttachment(kind: 'child', id: childId),
];

AiAssistantCubit _defaultCubit(FamilyScopeChild child) => AiAssistantCubit(
  diContainer<AiRepository>(),
  page: parentAiChildPage(child.id),
  attachments: parentAiChildAttachments(child.id),
);

/// Mở trợ lý với [childId], mặc định con đang chọn trong shell.
/// [fallbackChild] dùng khi con chưa có trong scope (mở ngoài shell).
Future<void> openParentAiAssistant(
  BuildContext context, {
  String? childId,
  FamilyScopeChild? fallbackChild,
}) {
  final scope = context.read<ParentChildScopeCubit?>()?.state;
  var children = scope?.children ?? const <FamilyScopeChild>[];
  if (fallbackChild != null && !children.any((c) => c.id == fallbackChild.id)) {
    children = [fallbackChild, ...children];
  }
  final initial = childId ?? scope?.singleChildId ?? fallbackChild?.id;
  return Navigator.of(context).push<void>(
    parentScopedRoute<void>(
      context,
      (_) =>
          ParentAiAssistantScreen(children: children, initialChildId: initial),
    ),
  );
}

/// Trợ lý AI của phụ huynh: mỗi cuộc trò chuyện gắn một con, đổi con là
/// cuộc mới. Lịch sử giữ ở server theo session như trợ lý học viên.
class ParentAiAssistantScreen extends StatefulWidget {
  const ParentAiAssistantScreen({
    super.key,
    required this.children,
    this.initialChildId,
    this.createCubit,
    this.runAction = runParentAiAction,
  });

  final List<FamilyScopeChild> children;
  final String? initialChildId;
  final ParentAiCubitFactory? createCubit;
  final ParentAiActionRunner runAction;

  @override
  State<ParentAiAssistantScreen> createState() =>
      _ParentAiAssistantScreenState();
}

class _ParentAiAssistantScreenState extends State<ParentAiAssistantScreen> {
  late FamilyScopeChild? _child = _find(widget.initialChildId);

  FamilyScopeChild? _find(String? id) {
    for (final c in widget.children) {
      if (c.id == id) return c;
    }
    return widget.children.firstOrNull;
  }

  Future<void> _pickChild() async {
    final current = _child;
    if (current == null || widget.children.length < 2) return;
    final id = await showParentAiChildSheet(
      context,
      children: widget.children,
      selectedId: current.id,
    );
    if (!mounted || id == null || id == current.id) return;
    setState(() => _child = _find(id));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final child = _child;
    if (child == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.parentAiTitle)),
        body: AppStateView(
          icon: Icons.family_restroom_rounded,
          title: l10n.parentHomeNoChildTitle,
          message: l10n.parentHomeNoChildBody,
        ),
      );
    }
    // Key theo con: đổi con → cubit mới = cuộc trò chuyện mới
    return BlocProvider<AiAssistantCubit>(
      key: ValueKey('parent-ai-${child.id}'),
      create: (_) =>
          (widget.createCubit ?? _defaultCubit)(child)..checkHealth(),
      child: _ParentAiChatView(
        key: ValueKey('parent-ai-view-${child.id}'),
        child: child,
        canSwitchChild: widget.children.length > 1,
        onPickChild: _pickChild,
        runAction: widget.runAction,
      ),
    );
  }
}

class _ParentAiChatView extends StatefulWidget {
  const _ParentAiChatView({
    super.key,
    required this.child,
    required this.canSwitchChild,
    required this.onPickChild,
    required this.runAction,
  });

  final FamilyScopeChild child;
  final bool canSwitchChild;
  final VoidCallback onPickChild;
  final ParentAiActionRunner runAction;

  @override
  State<_ParentAiChatView> createState() => _ParentAiChatViewState();
}

class _ParentAiChatViewState extends State<_ParentAiChatView> {
  final _input = TextEditingController();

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

  // Thẻ mở màn (học phí, khoá học) không có trạng thái "đã gửi"
  static bool _sends(AiChatActionKind kind) => switch (kind) {
    AiChatActionKind.openCourse ||
    AiChatActionKind.openLesson ||
    AiChatActionKind.openTuition => false,
    _ => true,
  };

  Future<void> _onAction(AiChatMessage message, AiChatAction action) async {
    if (_busy != null) return;
    final cubit = context.read<AiAssistantCubit>();
    setState(() => _busy = (message.id, action.key));
    var done = false;
    try {
      done = await widget.runAction(context, action, childId: widget.child.id);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
    if (done && _sends(action.kind) && !cubit.isClosed) {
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
        title: Text(l10n.parentAiTitle),
        actions: [
          BlocSelector<AiAssistantCubit, AiAssistantState, bool>(
            selector: (s) => s.messages.isNotEmpty && !s.isResponding,
            builder: (context, enabled) => IconButton(
              key: const Key('parent_ai_new_chat'),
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
                  ? _EmptyView(
                      childName: widget.child.name,
                      enabled: state.canSend,
                      onSuggestion: _send,
                    )
                  : _MessageList(
                      state: state,
                      childName: widget.child.name,
                      busy: _busy,
                      onAction: _onAction,
                    ),
            ),
            _Composer(
              controller: _input,
              state: state,
              childName: widget.child.name,
              canSwitchChild: widget.canSwitchChild,
              onPickChild: widget.onPickChild,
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
              key: const Key('parent_ai_health_retry'),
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

/// Màn trống: tiêu đề theo con + 4 câu gợi ý (bấm là gửi).
class _EmptyView extends StatelessWidget {
  const _EmptyView({
    required this.childName,
    required this.enabled,
    required this.onSuggestion,
  });

  final String childName;
  final bool enabled;
  final ValueChanged<String> onSuggestion;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final suggestions = [
      l10n.parentAiSuggestWeek,
      l10n.parentAiSuggestHomework,
      l10n.parentAiSuggestFeedback,
      l10n.parentAiSuggestTuition,
    ];
    return ListView(
      key: const Key('parent_ai_empty'),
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
          l10n.parentAiEmptyTitle(childName),
          style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        AppSpacing.vGap4,
        Text(
          l10n.parentAiEmptyBody,
          style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
        ),
        AppSpacing.vGap16,
        for (final (i, text) in suggestions.indexed) ...[
          if (i > 0) AppSpacing.vGap8,
          _SuggestionButton(
            key: Key('parent_ai_suggestion_$i'),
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
    required this.childName,
    required this.busy,
    required this.onAction,
  });

  final AiAssistantState state;
  final String childName;
  final (int, String)? busy;
  final _ActionTap onAction;

  @override
  Widget build(BuildContext context) {
    final messages = state.messages;
    // reverse: tự dính đáy khi câu trả lời dài dần
    return ListView.builder(
      key: const Key('parent_ai_message_list'),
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
          key: ValueKey('parent-ai-msg-${message.id}'),
          message: message,
          childName: childName,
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
    required this.childName,
    required this.canRetry,
    required this.onAction,
    this.busyAction,
  });

  final AiChatMessage message;
  final String childName;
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
              key: const Key('parent_ai_retry'),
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
    // Trợ lý: chữ phẳng cạnh avatar, thẻ hành động ngay dưới
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs + 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _AiAvatar(size: 28),
          AppSpacing.hGap8,
          Expanded(
            child: Semantics(
              label: l10n.parentAiTitle,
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
                              l10n.parentAiThinking(childName),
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
                    parent: true,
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
    required this.childName,
    required this.canSwitchChild,
    required this.onPickChild,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final AiAssistantState state;
  final String childName;
  final bool canSwitchChild;
  final VoidCallback onPickChild;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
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
              _ChildChip(
                name: childName,
                // Đang trả lời thì không đổi con giữa chừng
                onTap: canSwitchChild && !state.isResponding
                    ? onPickChild
                    : null,
                showChevron: canSwitchChild,
              ),
              AppSpacing.vGap8,
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('parent_ai_input'),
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
                        hintText: l10n.parentAiInputHint,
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
                      key: const Key('parent_ai_stop'),
                      tooltip: l10n.studentAiStop,
                      onPressed: context.read<AiAssistantCubit>().stop,
                      icon: const Icon(Icons.stop_rounded),
                    )
                  else
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: controller,
                      builder: (context, value, _) => IconButton.filled(
                        key: const Key('parent_ai_send'),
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

/// Chip "Đang hỏi về {con}"; có mũi tên khi có từ 2 con.
class _ChildChip extends StatelessWidget {
  const _ChildChip({
    required this.name,
    required this.onTap,
    required this.showChevron,
  });

  final String name;
  final VoidCallback? onTap;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final label = l10n.parentAiAskingAbout(name);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Semantics(
        button: showChevron,
        enabled: onTap != null,
        label: label,
        hint: showChevron ? l10n.parentAiChangeChild : null,
        child: InkWell(
          key: const Key('parent_ai_child_chip'),
          onTap: onTap,
          borderRadius: AppRadius.borderFull,
          child: Container(
            constraints: const BoxConstraints(minHeight: 36),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              borderRadius: AppRadius.borderFull,
              border: Border.all(color: cs.outlineVariant),
            ),
            child: ExcludeSemantics(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.person_outline_rounded,
                    size: 16,
                    color: cs.primary,
                  ),
                  AppSpacing.hGap4,
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tt.labelLarge?.copyWith(color: cs.onSurface),
                    ),
                  ),
                  if (showChevron) ...[
                    AppSpacing.hGap4,
                    Icon(
                      Icons.expand_more_rounded,
                      size: 18,
                      color: cs.onSurfaceVariant,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
