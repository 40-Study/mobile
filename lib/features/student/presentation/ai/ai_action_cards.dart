import 'package:flutter/material.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/bloc/ai/ai_assistant_cubit.dart';
import 'package:study/features/student/data/ai/ai_models.dart';
import 'package:study/features/student/data/messages/messages_repository.dart';
import 'package:study/features/student/presentation/messages/messages_failure_text.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Thẻ hành động dưới bong bóng AI: mỗi thẻ là một nút viền gọn
/// (icon theo kind + nhãn backend + ›), không phải card.
class AiActionList extends StatelessWidget {
  const AiActionList({
    super.key,
    required this.message,
    required this.onTap,
    this.busyKey,
    this.parent = false,
    this.teacher = false,
  });

  final AiChatMessage message;
  final ValueChanged<AiChatAction> onTap;

  /// Màn trợ lý phụ huynh: hiện cả kind phụ huynh; mặc định chỉ kind học viên.
  final bool parent;

  /// Màn trợ lý giảng viên: chỉ hiện kind giảng viên.
  final bool teacher;

  /// Thẻ đang mở (đang kiểm quyền) → khoá tạm.
  final String? busyKey;

  @override
  Widget build(BuildContext context) {
    final actions = [
      for (final a in message.visibleActions)
        if (teacher
            ? a.kind.teacher
            : parent
            ? a.kind.parent
            : a.kind.student)
          a,
    ];
    if (actions.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, action) in actions.indexed) ...[
            if (i > 0) const SizedBox(height: AppSpacing.xs + 2),
            AiActionButton(
              key: ValueKey('ai-action-${message.id}-${action.key}'),
              action: action,
              sent: message.sentActions.contains(action.key),
              busy: busyKey == action.key,
              onTap: () => onTap(action),
            ),
          ],
        ],
      ),
    );
  }
}

class AiActionButton extends StatelessWidget {
  const AiActionButton({
    super.key,
    required this.action,
    required this.sent,
    required this.busy,
    required this.onTap,
  });

  final AiChatAction action;
  final bool sent;
  final bool busy;
  final VoidCallback onTap;

