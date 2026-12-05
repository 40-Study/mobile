import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_cubit.dart';
import 'package:study/features/parent/data/ai/parent_personal_event_api.dart';
import 'package:study/features/parent/presentation/learning/course_detail/parent_course_detail_screen.dart';
import 'package:study/features/parent/presentation/payment/parent_payment_screen.dart';
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';
import 'package:study/features/parent/repository/evaluation/parent_child_sessions_repository.dart';
import 'package:study/features/student/bloc/ai/ai_assistant_cubit.dart'
    show aiActionMessageMaxRunes;
import 'package:study/features/student/data/ai/ai_models.dart';
import 'package:study/features/student/data/messages/messages_repository.dart';
import 'package:study/features/student/presentation/ai/ai_action_cards.dart'
    show aiActionSendFailureText;
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/utils/network_failure_text.dart';

/// Giới hạn của `POST /me/events` (dto.CreatePersonalEventDTO, aiEventNoteMax).
const _eventTitleMaxRunes = 255;
const _eventNoteMaxRunes = 1000;

/// Các API sẵn có mà thẻ hành động phụ huynh gọi sau khi người dùng xác nhận.
/// Tách ra để test thay bằng bản giả.
abstract interface class ParentAiActionGateway {
  /// Mở cuộc trò chuyện 1-1 rồi gửi tin (`/conversations/direct` + messages).
  Future<Failure?> sendMessage(String recipientUserId, String text);

  /// `POST /parent/children/:child_id/session-evaluations/:evaluation_id/note`.
  Future<Failure?> saveEvaluationNote(
    String childId,
    String evaluationId,
    String note,
  );

  /// `POST /me/events`.
  Future<Failure?> createPersonalEvent(ParentPersonalEventDraft draft);

  /// Tab Học phí của con (màn học phí phụ huynh, đã chọn sẵn con).
  Future<void> openTuition(BuildContext context, String childId);

  /// Chi tiết khoá học dạng phụ huynh, theo con đang hỏi.
  Future<void> openCourse(
    BuildContext context,
    String courseId, {
    required String childId,
  });
}

/// Mặc định: repository trong DI, màn mở bằng [parentScopedRoute].
class AppParentAiActionGateway implements ParentAiActionGateway {
  const AppParentAiActionGateway();

  @override
  Future<Failure?> sendMessage(String recipientUserId, String text) async {
    final repo = diContainer<MessagesRepository>();
    final opened = await repo.openDirect(recipientUserId);
    final conversation = opened.valueOrNull;
    if (conversation == null) return opened.errorOrNull;
    return (await repo.sendMessage(conversation.id, text)).errorOrNull;
  }

  @override
  Future<Failure?> saveEvaluationNote(
    String childId,
    String evaluationId,
    String note,
  ) async => (await ParentChildSessionsRepository.fromDi().saveNote(
    childId,
    evaluationId,
    note,
  )).errorOrNull;

  @override
  Future<Failure?> createPersonalEvent(ParentPersonalEventDraft draft) async =>
      (await ParentPersonalEventApi(
        diContainer<Dio>(),
      ).create(draft)).errorOrNull;

  @override
  Future<void> openTuition(BuildContext context, String childId) {
    // Màn học phí đọc con đang chọn của scope → chọn TRƯỚC khi push
    context.read<ParentChildScopeCubit?>()?.childSelected(childId);
    final title = AppLocalizations.of(context)!.parentP4HeaderTitle;
    return Navigator.of(context).push(
      parentScopedRoute<void>(
        context,
        (_) => Scaffold(
          appBar: AppBar(title: Text(title)),
          body: const ParentPaymentScreen(),
        ),
      ),
    );
  }

  @override
  Future<void> openCourse(
    BuildContext context,
    String courseId, {
    required String childId,
  }) {
    final name = context
        .read<ParentChildScopeCubit?>()
        ?.state
        .childById(childId)
        ?.name;
    return Navigator.of(context).push(
      parentScopedRoute<void>(
        context,
        (_) => ParentCourseDetailScreen(
          courseId: courseId,
          childId: childId,
          childName: name ?? '',
        ),
      ),
    );
  }
}

