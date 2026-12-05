import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/live_ai/bloc/live_ai_ask_cubit.dart';
import 'package:study/features/live_ai/data/live_ai_models.dart';
import 'package:study/features/live_ai/presentation/live_ai_failure_text.dart';
import 'package:study/features/student/presentation/ai/ai_markdown_view.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Tab "Hỏi AI" trong phòng live của học viên: dòng ngữ cảnh, tóm tắt +
/// gợi ý khi trống, hội thoại SSE. Cần [LiveAiAskCubit] phía trên.
class LiveAiAskPanel extends StatefulWidget {
  const LiveAiAskPanel({super.key});

  @override
  State<LiveAiAskPanel> createState() => _LiveAiAskPanelState();
}

class _LiveAiAskPanelState extends State<LiveAiAskPanel> {
  final _draft = TextEditingController();
  late final LiveAiAskCubit _cubit;

  @override
  void initState() {
    super.initState();
    // Chỉ hỏi trạng thái khi tab đang hiện (TabBarView bỏ tab khuất)
    _cubit = context.read<LiveAiAskCubit>()..startPolling();
  }

  @override
  void dispose() {
    _cubit.stopPolling();
    _draft.dispose();
    super.dispose();
  }

  void _send([String? text]) {
    final value = (text ?? _draft.text).trim();
    if (value.isEmpty || value.runes.length > liveAiQuestionMaxRunes) return;
    if (!_cubit.state.canSend) return;
    if (text == null) _draft.clear();
    _cubit.send(value);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LiveAiAskCubit, LiveAiAskState>(
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ContextLine(state: state),
            Expanded(
              child: state.messages.isEmpty
                  ? _EmptyView(state: state, onAsk: _send)
                  : _MessageList(state: state),
            ),
            _Composer(controller: _draft, state: state, onSubmit: _send),
          ],
        );
      },
    );
  }
}

class _ContextLine extends StatelessWidget {
  const _ContextLine({required this.state});

  final LiveAiAskState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final tokens = context.tokens;
    final info = state.status?.context;
    final summary = state.status?.summary ?? const <String>[];
    final ready = info != null && (!info.isEmpty || summary.isNotEmpty);
    final String text;
    if (info != null && info.hasTranscript) {
      final follow = l10n.liveAiFollowing(
        info.segmentCount,
        liveAiTimestamp(info.lastEnd),
      );
      text = info.hasMaterials
          ? '$follow · ${l10n.liveAiWithMaterials}'
          : follow;
    } else if (ready) {
      text = l10n.liveAiMaterialsOnly;
    } else {
      text = l10n.liveAiWaiting;
    }
    final fg = ready ? tokens.onSuccessContainer : cs.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.sm,
        0,
      ),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Container(
                key: const ValueKey('live-ai-context'),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: ready
                      ? tokens.successContainer
                      : cs.surfaceContainerHigh,
                  borderRadius: AppRadius.borderXl,
                ),
                child: Text(
                  text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: tt.labelMedium?.copyWith(color: fg),
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: l10n.liveAiRefresh,
            onPressed: context.read<LiveAiAskCubit>().refreshStatus,
            icon: const Icon(Icons.refresh_rounded, size: 20),
          ),
          if (state.messages.isNotEmpty)
            IconButton(
              key: const ValueKey('live-ai-new-chat'),
              tooltip: l10n.studentAiNewChat,
              onPressed: context.read<LiveAiAskCubit>().newConversation,
              icon: const Icon(Icons.add_comment_outlined, size: 20),
            ),
        ],
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView({required this.state, required this.onAsk});

  final LiveAiAskState state;
  final ValueChanged<String> onAsk;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final summary = (state.status?.summary ?? const <String>[]).take(4);
    final suggestions = [
      l10n.liveAiSuggestion1,
      l10n.liveAiSuggestion2,
      l10n.liveAiSuggestion3,
    ];
    Widget title(String text) => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.sm),
      child: Text(
        text,
        style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      children: [
        Text(
          l10n.liveAiEmptyHint,
          style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
        ),
        if (summary.isNotEmpty) ...[
          title(l10n.liveAiSummaryTitle),
          for (final line in summary)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('•  ', style: tt.bodyMedium),
                  Expanded(child: Text(line, style: tt.bodyMedium)),
                ],
              ),
            ),
        ],
        title(l10n.liveAiSuggestionsTitle),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final s in suggestions)
              ActionChip(
                label: Text(s),
                onPressed: state.canSend ? () => onAsk(s) : null,
              ),
          ],
        ),
      ],
    );
  }
}

class _MessageList extends StatelessWidget {
  const _MessageList({required this.state});

