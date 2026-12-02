import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/student/bloc/live/student_live_chat_cubit.dart';
import 'package:study/features/student/bloc/live/student_live_chat_state.dart';
import 'package:study/features/student/data/live/student_live_collab_models.dart';
import 'package:study/features/student/presentation/live/student_live_failure_text.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Panel chat trong phòng live. [controller] do màn giữ để không mất nháp khi xoay.
class StudentLiveChatPanel extends StatefulWidget {
  const StudentLiveChatPanel({super.key, required this.controller});

  final TextEditingController controller;

  @override
  State<StudentLiveChatPanel> createState() => _StudentLiveChatPanelState();
}

class _StudentLiveChatPanelState extends State<StudentLiveChatPanel> {
  // Giữ ref để detach trong dispose (context không còn dùng được)
  late final StudentLiveChatCubit _cubit;

  TextEditingController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    // Báo cubit có người xem → mới refresh REST khi có tin mới
    _cubit = context.read<StudentLiveChatCubit>()..viewAttached();
  }

  @override
  void dispose() {
    _cubit.viewDetached();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocListener<StudentLiveChatCubit, StudentLiveChatState>(
      // Gửi xong mới xoá ô nhập; lỗi thì giữ nháp để gửi lại
      listenWhen: (prev, next) => prev.sentCount != next.sentCount,
      listener: (context, state) => controller.clear(),
      child: BlocListener<StudentLiveChatCubit, StudentLiveChatState>(
        listenWhen: (prev, next) => prev.sendIssueId != next.sendIssueId,
        listener: (context, state) {
          final failure = state.sendFailure;
          final text = switch (state.sendIssue) {
            StudentLiveChatSendIssue.tooLong => l10n.studentLiveChatTooLong(
              StudentLiveChatCubit.maxLength,
            ),
            StudentLiveChatSendIssue.repeated => l10n.studentLiveChatRepeated,
            StudentLiveChatSendIssue.failed when failure != null =>
              studentLiveFailureText(l10n, failure),
            _ => l10n.errorUnknown,
          };
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(text)));
        },
        // Khung thấp (ngang/chữ lớn): ghim gọn 1 dòng để chừa chỗ cho tin
        child: LayoutBuilder(
          builder: (context, constraints) => Column(
            children: [
              _PinnedStrip(compact: constraints.maxHeight < 360),
              const Expanded(child: _MessageList()),
              _Composer(controller: controller),
            ],
          ),
        ),
      ),
    );
  }
}