/// Chạy thẻ hành động AI của phụ huynh cho con [childId].
///
/// Trả true khi đã GỬI xong (tin nhắn, lời nhắn phiếu đánh giá, sự kiện lịch)
/// để thẻ đổi sang "Đã …"; false khi huỷ, lỗi, hoặc thẻ chỉ điều hướng
/// (open_tuition, open_course). Lỗi/hết quyền: snackbar đỏ, thẻ giữ nguyên.
Future<bool> runParentAiAction(
  BuildContext context,
  AiChatAction action, {
  required String childId,
  ParentAiActionGateway gateway = const AppParentAiActionGateway(),
}) async {
  switch (action.kind) {
    case AiChatActionKind.messageChild || AiChatActionKind.messageTeacher:
      final recipient = action.recipientUserId;
      if (recipient == null || recipient.isEmpty) return false;
      final l10n = AppLocalizations.of(context)!;
      final sent = await _showTextSheet(
        context,
        title: action.label,
        subtitle: l10n.studentAiActionDraftHint,
        initialText: action.text ?? '',
        maxRunes: aiActionMessageMaxRunes,
        helper: action.kind == AiChatActionKind.messageChild
            ? l10n.parentAiActionSendToChild
            : l10n.parentAiActionSendToTeacher,
        send: (text) => gateway.sendMessage(recipient, text),
        failureText: aiActionSendFailureText,
      );
      if (sent && context.mounted) {
        _toast(context, l10n.studentAiActionSentToast);
      }
      return sent;
    case AiChatActionKind.addEvaluationNote:
      // Phiếu thuộc con trong payload (backend đã kiểm); thiếu thì con đang hỏi
      final child = action.childId ?? childId;
      final l10n = AppLocalizations.of(context)!;
      Failure? denied;
      final sent = await _showTextSheet(
        context,
        title: l10n.parentAiActionNoteTitle,
        subtitle: action.label,
        initialText: action.evaluationNote ?? '',
        maxRunes: aiEvaluationNoteMaxRunes,
        helper: l10n.parentAiActionNoteMax(aiEvaluationNoteMaxRunes),
        send: (text) async {
          final failure = await gateway.saveEvaluationNote(
            child,
            action.targetId,
            text,
          );
          if (_isDenied(failure)) denied = failure;
          return failure;
        },
        failureText: _noteFailureText,
        closeOnFailure: _isDenied,
      );
      if (!context.mounted) return sent;
      if (denied != null) {
        _toast(context, l10n.parentAiActionProgressRevoked, error: true);
      } else if (sent) {
        _toast(context, l10n.parentAiActionNoteToast);
      }
      return sent;
    case AiChatActionKind.createPersonalEvent:
      final draft = _eventDraft(action);
      if (draft == null) return false;
      final sent =
          await showModalBottomSheet<bool>(
            context: context,
            isScrollControlled: true,
            useSafeArea: true,
            showDragHandle: true,
            builder: (_) => ParentAiEventSheet(
              initial: draft,
              send: gateway.createPersonalEvent,
            ),
          ) ??
          false;
      if (sent && context.mounted) {
        _toast(context, AppLocalizations.of(context)!.parentAiActionEventToast);
      }
      return sent;
    case AiChatActionKind.openTuition:
      await gateway.openTuition(context, action.childId ?? childId);
      return false;
    case AiChatActionKind.openCourse:
      await gateway.openCourse(context, action.targetId, childId: childId);
      return false;
    case AiChatActionKind.openLesson:
      // Phụ huynh không mở bài học; backend không đề xuất cho vai PARENT
      return false;
    // Kind giảng viên: màn phụ huynh đã lọc bỏ
    default:
      return false;
  }
}

bool _isDenied(Failure? f) =>
    f is UnauthorizedFailure || (f is ServerFailure && f.statusCode == 403);

String _noteFailureText(AppLocalizations l10n, Failure failure) =>
    switch (failure) {
      NetworkFailure() => networkFailureText(l10n, failure),
      ServerFailure(code: 'ERR_NOTE_TOO_LONG') => l10n.parentEvalNoteTooLong(
        aiEvaluationNoteMaxRunes,
      ),
      _ => l10n.studentAiActionSendFailed,
    };

ParentPersonalEventDraft? _eventDraft(AiChatAction action) {
  final title = action.eventTitle;
  final start = action.eventStart;
  final end = action.eventEnd;
  if (title == null || start == null || end == null) return null;
  return ParentPersonalEventDraft(
    title: title,
    start: start.toLocal(),
    end: end.toLocal(),
    description: action.eventDescription,
  );
}

void _toast(BuildContext context, String text, {bool error = false}) {
  final cs = Theme.of(context).colorScheme;
  ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        backgroundColor: error ? cs.error : null,
        content: Text(
          text,
          style: error
              ? Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: cs.onError)
              : null,
        ),
      ),
    );
}

Future<bool> _showTextSheet(
  BuildContext context, {
  required String title,
  required String subtitle,
  required String initialText,
  required int maxRunes,
  required String helper,
  required Future<Failure?> Function(String text) send,
  required String Function(AppLocalizations, Failure) failureText,
  bool Function(Failure?)? closeOnFailure,
}) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => ParentAiTextSheet(
        title: title,
        subtitle: subtitle,
        initialText: initialText,
        maxRunes: maxRunes,
        helper: helper,
        send: send,
        failureText: failureText,
        closeOnFailure: closeOnFailure,
      ),
    ) ??
    false;

