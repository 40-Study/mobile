import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/ai/ai_assistant_cubit.dart';
import 'package:study/features/student/data/ai/ai_models.dart';
import 'package:study/features/student/presentation/ai/ai_failure_text.dart';
import 'package:study/features/student/presentation/ai/ai_markdown_view.dart';
import 'package:study/l10n/app_localizations.dart';

/// Màn trợ lý AI; cần [AiAssistantCubit] ở trên cây (xem `openAiAssistant`).
class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  final _input = TextEditingController();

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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.studentAiTitle),
        actions: [
          BlocSelector<AiAssistantCubit, AiAssistantState, bool>(
            selector: (s) => s.messages.isNotEmpty && !s.isResponding,
            builder: (context, enabled) => IconButton(
              key: const ValueKey('ai-new-chat'),
              tooltip: l10n.studentAiNewChat,
              icon: const Icon(Icons.add_comment_outlined),
              onPressed: enabled
                  ? context.read<AiAssistantCubit>().newConversation
                  : null,
            ),
          ),
        ],
      ),
      body: BlocBuilder<AiAssistantCubit, AiAssistantState>(
        builder: (context, state) {
          final showBanner = state.health == AiHealthStatus.down;
          return LayoutBuilder(
            builder: (context, constraints) => Column(
              children: [
                if (showBanner || state.hasLessonContext)
                  // Giới hạn header khi chữ to để list + ô nhập vẫn còn chỗ
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: constraints.maxHeight * 0.3,
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          if (showBanner) const _UnavailableBanner(),
                          if (state.hasLessonContext)
                            _LessonChip(title: state.lesson!.title),
                        ],
                      ),
                    ),
                  ),
                Expanded(
                  child: state.messages.isEmpty
                      ? const _EmptyView()
                      : _MessageList(state: state),
                ),
                _Composer(controller: _input, state: state, onSubmit: _submit),
              ],
            ),
          );
        },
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
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.cloud_off_rounded, color: cs.onErrorContainer),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.studentAiUnavailable,
                    style: TextStyle(color: cs.onErrorContainer),
                  ),
                ),
              ],
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                key: const ValueKey('ai-health-retry'),
                onPressed: context.read<AiAssistantCubit>().checkHealth,
                child: Text(l10n.studentAiRetry),
              ),
            ),
          ],
        ),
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: InputChip(
          key: const ValueKey('ai-lesson-chip'),
          avatar: const Icon(Icons.menu_book_rounded, size: 18),
          label: Text(
            l10n.studentAiAskingAbout(title),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          deleteButtonTooltipMessage: l10n.studentAiRemoveContext,
          onDeleted: context.read<AiAssistantCubit>().removeLessonContext,
        ),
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
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.auto_awesome_rounded, size: 40, color: cs.primary),
              const SizedBox(height: 12),
              Text(
                l10n.studentAiEmptyTitle,
                style: tt.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.studentAiDisclaimer,
                style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MessageList extends StatelessWidget {
  const _MessageList({required this.state});

  final AiAssistantState state;

  @override
  Widget build(BuildContext context) {
    final messages = state.messages;
    // reverse: tự dính đáy khi câu trả lời dài dần
    return ListView.builder(
      key: const ValueKey('ai-message-list'),
      reverse: true,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[messages.length - 1 - index];
        return _MessageBubble(
          key: ValueKey('ai-msg-${message.id}'),
          message: message,
          canRetry: index == 0 && state.canSend,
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
  });

  final AiChatMessage message;
  final bool canRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final isUser = message.isUser;
    final failure = message.failure;
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = (constraints.maxWidth * (isUser ? 0.85 : 0.95)).clamp(
          0.0,
          720.0,
        );
        return Align(
          alignment: isUser
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Semantics(
              label: isUser ? l10n.studentAiYou : l10n.studentAiTitle,
              container: true,
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 4),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isUser ? cs.primaryContainer : cs.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                  border: isUser ? null : Border.all(color: cs.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isUser)
                      Text(
                        message.text,
                        style: tt.bodyMedium?.copyWith(
                          color: cs.onPrimaryContainer,
                        ),
                      )
                    else if (message.text.isNotEmpty)
                      AiMarkdownView(text: message.text),
                    if (message.status == AiMessageStatus.streaming &&
                        message.text.isEmpty)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox.square(
                            dimension: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              l10n.studentAiThinking,
                              style: tt.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    if (message.status == AiMessageStatus.stopped)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          l10n.studentAiStopped,
                          style: tt.labelSmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                    if (message.status == AiMessageStatus.failed &&
                        failure != null) ...[
                      if (message.text.isNotEmpty) const SizedBox(height: 8),
                      Text(
                        aiFailureText(l10n, failure),
                        style: tt.bodySmall?.copyWith(color: cs.error),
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
                ),
              ),
            ),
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
  });

  final TextEditingController controller;
  final AiAssistantState state;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.surface,
      elevation: 2,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          child: Row(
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
                  ),
                ),
              ),
              const SizedBox(width: 4),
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
                    icon: const Icon(Icons.send_rounded),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
