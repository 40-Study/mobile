import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/bloc/ai/ai_assistant_cubit.dart';
import 'package:study/features/student/data/ai/ai_models.dart';
import 'package:study/features/student/presentation/ai/ai_action_cards.dart';
import 'package:study/features/student/presentation/ai/ai_action_navigator.dart';
import 'package:study/features/student/presentation/ai/ai_failure_text.dart';
import 'package:study/features/student/presentation/ai/ai_markdown_view.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/utils/network_failure_text.dart';

/// Màn trợ lý AI; cần [AiAssistantCubit] ở trên cây (xem `openAiAssistant`).
class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({
    super.key,
    this.navigator = const AppAiActionNavigator(),
  });

  /// Mở màn khoá học/bài học cho thẻ open_* (test thay bằng fake).
  final AiActionNavigator navigator;

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  final _input = TextEditingController();

  // Thẻ open_* đang kiểm quyền (messageId, key) → chống bấm trùng
  (int, String)? _opening;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _submit() {
    final cubit = context.read<AiAssistantCubit>();
    final text = _input.text.trim();
    if (text.isEmpty || !cubit.state.canSend) return;
    if (text.runes.length > aiMessageMaxRunes) {
      // Emoji tính nhiều rune: maxLength của TextField chưa chặn hết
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

  Future<void> _onAction(AiChatMessage message, AiChatAction action) async {
    final cubit = context.read<AiAssistantCubit>();
    final messenger = ScaffoldMessenger.maybeOf(context);
    final l10n = AppLocalizations.of(context)!;
    switch (action.kind) {
      case AiChatActionKind.openCourse || AiChatActionKind.openLesson:
        if (_opening != null) return;
        setState(() => _opening = (message.id, action.key));
        final failure = action.kind == AiChatActionKind.openCourse
            ? await widget.navigator.openCourse(context, action.targetId)
            : await widget.navigator.openLesson(context, action.targetId);
        if (!mounted) return;
        setState(() => _opening = null);
        if (failure == null) return;
        final cs = Theme.of(context).colorScheme;
        messenger
          ?..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              backgroundColor: cs.error,
              content: Text(
                _openFailureText(l10n, failure),
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: cs.onError),
              ),
            ),
          );
      case AiChatActionKind.messageTeacher:
        final sent = await showAiMessageSheet(
          context,
          action: action,
          send: (text) => cubit.sendActionMessage(message.id, action, text),
        );
        if (!sent || !mounted) return;
        messenger
          ?..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(l10n.studentAiActionSentToast)),
          );
      // Kind phụ huynh không hiện ở màn học viên (AiActionList lọc)
      case AiChatActionKind.messageChild ||
          AiChatActionKind.addEvaluationNote ||
          AiChatActionKind.openTuition ||
          AiChatActionKind.createPersonalEvent:
        return;
    }
  }

  static String _openFailureText(AppLocalizations l10n, Failure failure) =>
      switch (failure) {
        NetworkFailure() => networkFailureText(l10n, failure),
        UnauthorizedFailure() => l10n.studentSessionExpired,
        ServerFailure(statusCode: 403) => l10n.studentAiActionOpenDenied,
        ServerFailure(statusCode: 404) => l10n.studentAiActionOpenNotFound,
        _ => l10n.studentAiActionOpenFailed,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            const _AiAvatar(size: 32),
            AppSpacing.hGap12,
            Flexible(
              child: Text(
                l10n.studentAiTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          BlocSelector<AiAssistantCubit, AiAssistantState, bool>(
            selector: (s) => s.messages.isNotEmpty && !s.isResponding,
            builder: (context, enabled) => IconButton(
              key: const ValueKey('ai-new-chat'),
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
        builder: (context, state) {
          final showBanner = state.health == AiHealthStatus.down;
          return LayoutBuilder(
            builder: (context, constraints) => Column(
              children: [
                if (showBanner)
                  // Giới hạn header khi chữ to để list + ô nhập vẫn còn chỗ
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: constraints.maxHeight * 0.3,
                    ),
                    child: const SingleChildScrollView(
                      child: _UnavailableBanner(),
                    ),
                  ),
                Expanded(
                  child: state.messages.isEmpty
                      ? const _EmptyView()
                      : _MessageList(
                          state: state,
                          opening: _opening,
                          onAction: _onAction,
                        ),
                ),
                _Composer(
                  controller: _input,
                  state: state,
                  onSubmit: _submit,
                  maxChipHeight: constraints.maxHeight * 0.2,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Badge tròn icon sparkle đại diện trợ lý.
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
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [cs.primary, cs.tertiary],
          ),
        ),
        child: Icon(
          Icons.auto_awesome_rounded,
          size: size * 0.55,
          color: cs.onPrimary,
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
    final tt = Theme.of(context).textTheme;
    return Container(
      color: cs.errorContainer,
      padding: const EdgeInsets.fromLTRB(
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
              style: tt.bodySmall?.copyWith(color: cs.onErrorContainer),
            ),
          ),
          TextButton(
            key: const ValueKey('ai-health-retry'),
            style: TextButton.styleFrom(foregroundColor: cs.onErrorContainer),
            onPressed: context.read<AiAssistantCubit>().checkHealth,
            child: Text(l10n.studentAiRetry),
          ),
        ],
      ),
    );
  }
}

class _LessonChip extends StatelessWidget {
  const _LessonChip({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    // Bài đang gắn: gửi kèm page + attachments; ✕ để bỏ
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: InputChip(
        key: const ValueKey('ai-lesson-chip'),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.borderFull),
        side: BorderSide(color: cs.outlineVariant),
        backgroundColor: cs.surface,
        avatar: Icon(Icons.menu_book_rounded, size: 18, color: cs.primary),
        label: Text(
          l10n.studentAiAskingAbout(title),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        deleteButtonTooltipMessage: l10n.studentAiRemoveContext,
        onDeleted: context.read<AiAssistantCubit>().removeLessonContext,
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: AppSpacing.paddingScreenAll,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _AiAvatar(size: 64),
              AppSpacing.vGap16,
              Text(
                l10n.studentAiEmptyTitle,
                style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                textAlign: TextAlign.center,
              ),
              AppSpacing.vGap12,
              Container(
                padding: AppSpacing.paddingMd,
                decoration: BoxDecoration(
                  color: cs.surfaceContainerLow,
                  borderRadius: AppRadius.borderLg,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 18,
                      color: cs.onSurfaceVariant,
                    ),
                    AppSpacing.hGap8,
                    Expanded(
                      child: Text(
                        l10n.studentAiDisclaimer,
                        style: tt.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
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
    required this.opening,
    required this.onAction,
  });

  final AiAssistantState state;
  final (int, String)? opening;
  final _ActionTap onAction;

  @override
  Widget build(BuildContext context) {
    final messages = state.messages;
    // reverse: tự dính đáy khi câu trả lời dài dần
    return ListView.builder(
      key: const ValueKey('ai-message-list'),
      reverse: true,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[messages.length - 1 - index];
        final open = opening;
        return _MessageBubble(
          key: ValueKey('ai-msg-${message.id}'),
          message: message,
          canRetry: index == 0 && state.canSend,
          busyAction: open != null && open.$1 == message.id ? open.$2 : null,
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
    const tail = Radius.circular(AppRadius.xs);
    const round = Radius.circular(AppRadius.lg);
    final body = Column(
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
        if (message.status == AiMessageStatus.streaming && message.text.isEmpty)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox.square(
                dimension: 14,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              AppSpacing.hGap8,
              Flexible(
                child: Text(
                  l10n.studentAiThinking,
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              ),
            ],
          ),
        if (message.status == AiMessageStatus.stopped)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Text(
              l10n.studentAiStopped,
              style: tt.labelSmall?.copyWith(
                color: isUser ? cs.onPrimary : cs.onSurfaceVariant,
              ),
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
              key: const ValueKey('ai-retry'),
              onPressed: context.read<AiAssistantCubit>().retryLast,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(l10n.studentAiRetry),
            ),
        ],
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = (constraints.maxWidth * (isUser ? 0.82 : 1.0)).clamp(
          0.0,
          720.0,
        );
        final bubble = ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Semantics(
            label: isUser ? l10n.studentAiYou : l10n.studentAiTitle,
            container: true,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md + 2,
                vertical: AppSpacing.sm + 2,
              ),
              decoration: BoxDecoration(
                color: isUser ? cs.primary : cs.surfaceContainerLow,
                // Góc nhọn phía người gửi
                borderRadius: BorderRadiusDirectional.only(
                  topStart: round,
                  topEnd: round,
                  bottomStart: isUser ? round : tail,
                  bottomEnd: isUser ? tail : round,
                ),
              ),
              child: body,
            ),
          ),
        );
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs + 2),
          child: isUser
              ? Align(alignment: AlignmentDirectional.centerEnd, child: bubble)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const _AiAvatar(size: 28),
                        AppSpacing.hGap8,
                        Flexible(child: bubble),
                      ],
                    ),
                    // Thẻ hành động thẳng hàng với bong bóng
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: 28 + AppSpacing.sm,
                      ),
                      child: AiActionList(
                        message: message,
                        busyKey: busyAction,
                        onTap: onAction,
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.state,
    required this.onSubmit,
    required this.maxChipHeight,
  });

  final TextEditingController controller;
  final AiAssistantState state;
  final VoidCallback onSubmit;
  final double maxChipHeight;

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
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.sm,
            AppSpacing.sm,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (state.hasLessonContext)
                // Chữ to: chip cuộn trong giới hạn để ô nhập vẫn còn chỗ
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: maxChipHeight),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: _LessonChip(title: state.lesson!.title),
                  ),
                ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      key: const ValueKey('ai-input'),
                      controller: controller,
                      minLines: 1,
                      // Chữ to thì ít dòng hơn để không đẩy tràn màn
                      maxLines: MediaQuery.textScalerOf(context).scale(10) > 15
                          ? 3
                          : 5,
                      maxLength: aiMessageMaxRunes,
                      // Chỉ hiện counter khi gần giới hạn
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
                        hintText: l10n.studentAiInputHint,
                        filled: true,
                        fillColor: cs.surfaceContainerHigh,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.md,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: AppRadius.borderXl,
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: AppRadius.borderXl,
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: AppRadius.borderXl,
                          borderSide: BorderSide(color: cs.primary, width: 1.5),
                        ),
                      ),
                    ),
                  ),
                  AppSpacing.hGap8,
                  if (state.isResponding)
                    IconButton.filledTonal(
                      key: const ValueKey('ai-stop'),
                      tooltip: l10n.studentAiStop,
                      onPressed: context.read<AiAssistantCubit>().stop,
                      icon: const Icon(Icons.stop_rounded),
                    )
                  else
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: controller,
                      builder: (context, value, _) => IconButton.filled(
                        key: const ValueKey('ai-send'),
                        tooltip: l10n.studentAiSend,
                        onPressed: state.canSend && value.text.trim().isNotEmpty
                            ? onSubmit
                            : null,
                        icon: const Icon(Icons.arrow_upward_rounded),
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