/// Sheet xem trước nội dung trợ lý soạn sẵn (tin nhắn / lời nhắn phiếu đánh
/// giá), sửa được rồi gửi. Pop true khi gửi xong.
class ParentAiTextSheet extends StatefulWidget {
  const ParentAiTextSheet({
    super.key,
    required this.title,
    required this.subtitle,
    required this.initialText,
    required this.maxRunes,
    required this.helper,
    required this.send,
    required this.failureText,
    this.closeOnFailure,
  });

  final String title;
  final String subtitle;
  final String initialText;
  final int maxRunes;
  final String helper;
  final Future<Failure?> Function(String text) send;
  final String Function(AppLocalizations, Failure) failureText;

  /// Lỗi đóng sheet (vd hết quyền) để màn gọi báo snackbar đỏ.
  final bool Function(Failure?)? closeOnFailure;

  @override
  State<ParentAiTextSheet> createState() => _ParentAiTextSheetState();
}

class _ParentAiTextSheetState extends State<ParentAiTextSheet> {
  late final _text = TextEditingController(
    text: String.fromCharCodes(widget.initialText.runes.take(widget.maxRunes)),
  );
  bool _sending = false;
  Failure? _failure;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _text.text.trim();
    if (_sending || text.isEmpty || text.runes.length > widget.maxRunes) {
      return;
    }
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
    if (widget.closeOnFailure?.call(failure) ?? false) {
      Navigator.of(context).pop(false);
      return;
    }
    // Giữ chữ đã sửa để thử lại
    setState(() {
      _sending = false;
      _failure = failure;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final failure = _failure;
    return _SheetFrame(
      title: widget.title,
      subtitle: widget.subtitle,
      body: TextField(
        key: const ValueKey('parent-ai-action-input'),
        controller: _text,
        enabled: !_sending,
        minLines: 3,
        maxLines: 6,
        maxLength: widget.maxRunes,
        textInputAction: TextInputAction.newline,
        decoration: InputDecoration(
          labelText: l10n.parentAiActionContentLabel,
          alignLabelWithHint: true,
          border: OutlineInputBorder(borderRadius: AppRadius.borderMd),
          helperText: failure == null ? widget.helper : null,
          helperMaxLines: 2,
          errorText: failure == null ? null : widget.failureText(l10n, failure),
          errorMaxLines: 3,
        ),
      ),
      action: ValueListenableBuilder<TextEditingValue>(
        valueListenable: _text,
        builder: (context, value, _) => _SubmitButton(
          key: const ValueKey('parent-ai-action-send'),
          sending: _sending,
          icon: Icons.send_rounded,
          label: failure != null
              ? l10n.studentAiRetry
              : l10n.studentAiActionSend,
          onPressed: value.text.trim().isEmpty ? null : _submit,
        ),
      ),
      sending: _sending,
    );
  }
}

/// Sheet thêm sự kiện lịch cá nhân, điền sẵn từ payload của thẻ.
class ParentAiEventSheet extends StatefulWidget {
  const ParentAiEventSheet({
    super.key,
    required this.initial,
    required this.send,
  });

  final ParentPersonalEventDraft initial;
  final Future<Failure?> Function(ParentPersonalEventDraft draft) send;

  @override
  State<ParentAiEventSheet> createState() => _ParentAiEventSheetState();
}

class _ParentAiEventSheetState extends State<ParentAiEventSheet> {
  late final _title = TextEditingController(text: widget.initial.title);
  late final _note = TextEditingController(
    text: widget.initial.description ?? '',
  );
  late DateTime _day = DateUtils.dateOnly(widget.initial.start);
  late TimeOfDay _from = TimeOfDay.fromDateTime(widget.initial.start);
  late TimeOfDay _to = TimeOfDay.fromDateTime(widget.initial.end);
  bool _sending = false;
  Failure? _failure;

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  DateTime _at(TimeOfDay t) =>
      DateTime(_day.year, _day.month, _day.day, t.hour, t.minute);

  bool get _validTime => _at(_to).isAfter(_at(_from));