  final LiveAiAskState state;

  @override
  Widget build(BuildContext context) {
    final messages = state.messages;
    // reverse: tự dính đáy khi câu trả lời dài dần
    return ListView.builder(
      key: const ValueKey('live-ai-messages'),
      reverse: true,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[messages.length - 1 - index];
        return _Bubble(
          key: ValueKey('live-ai-msg-${message.id}'),
          message: message,
          canRetry: index == 0 && state.canSend,
        );
      },
    );
  }
}

final _timestamp = RegExp(r'\[(\d{1,2}:\d{2}(?::\d{2})?)\]');

/// Mốc `[mm:ss]` ngoài khối code → `code` để hiện dạng chip.
String liveAiDecorateTimestamps(String text) {
  final parts = text.split('```');
  for (var i = 0; i < parts.length; i += 2) {
    parts[i] = parts[i].replaceAllMapped(_timestamp, (m) => '`${m[1]}`');
  }
  return parts.join('```');
}

class _Bubble extends StatelessWidget {
  const _Bubble({super.key, required this.message, required this.canRetry});

  final AiChatMessage message;
  final bool canRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final isUser = message.isUser;
    final failure = message.failure;
    final status = message.status;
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
          AiMarkdownView(text: liveAiDecorateTimestamps(message.text)),
        if (status == AiMessageStatus.streaming && message.text.isEmpty)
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
                  l10n.liveAiReading,
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              ),
            ],
          ),
        if (status == AiMessageStatus.stopped)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Text(
              l10n.studentAiStopped,
              style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
        if (status == AiMessageStatus.failed && failure != null) ...[
          if (message.text.isNotEmpty) AppSpacing.vGap8,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.error_outline_rounded, size: 16, color: cs.error),
              AppSpacing.hGap4,
              Expanded(
                child: Text(
                  liveAiFailureText(l10n, failure),
                  style: tt.bodySmall?.copyWith(color: cs.error),
                ),
              ),
            ],
          ),
        ],
        if (canRetry &&
            !isUser &&
            (status == AiMessageStatus.failed ||
                status == AiMessageStatus.stopped))
          TextButton.icon(
            key: const ValueKey('live-ai-retry'),
            onPressed: context.read<LiveAiAskCubit>().retryLast,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: Text(l10n.studentAiRetry),
          ),
      ],
    );
    const tail = Radius.circular(AppRadius.xs);
    const round = Radius.circular(AppRadius.lg);
    return LayoutBuilder(
      builder: (context, constraints) {
        final bubble = ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: constraints.maxWidth * (isUser ? 0.82 : 1.0),
          ),
          child: Semantics(
            label: isUser ? l10n.studentAiYou : l10n.studentAiTitle,
            container: true,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: isUser ? cs.primary : cs.surfaceContainerLow,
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
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Align(
            alignment: isUser
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
            child: bubble,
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
  final LiveAiAskState state;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final border = OutlineInputBorder(
      borderRadius: AppRadius.borderXl,
      borderSide: BorderSide.none,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(top: BorderSide(color: cs.outlineVariant)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.sm,
          AppSpacing.sm,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                key: const ValueKey('live-ai-input'),
                controller: controller,
                minLines: 1,
                maxLines: 3,
                maxLength: liveAiQuestionMaxRunes,
                buildCounter:
                    (
                      context, {
                      required currentLength,
                      required isFocused,
                      required maxLength,
                    }) => currentLength > liveAiQuestionMaxRunes - 200
                    ? Text('$currentLength/$maxLength')
                    : null,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => onSubmit(),
                decoration: InputDecoration(
                  hintText: l10n.liveAiInputHint,
                  filled: true,
                  fillColor: cs.surfaceContainerHigh,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.md,
                  ),
                  border: border,
                  enabledBorder: border,
                  focusedBorder: border.copyWith(
                    borderSide: BorderSide(color: cs.primary, width: 1.5),
                  ),
                ),
              ),
            ),
            AppSpacing.hGap8,
            if (state.isResponding)
              IconButton.filledTonal(
                key: const ValueKey('live-ai-stop'),
                tooltip: l10n.studentAiStop,
                onPressed: context.read<LiveAiAskCubit>().stop,
                icon: const Icon(Icons.stop_rounded),
              )
            else
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (context, value, _) {
                  final text = value.text.trim();
                  final ok =
                      text.isNotEmpty &&
                      text.runes.length <= liveAiQuestionMaxRunes;
                  return IconButton.filled(
                    key: const ValueKey('live-ai-send'),
                    tooltip: l10n.studentAiSend,
                    onPressed: ok ? onSubmit : null,
                    icon: const Icon(Icons.send_rounded),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