  static IconData _icon(AiChatActionKind kind) => switch (kind) {
    AiChatActionKind.openLesson => Icons.play_circle_outline_rounded,
    AiChatActionKind.openCourse => Icons.menu_book_rounded,
    AiChatActionKind.messageTeacher ||
    AiChatActionKind.messageChild ||
    AiChatActionKind.messageStudent ||
    AiChatActionKind.messageParent => Icons.chat_bubble_outline_rounded,
    AiChatActionKind.addEvaluationNote => Icons.rate_review_outlined,
    AiChatActionKind.openTuition => Icons.receipt_long_outlined,
    AiChatActionKind.createPersonalEvent => Icons.event_available_outlined,
    AiChatActionKind.approveAbsenceRequest =>
      Icons.check_circle_outline_rounded,
    AiChatActionKind.rejectAbsenceRequest => Icons.cancel_outlined,
    AiChatActionKind.openClass => Icons.groups_outlined,
    AiChatActionKind.openGrading => Icons.grading_rounded,
    AiChatActionKind.openAbsenceRequests => Icons.assignment_late_outlined,
    AiChatActionKind.extendAssignmentDeadline => Icons.update_rounded,
    AiChatActionKind.createLeaveRequest => Icons.event_busy_outlined,
    AiChatActionKind.createClassSession ||
    AiChatActionKind.rescheduleClassSession => Icons.calendar_month_outlined,
    AiChatActionKind.cancelClassSession => Icons.event_busy_outlined,
    AiChatActionKind.startClassNow => Icons.videocam_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final success = context.tokens.success;
    final label = sent ? aiActionSentLabel(l10n, action) : action.label;
    final fg = sent ? success : cs.onSurface;
    final border = sent ? success.withValues(alpha: 0.4) : cs.outlineVariant;
    return Semantics(
      button: !sent,
      enabled: !sent && !busy,
      label: label,
      child: Material(
        color: cs.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.borderMd,
          side: BorderSide(color: border, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: sent || busy ? null : onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              // Nhãn đọc qua Semantics bên ngoài, tránh đọc 2 lần
              child: ExcludeSemantics(
                child: Row(
                  children: [
                    Icon(
                      _icon(action.kind),
                      size: 18,
                      color: sent ? success : cs.primary,
                    ),
                    AppSpacing.hGap8,
                    Expanded(
                      child: Text(
                        label,
                        style: tt.labelLarge?.copyWith(
                          color: fg,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    AppSpacing.hGap8,
                    if (busy)
                      const SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    else if (sent)
                      Icon(Icons.check_rounded, size: 18, color: success)
                    else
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

// Nhãn backend dạng "Gửi tin nhắn cho <tên>" → "Đã nhắn <tên>"
const _labelMessagePrefix = 'Gửi tin nhắn cho ';

String aiActionSentLabel(AppLocalizations l10n, AiChatAction action) {
  switch (action.kind) {
    case AiChatActionKind.addEvaluationNote:
      return l10n.parentAiActionSentNote;
    case AiChatActionKind.createPersonalEvent:
      return l10n.parentAiActionSentEvent;
    case AiChatActionKind.approveAbsenceRequest:
      return l10n.teacherAiSentApproved;
    case AiChatActionKind.rejectAbsenceRequest:
      return l10n.teacherAiSentRejected;
    case AiChatActionKind.extendAssignmentDeadline:
      return l10n.teacherAiSentExtended;
    case AiChatActionKind.createLeaveRequest:
      return l10n.teacherAiSentLeave;
    case AiChatActionKind.createClassSession:
      return l10n.teacherAiSentSessionCreated;
    case AiChatActionKind.rescheduleClassSession:
      return l10n.teacherAiSentRescheduled;
    case AiChatActionKind.cancelClassSession:
      return l10n.teacherAiSentCancelled;
    case AiChatActionKind.startClassNow:
      return l10n.teacherAiSentStarted;
    default:
  }
  final label = action.label;
  if (label.startsWith(_labelMessagePrefix)) {
    final name = label.substring(_labelMessagePrefix.length).trim();
    if (name.isNotEmpty) return l10n.studentAiActionSentTo(name);
  }
  return l10n.studentAiActionSent;
}

/// Lỗi gửi tin: chặn/không được nhắn thì nói rõ, còn lại câu chung.
String aiActionSendFailureText(AppLocalizations l10n, Failure failure) =>
    switch (failure) {
      ServerFailure(code: conversationBlockedCode) ||
      ServerFailure(code: conversationNotAllowedCode) ||
      UnauthorizedFailure() => messagesFailureText(l10n, failure),
      _ => l10n.studentAiActionSendFailed,
    };

/// Sheet xem trước tin soạn sẵn của thẻ `message_teacher`; sửa được rồi gửi.
/// Trả true khi đã gửi xong.
Future<bool> showAiMessageSheet(
  BuildContext context, {
  required AiChatAction action,
  required Future<Failure?> Function(String text) send,
}) async {
  final sent = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => AiMessageSheet(action: action, send: send),
  );
  return sent ?? false;
}

class AiMessageSheet extends StatefulWidget {
  const AiMessageSheet({super.key, required this.action, required this.send});

  final AiChatAction action;
  final Future<Failure?> Function(String text) send;

  @override
  State<AiMessageSheet> createState() => _AiMessageSheetState();
}

class _AiMessageSheetState extends State<AiMessageSheet> {
  late final _text = TextEditingController(text: _initialText());
  bool _sending = false;
  Failure? _failure;

  String _initialText() {
    final runes = (widget.action.text ?? '').runes;
    return String.fromCharCodes(runes.take(aiActionMessageMaxRunes));
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _text.text.trim();
    if (_sending || text.isEmpty) return;
    setState(() {
      _sending = true;
      _failure = null;
    });
    final failure = await widget.send(text);
    if (!mounted) return;
    if (failure == null) {
      Navigator.of(context).pop(true);
      return;
    }
    // Giữ nguyên chữ đã sửa để thử lại
    setState(() {
      _sending = false;
      _failure = failure;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final failure = _failure;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.action.label,
              style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            AppSpacing.vGap4,
            Text(
              l10n.studentAiActionDraftHint,
              style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
            AppSpacing.vGap16,
            TextField(
              key: const ValueKey('ai-action-message-input'),
              controller: _text,
              enabled: !_sending,
              minLines: 3,
              maxLines: 6,
              maxLength: aiActionMessageMaxRunes,
              textInputAction: TextInputAction.newline,
              decoration: InputDecoration(
                labelText: l10n.studentAiActionMessageLabel,
                alignLabelWithHint: true,
                border: OutlineInputBorder(borderRadius: AppRadius.borderMd),
                helperText: failure == null
                    ? l10n.studentAiActionSendVia
                    : null,
                helperMaxLines: 2,
                errorText: failure == null
                    ? null
                    : aiActionSendFailureText(l10n, failure),
                errorMaxLines: 3,
              ),
            ),
            AppSpacing.vGap16,
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    key: const ValueKey('ai-action-cancel'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text(l10n.cancel),
                  ),
                ),
                AppSpacing.hGap12,
                Expanded(
                  child: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _text,
                    builder: (context, value, _) => FilledButton.icon(
                      key: const ValueKey('ai-action-send'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      onPressed: _sending || value.text.trim().isEmpty
                          ? null
                          : _submit,
                      icon: _sending
                          ? SizedBox.square(
                              dimension: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: cs.onSurface,
                              ),
                            )
                          : const Icon(Icons.send_rounded, size: 18),
                      label: Text(
                        _sending
                            ? l10n.studentAiActionSending
                            : failure != null
                            ? l10n.studentAiRetry
                            : l10n.studentAiActionSend,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