class _PinnedStrip extends StatelessWidget {
  const _PinnedStrip({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return BlocSelector<
      StudentLiveChatCubit,
      StudentLiveChatState,
      List<StudentLiveChatMessage>
    >(
      selector: (state) => state.pinned,
      builder: (context, pinned) {
        if (pinned.isEmpty) return const SizedBox.shrink();
        // Ghim mới nhất lên đầu, tối đa 2 để không chiếm chỗ chat
        final shown = pinned.reversed.take(compact ? 1 : 2).toList();
        return Material(
          color: theme.colorScheme.secondaryContainer,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.push_pin,
                  size: 16,
                  color: theme.colorScheme.onSecondaryContainer,
                  semanticLabel: l10n.studentLiveChatPinned,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final m in shown)
                        Text(
                          m.message,
                          maxLines: compact ? 1 : 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSecondaryContainer,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MessageList extends StatelessWidget {
  const _MessageList();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return BlocBuilder<StudentLiveChatCubit, StudentLiveChatState>(
      builder: (context, state) {
        final cubit = context.read<StudentLiveChatCubit>();
        final failure = state.failure;
        switch (state.status) {
          case StudentLiveChatStatus.initial:
          case StudentLiveChatStatus.loading:
            if (state.messages.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
          case StudentLiveChatStatus.failure:
            return _CenterMessage(
              text: failure == null
                  ? l10n.studentLiveChatLoadError
                  : studentLiveFailureText(l10n, failure),
              action: TextButton(
                onPressed: cubit.retry,
                child: Text(l10n.tryAgainButton),
              ),
            );
          case StudentLiveChatStatus.success:
            break;
        }
        final messages = state.messages;
        if (messages.isEmpty) {
          return _CenterMessage(text: l10n.studentLiveChatEmpty);
        }
        final extra = state.hasMore ? 1 : 0;
        // reverse: tin mới nhất ở đáy, tự bám đáy khi có tin mới
        return ListView.builder(
          reverse: true,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          itemCount: messages.length + extra,
          itemBuilder: (context, index) {
            if (index == messages.length) {
              return Center(
                child: state.isLoadingMore
                    ? const Padding(
                        padding: EdgeInsets.all(8),
                        child: SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : TextButton(
                        onPressed: cubit.loadMore,
                        child: Text(l10n.studentLiveChatLoadOlder),
                      ),
              );
            }
            final message = messages[messages.length - 1 - index];
            return _Bubble(
              message: message,
              mine: state.isMine(message),
              theme: theme,
            );
          },
        );
      },
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.message,
    required this.mine,
    required this.theme,
  });

  final StudentLiveChatMessage message;
  final bool mine;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = theme.colorScheme;
    final name = mine
        ? l10n.studentLiveChatYou
        : (message.userName ?? l10n.studentLiveChatUnknownSender);
    final time = message.createdAt == null
        ? ''
        : DateFormat.Hm().format(message.createdAt!.toLocal());
    final meta = message.isPending
        ? l10n.studentLiveChatSending
        : [name, if (time.isNotEmpty) time].join(' · ');
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.8,
        ),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: mine
                ? scheme.primaryContainer
                : scheme.surfaceContainerHighest,
            // Góc phía người gửi vuông hơn, kiểu bong bóng chat
            borderRadius: BorderRadiusDirectional.only(
              topStart: const Radius.circular(AppRadius.lg),
              topEnd: const Radius.circular(AppRadius.lg),
              bottomStart: Radius.circular(mine ? AppRadius.lg : AppRadius.xs),
              bottomEnd: Radius.circular(mine ? AppRadius.xs : AppRadius.lg),
            ),
          ),
          child: Column(
            crossAxisAlignment: mine
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              Text(
                meta,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: mine
                      ? scheme.onPrimaryContainer
                      : scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                message.message,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: mine ? scheme.onPrimaryContainer : scheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocSelector<StudentLiveChatCubit, StudentLiveChatState, bool>(
      selector: (state) =>
          state.isSending || state.status != StudentLiveChatStatus.success,
      builder: (context, disabled) {
        void submit() {
          if (disabled) return;
          context.read<StudentLiveChatCubit>().send(controller.text);
        }

        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.sm,
              AppSpacing.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    minLines: 1,
                    maxLines: 3,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => submit(),
                    maxLength: StudentLiveChatCubit.maxLength,
                    maxLengthEnforcement: MaxLengthEnforcement.enforced,
                    // Chỉ hiện bộ đếm khi gần chạm giới hạn
                    buildCounter:
                        (
                          context, {
                          required currentLength,
                          required isFocused,
                          maxLength,
                        }) => currentLength > (maxLength ?? 0) - 100
                        ? Text('$currentLength/$maxLength')
                        : null,
                    decoration: InputDecoration(
                      hintText: l10n.studentLiveChatHint,
                      isDense: true,
                      filled: true,
                      fillColor: Theme.of(
                        context,
                      ).colorScheme.surfaceContainerHigh,
                      border: OutlineInputBorder(
                        borderRadius: AppRadius.borderXl,
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                AppSpacing.hGap4,
                IconButton.filled(
                  tooltip: l10n.studentLiveChatSend,
                  onPressed: disabled ? null : submit,
                  icon: const Icon(Icons.send_rounded),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CenterMessage extends StatelessWidget {
  const _CenterMessage({required this.text, this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            ?action,
          ],
        ),
      ),
    );
  }
}