  Future<void> _pickDay() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateUtils.dateOnly(now),
      lastDate: DateTime(now.year + 2),
    );
    if (picked != null && mounted) setState(() => _day = picked);
  }

  Future<void> _pickTime({required bool from}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: from ? _from : _to,
    );
    if (picked == null || !mounted) return;
    setState(() => from ? _from = picked : _to = picked);
  }

  Future<void> _submit() async {
    final title = _title.text.trim();
    if (_sending || title.isEmpty || !_validTime) return;
    setState(() {
      _sending = true;
      _failure = null;
    });
    final failure = await widget.send(
      ParentPersonalEventDraft(
        title: title,
        start: _at(_from),
        end: _at(_to),
        description: _note.text,
      ),
    );
    if (!mounted) return;
    if (failure == null) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _sending = false;
      _failure = failure;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ml = MaterialLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final failure = _failure;
    final border = OutlineInputBorder(borderRadius: AppRadius.borderMd);
    Widget picker(Key key, String label, String value, VoidCallback onTap) =>
        InkWell(
          key: key,
          onTap: _sending ? null : onTap,
          borderRadius: AppRadius.borderMd,
          child: InputDecorator(
            decoration: InputDecoration(labelText: label, border: border),
            child: Text(value),
          ),
        );
    return _SheetFrame(
      title: l10n.parentAiActionEventTitle,
      subtitle: l10n.parentAiActionEventSubtitle,
      sending: _sending,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            key: const ValueKey('parent-ai-event-title'),
            controller: _title,
            enabled: !_sending,
            maxLength: _eventTitleMaxRunes,
            decoration: InputDecoration(
              labelText: l10n.parentAiActionEventName,
              border: border,
              counterText: '',
            ),
          ),
          AppSpacing.vGap12,
          picker(
            const ValueKey('parent-ai-event-date'),
            l10n.parentAiActionEventDate,
            ml.formatFullDate(_day),
            _pickDay,
          ),
          AppSpacing.vGap12,
          Row(
            children: [
              Expanded(
                child: picker(
                  const ValueKey('parent-ai-event-from'),
                  l10n.parentAiActionEventFrom,
                  ml.formatTimeOfDay(_from, alwaysUse24HourFormat: true),
                  () => _pickTime(from: true),
                ),
              ),
              AppSpacing.hGap12,
              Expanded(
                child: picker(
                  const ValueKey('parent-ai-event-to'),
                  l10n.parentAiActionEventTo,
                  ml.formatTimeOfDay(_to, alwaysUse24HourFormat: true),
                  () => _pickTime(from: false),
                ),
              ),
            ],
          ),
          if (!_validTime) ...[
            AppSpacing.vGap4,
            Text(
              l10n.parentAiActionEventInvalidTime,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: cs.error),
            ),
          ],
          AppSpacing.vGap12,
          TextField(
            key: const ValueKey('parent-ai-event-note'),
            controller: _note,
            enabled: !_sending,
            minLines: 2,
            maxLines: 4,
            maxLength: _eventNoteMaxRunes,
            decoration: InputDecoration(
              labelText: l10n.parentAiActionEventNote,
              alignLabelWithHint: true,
              border: border,
              counterText: '',
              errorText: failure == null
                  ? null
                  : switch (failure) {
                      NetworkFailure() => networkFailureText(l10n, failure),
                      _ => l10n.studentAiActionSendFailed,
                    },
              errorMaxLines: 3,
            ),
          ),
        ],
      ),
      action: ValueListenableBuilder<TextEditingValue>(
        valueListenable: _title,
        builder: (context, value, _) => _SubmitButton(
          key: const ValueKey('parent-ai-event-add'),
          sending: _sending,
          icon: Icons.event_available_outlined,
          label: failure != null
              ? l10n.studentAiRetry
              : l10n.parentAiActionEventAdd,
          onPressed: value.text.trim().isEmpty || !_validTime ? null : _submit,
        ),
      ),
    );
  }
}

/// Khung chung của 2 sheet: tiêu đề, phụ đề, nội dung, Huỷ + nút chính.
class _SheetFrame extends StatelessWidget {
  const _SheetFrame({
    required this.title,
    required this.subtitle,
    required this.body,
    required this.action,
    required this.sending,
  });

  final String title;
  final String subtitle;
  final Widget body;
  final Widget action;
  final bool sending;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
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
              title,
              style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            AppSpacing.vGap4,
            Text(
              subtitle,
              style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
            AppSpacing.vGap16,
            body,
            AppSpacing.vGap16,
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    key: const ValueKey('parent-ai-action-cancel'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text(l10n.cancel),
                  ),
                ),
                AppSpacing.hGap12,
                Expanded(child: action),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SubmitButton extends StatelessWidget {
  const _SubmitButton({
    super.key,
    required this.sending,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final bool sending;
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FilledButton.icon(
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
      onPressed: sending ? null : onPressed,
      icon: sending
          ? SizedBox.square(
              dimension: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            )
          : Icon(icon, size: 18),
      label: Text(sending ? l10n.studentAiActionSending : label),
    );
  }
}
