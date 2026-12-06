import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/features/parent/data/ai/parent_personal_event_api.dart';
import 'package:study/features/parent/presentation/ai/parent_ai_actions.dart'
    show ParentAiEventSheet, ParentAiTextSheet;
import 'package:study/features/student/bloc/ai/ai_assistant_cubit.dart'
    show aiActionMessageMaxRunes;
import 'package:study/features/student/data/ai/ai_models.dart';
import 'package:study/features/student/presentation/ai/ai_action_cards.dart'
    show aiActionSendFailureText;
import 'package:study/features/student/presentation/ai/ai_action_navigator.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_error_mapper.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_live_sessions_screen.dart'
    show teacherJoinLive;
import 'package:study/features/teacher/presentation/classes/teacher_class_screen.dart';
import 'package:study/features/teacher/presentation/classes/teacher_start_now_sheet.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_assignment_detail.dart';
import 'package:study/features/teacher/presentation/courses/course_detail_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_leave_request_form_screen.dart';
import 'package:study/features/teacher/presentation/students/teacher_absence_requests_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/repository/teacher_ai_action_repository.dart';
import 'package:study/features/teacher/repository/teacher_ai_action_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/features/teacher/repository/teacher_requests_repository.dart';
import 'package:study/features/teacher/repository/teacher_requests_repository_impl.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Giới hạn ghi chú duyệt đơn (`ReviewAbsenceRequestDTO.Note` max=1000) và
/// lý do huỷ buổi (`aiSessionReasonMax`), chủ đề buổi (`aiSessionTopicMax`).
const _absenceNoteMaxRunes = 1000;
const _cancelReasonMaxRunes = 500;
const _sessionTopicMaxRunes = 200;

/// Buổi học gửi `POST/PUT /classes/:classId/sessions[/:id]`: ngày + giờ
/// `HH:MM` theo giờ Việt Nam như payload backend dựng sẵn.
class TeacherAiSessionDraft {
  const TeacherAiSessionDraft({
    required this.date,
    required this.start,
    required this.end,
    this.topic,
  });

  /// Chỉ dùng phần ngày.
  final DateTime date;
  final TimeOfDay start;
  final TimeOfDay end;
  final String? topic;

  static String _two(int v) => v.toString().padLeft(2, '0');
  static String _hm(TimeOfDay t) => '${_two(t.hour)}:${_two(t.minute)}';

  bool get validTime =>
      end.hour * 60 + end.minute > start.hour * 60 + start.minute;

  /// Dời buổi chỉ gửi ngày giờ: backend giữ nguyên chủ đề/ghi chú cũ.
  Map<String, dynamic> toJson({bool withTopic = true}) => {
    'date': teacherDate(date),
    'start_time': _hm(start),
    'end_time': _hm(end),
    if (withTopic && topic != null && topic!.trim().isNotEmpty)
      'topic': topic!.trim(),
  };
}

/// API + màn sẵn có của giảng viên mà thẻ AI gọi sau khi xác nhận. Lỗi API
/// ném ra như các màn giảng viên khác; tách ra để test thay bằng bản giả.
abstract interface class TeacherAiActionGateway {
  /// `POST /conversations/direct` rồi `POST /conversations/:id/messages`.
  Future<void> sendMessage(String recipientUserId, String text);

  /// `POST /absence-requests/:id/approve|reject {note}`.
  Future<void> reviewAbsence(
    String requestId, {
    required bool approve,
    required String note,
  });

  /// `POST /assignments/:id/extend {end_time}`.
  Future<void> extendDeadline(String assignmentId, DateTime endTime);

  /// `POST /classes/:classId/sessions`.
  Future<void> createSession(String classId, TeacherAiSessionDraft draft);

  /// `PUT /classes/:classId/sessions/:id {date, start_time, end_time}`.
  Future<void> rescheduleSession(
    String classId,
    String sessionId,
    TeacherAiSessionDraft draft,
  );

  /// `DELETE /classes/:classId/sessions/:id {cancel_reason?}`.
  Future<void> cancelSession(String classId, String sessionId, String reason);

  /// `POST /me/events`.
  Future<void> createPersonalEvent(ParentPersonalEventDraft draft);

  /// Sheet Dạy ngay có sẵn rồi vào phòng; true khi đã mở buổi.
  Future<bool> startClassNow(
    BuildContext context,
    String classId, {
    required int minutes,
    String? topic,
  });

  /// Form xin nghỉ có sẵn, chọn sẵn buổi + lý do; true khi đã gửi đơn.
  Future<bool> createLeaveRequest(
    BuildContext context,
    String sessionId,
    String reason,
  );

  Future<void> openClass(BuildContext context, String classId);
  Future<void> openGrading(BuildContext context, String assignmentId);
  Future<void> openAbsenceRequests(BuildContext context);
  Future<void> openCourse(BuildContext context, String courseId);

  /// Trả lỗi khi không mở được bài học.
  Future<Failure?> openLesson(BuildContext context, String lessonId);
}

/// Mặc định: gọi qua repository giảng viên (cùng [TeacherApi] với các màn).
/// Lỗi ném ra dạng [TeacherFailureException].
class AppTeacherAiActionGateway implements TeacherAiActionGateway {
  const AppTeacherAiActionGateway(this.api, {this.workplaceLabel = ''});

  final TeacherApi api;

  /// Dòng nơi làm việc ở đầu màn chi tiết lớp.
  final String workplaceLabel;

  TeacherAiActionRepository get _actions =>
      teacherRepo<TeacherAiActionRepository>(
        api,
        TeacherAiActionRepositoryImpl.new,
      );

  @override
  Future<void> sendMessage(String recipientUserId, String text) async =>
      _throwOnFailure(await _actions.sendMessage(recipientUserId, text));

  @override
  Future<void> reviewAbsence(
    String requestId, {
    required bool approve,
    required String note,
  }) async => _throwOnFailure(
    await teacherRepo<TeacherRequestsRepository>(
      api,
      TeacherRequestsRepositoryImpl.new,
    ).reviewAbsence(requestId, approve: approve, note: note),
  );

  @override
  Future<void> extendDeadline(String assignmentId, DateTime endTime) async =>
      _throwOnFailure(await _actions.extendDeadline(assignmentId, endTime));

  @override
  Future<void> createSession(
    String classId,
    TeacherAiSessionDraft draft,
  ) async =>
      _throwOnFailure(await _actions.createSession(classId, draft.toJson()));

  @override
  Future<void> rescheduleSession(
    String classId,
    String sessionId,
    TeacherAiSessionDraft draft,
  ) async => _throwOnFailure(
    await _actions.rescheduleSession(
      classId,
      sessionId,
      draft.toJson(withTopic: false),
    ),
  );

  @override
  Future<void> cancelSession(
    String classId,
    String sessionId,
    String reason,
  ) async =>
      _throwOnFailure(await _actions.cancelSession(classId, sessionId, reason));

  @override
  Future<void> createPersonalEvent(ParentPersonalEventDraft draft) async =>
      _throwOnFailure(await _actions.createPersonalEvent(draft.toJson()));

  @override
  Future<bool> startClassNow(
    BuildContext context,
    String classId, {
    required int minutes,
    String? topic,
  }) async {
    final result = await showTeacherStartNowSheet(
      context,
      api: api,
      classId: classId,
      initialMinutes: minutes,
      initialTopic: topic,
    );
    if (result == null) return false;
    if (context.mounted) {
      // Vào phòng lỗi thì buổi vẫn đã mở: thẻ vẫn tính là xong
      try {
        await teacherJoinLive(context, api, result.livestreamId);
      } catch (error) {
        if (context.mounted) {
          _toast(
            context,
            teacherAiErrorText(error, AppLocalizations.of(context)),
            error: true,
          );
        }
      }
    }
    return true;
  }

  @override
  Future<bool> createLeaveRequest(
    BuildContext context,
    String sessionId,
    String reason,
  ) async =>
      await teacherPush<bool>(
        context,
        TeacherLeaveRequestFormScreen(
          api: api,
          sessionId: sessionId,
          initialReason: reason,
        ),
      ) ==
      true;

  @override
  Future<void> openClass(BuildContext context, String classId) =>
      teacherPush<void>(
        context,
        TeacherClassScreen(
          api: api,
          classId: classId,
          workplaceLabel: workplaceLabel,
        ),
      );

  @override
  Future<void> openGrading(BuildContext context, String assignmentId) =>
      // Backend chỉ đề xuất khi giảng viên quản lý được bài (CanManage)
      teacherPush<void>(
        context,
        TeacherAssignmentDetail(api: api, id: assignmentId, canWrite: true),
      );

  @override
  Future<void> openAbsenceRequests(BuildContext context) =>
      teacherPush<void>(context, TeacherAbsenceRequestsScreen(api: api));

  @override
  Future<void> openCourse(BuildContext context, String courseId) =>
      teacherPush<void>(
        context,
        TeacherCourseDetailScreen(api: api, courseId: courseId),
      );

  @override
  Future<Failure?> openLesson(BuildContext context, String lessonId) =>
      // Chưa có màn xem bài học riêng cho giảng viên: dùng màn bài học chung
      const AppAiActionNavigator().openLesson(context, lessonId);
}

/// Thẻ chỉ mở màn: không có trạng thái "Đã …".
bool teacherAiActionMarksDone(AiChatActionKind kind) => switch (kind) {
  AiChatActionKind.openCourse ||
  AiChatActionKind.openLesson ||
  AiChatActionKind.openClass ||
  AiChatActionKind.openGrading ||
  AiChatActionKind.openAbsenceRequests => false,
  _ => true,
};

/// Chạy thẻ hành động AI của giảng viên. Trả true khi đã làm xong (thẻ đổi
/// "Đã …✓"); false khi huỷ, lỗi (snackbar đỏ, thẻ giữ nguyên) hoặc thẻ chỉ
/// điều hướng.
Future<bool> runTeacherAiAction(
  BuildContext context,
  AiChatAction action, {
  required TeacherAiActionGateway gateway,
}) async {
  final l10n = AppLocalizations.of(context)!;
  switch (action.kind) {
    case AiChatActionKind.messageStudent || AiChatActionKind.messageParent:
      final recipient = action.recipientUserId;
      if (recipient == null || recipient.isEmpty) return false;
      final sent = await _showSheet(
        context,
        ParentAiTextSheet(
          title: action.label,
          subtitle: l10n.studentAiActionDraftHint,
          initialText: action.text ?? '',
          maxRunes: aiActionMessageMaxRunes,
          helper: action.kind == AiChatActionKind.messageStudent
              ? l10n.teacherAiSendToStudent
              : l10n.teacherAiSendToParent,
          send: (text) => _guard(() => gateway.sendMessage(recipient, text)),
          failureText: aiActionSendFailureText,
        ),
      );
      if (sent && context.mounted) {
        _toast(context, l10n.studentAiActionSentToast);
      }
      return sent;
    case AiChatActionKind.approveAbsenceRequest ||
        AiChatActionKind.rejectAbsenceRequest:
      final approve = action.kind == AiChatActionKind.approveAbsenceRequest;
      final note = TextEditingController(
        text: _clip(action.text ?? '', _absenceNoteMaxRunes),
      );
      final ok = await teacherConfirmSheet(
        context,
        title: approve ? l10n.teacherAiApproveTitle : l10n.teacherAiRejectTitle,
        message: action.label,
        confirmLabel: approve
            ? l10n.teacherAbsenceApprove
            : l10n.teacherAbsenceReject,
        cancelLabel: l10n.cancel,
        danger: !approve,
        extra: TextField(
          key: const Key('teacher_ai_absence_note'),
          controller: note,
          maxLength: _absenceNoteMaxRunes,
          minLines: 2,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: approve
                ? l10n.teacherAbsenceNoteOptional
                : l10n.teacherAbsenceRejectReason,
          ),
        ),
      );
      final text = note.text.trim();
      note.dispose();
      if (!ok || !context.mounted) return false;
      return _run(
        context,
        () => gateway.reviewAbsence(
          action.targetId,
          approve: approve,
          note: text,
        ),
        approve ? l10n.teacherAbsenceApproved : l10n.teacherAbsenceRejected,
      );
    case AiChatActionKind.extendAssignmentDeadline:
      final initial = action.newDeadline;
      if (initial == null) return false;
      final picked = await _pickDeadline(context, action, initial.toLocal());
      if (picked == null || !context.mounted) return false;
      return _run(
        context,
        () => gateway.extendDeadline(action.targetId, picked),
        l10n.teacherAiExtendedToast,
      );
    case AiChatActionKind.createClassSession ||
        AiChatActionKind.rescheduleClassSession:
      final classId = action.classId;
      final draft = _sessionDraft(action);
      if (classId == null || draft == null) return false;
      final create = action.kind == AiChatActionKind.createClassSession;
      final sent = await _showSheet(
        context,
        TeacherAiSessionSheet(
          title: create
              ? l10n.teacherAiSessionCreateTitle
              : l10n.teacherAiSessionRescheduleTitle,
          subtitle: action.label,
          initial: draft,
          showTopic: create,
          confirmLabel: create
              ? l10n.teacherAiSessionCreate
              : l10n.teacherAiSessionReschedule,
          send: (d) => _catch(
            () => create
                ? gateway.createSession(classId, d)
                : gateway.rescheduleSession(classId, action.targetId, d),
          ),
        ),
      );
      if (sent && context.mounted) {
        _toast(
          context,
          create
              ? l10n.teacherAiSessionCreatedToast
              : l10n.teacherAiSessionRescheduledToast,
        );
      }
      return sent;
    case AiChatActionKind.cancelClassSession:
      final classId = action.classId;
      if (classId == null) return false;
      final reason = TextEditingController(
        text: _clip(action.cancelReason ?? '', _cancelReasonMaxRunes),
      );
      final ok = await teacherConfirmSheet(
        context,
        title: l10n.teacherAiCancelTitle,
        message: action.label,
        confirmLabel: l10n.teacherSchedCancelSession,
        cancelLabel: l10n.teacherSchedKeepSession,
        danger: true,
        extra: TextField(
          key: const Key('teacher_ai_cancel_reason'),
          controller: reason,
          maxLength: _cancelReasonMaxRunes,
          maxLines: 2,
          decoration: InputDecoration(
            labelText: l10n.teacherSessionCancelReason,
          ),
        ),
      );
      final text = reason.text.trim();
      reason.dispose();
      if (!ok || !context.mounted) return false;
      return _run(
        context,
        () => gateway.cancelSession(classId, action.targetId, text),
        l10n.teacherAiCancelledToast,
      );
    case AiChatActionKind.startClassNow:
      final classId = action.classId;
      if (classId == null) return false;
      return gateway.startClassNow(
        context,
        classId,
        minutes: action.durationMinutes,
        topic: action.sessionTopic,
      );
    case AiChatActionKind.createLeaveRequest:
      return gateway.createLeaveRequest(
        context,
        action.targetId,
        action.leaveReason ?? '',
      );
    case AiChatActionKind.createPersonalEvent:
      final draft = _eventDraft(action);
      if (draft == null) return false;
      final sent = await _showSheet(
        context,
        ParentAiEventSheet(
          initial: draft,
          send: (d) => _guard(() => gateway.createPersonalEvent(d)),
        ),
      );
      if (sent && context.mounted) {
        _toast(context, l10n.parentAiActionEventToast);
      }
      return sent;
    case AiChatActionKind.openClass:
      await gateway.openClass(context, action.targetId);
      return false;
    case AiChatActionKind.openGrading:
      await gateway.openGrading(context, action.targetId);
      return false;
    case AiChatActionKind.openAbsenceRequests:
      await gateway.openAbsenceRequests(context);
      return false;
    case AiChatActionKind.openCourse:
      await gateway.openCourse(context, action.targetId);
      return false;
    case AiChatActionKind.openLesson:
      final failure = await gateway.openLesson(context, action.targetId);
      if (failure != null && context.mounted) {
        _toast(context, l10n.teacherAiOpenFailed, error: true);
      }
      return false;
    // Kind học viên/phụ huynh: màn giảng viên đã lọc bỏ
    case AiChatActionKind.messageTeacher ||
        AiChatActionKind.messageChild ||
        AiChatActionKind.addEvaluationNote ||
        AiChatActionKind.openTuition:
      return false;
  }
}

String _clip(String text, int max) =>
    String.fromCharCodes(text.runes.take(max));

Future<bool> _showSheet(BuildContext context, Widget sheet) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => sheet,
    ) ??
    false;

/// Repository trả lỗi → ném [TeacherFailureException] (gateway giữ hợp đồng
/// "lỗi ném ra").
void _throwOnFailure(ApiResult<void> result) =>
    TeacherFailureException.throwIfFailed(result);

/// Text lỗi thẻ AI: lỗi repository hoặc exception gốc (cùng câu với
/// `teacherErrorMessage`).
String teacherAiErrorText(Object error, AppLocalizations? l10n) =>
    teacherFailureMessage(teacherFailureOf(error), l10n: l10n);

/// Lỗi API → [Failure] cho các sheet dùng chung với phụ huynh.
Future<Failure?> _guard(Future<void> Function() call) async {
  try {
    await call();
    return null;
  } on TeacherFailureException catch (e) {
    return e.failure;
  } on DioException catch (e) {
    return DioErrorMapper.map(e);
  } catch (_) {
    return const UnknownFailure('AI action failed');
  }
}

/// Lỗi giữ nguyên (đưa vào [teacherAiErrorText]); null = thành công.
Future<Object?> _catch(Future<void> Function() call) async {
  try {
    await call();
    return null;
  } catch (error) {
    return error;
  }
}

/// Gọi API sau khi đã xác nhận: thành công → toast + true; lỗi → snackbar
/// đỏ, thẻ giữ nguyên.
Future<bool> _run(
  BuildContext context,
  Future<void> Function() call,
  String doneText,
) async {
  final error = await _catch(call);
  if (!context.mounted) return error == null;
  if (error != null) {
    _toast(
      context,
      teacherAiErrorText(error, AppLocalizations.of(context)),
      error: true,
    );
    return false;
  }
  _toast(context, doneText);
  return true;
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

/// Sheet xác nhận dời hạn: hạn mới điền sẵn, chạm để đổi ngày giờ.
Future<DateTime?> _pickDeadline(
  BuildContext context,
  AiChatAction action,
  DateTime initial,
) async {
  final l10n = AppLocalizations.of(context)!;
  var due = initial;
  final ok = await teacherConfirmSheet(
    context,
    title: l10n.teacherAiExtendTitle,
    message: action.label,
    confirmLabel: l10n.teacherAiExtendConfirm,
    cancelLabel: l10n.cancel,
    extra: StatefulBuilder(
      builder: (context, setSheet) {
        final ml = MaterialLocalizations.of(context);
        final past = !due.isAfter(DateTime.now());
        final clock = ml.formatTimeOfDay(
          TimeOfDay.fromDateTime(due),
          alwaysUse24HourFormat: true,
        );
        return InkWell(
          key: const Key('teacher_ai_extend_due'),
          borderRadius: AppRadius.borderMd,
          onTap: () async {
            final now = DateTime.now();
            final day = await showDatePicker(
              context: context,
              initialDate: due.isBefore(now) ? now : due,
              firstDate: DateUtils.dateOnly(now),
              lastDate: DateTime(now.year + 2),
            );
            if (day == null || !context.mounted) return;
            final time = await showTimePicker(
              context: context,
              initialTime: TimeOfDay.fromDateTime(due),
            );
            if (!context.mounted) return;
            final t = time ?? TimeOfDay.fromDateTime(due);
            setSheet(
              () => due = DateTime(
                day.year,
                day.month,
                day.day,
                t.hour,
                t.minute,
              ),
            );
          },
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: l10n.teacherAiExtendNewDeadline,
              border: OutlineInputBorder(borderRadius: AppRadius.borderMd),
              errorText: past ? l10n.teacherAiExtendPast : null,
            ),
            child: Text('${ml.formatFullDate(due)} · $clock'),
          ),
        );
      },
    ),
  );
  if (!ok) return null;
  if (!due.isAfter(DateTime.now())) {
    if (context.mounted) _toast(context, l10n.teacherAiExtendPast, error: true);
    return null;
  }
  return due;
}

TimeOfDay? _clock(String? hm) {
  final parts = (hm ?? '').split(':');
  if (parts.length != 2) return null;
  final h = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  if (h == null || m == null) return null;
  return TimeOfDay(hour: h, minute: m);
}

TeacherAiSessionDraft? _sessionDraft(AiChatAction action) {
  final date = DateTime.tryParse(action.sessionDate ?? '');
  final start = _clock(action.sessionStartTime);
  final end = _clock(action.sessionEndTime);
  if (date == null || start == null || end == null) return null;
  return TeacherAiSessionDraft(
    date: date,
    start: start,
    end: end,
    topic: action.sessionTopic,
  );
}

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

/// Sheet tạo/dời buổi học, điền sẵn ngày giờ từ thẻ; lỗi hiện trong sheet và
/// giữ nguyên dữ liệu để thử lại. Pop true khi đã lưu.
class TeacherAiSessionSheet extends StatefulWidget {
  const TeacherAiSessionSheet({
    super.key,
    required this.title,
    required this.subtitle,
    required this.initial,
    required this.showTopic,
    required this.confirmLabel,
    required this.send,
  });

  final String title;
  final String subtitle;
  final TeacherAiSessionDraft initial;
  final bool showTopic;
  final String confirmLabel;

  /// Trả lỗi (null = thành công).
  final Future<Object?> Function(TeacherAiSessionDraft draft) send;

  @override
  State<TeacherAiSessionSheet> createState() => _TeacherAiSessionSheetState();
}

class _TeacherAiSessionSheetState extends State<TeacherAiSessionSheet> {
  late DateTime _date = DateUtils.dateOnly(widget.initial.date);
  late TimeOfDay _start = widget.initial.start;
  late TimeOfDay _end = widget.initial.end;
  late final _topic = TextEditingController(text: widget.initial.topic ?? '');
  bool _sending = false;
  Object? _error;

  TeacherAiSessionDraft get _draft => TeacherAiSessionDraft(
    date: _date,
    start: _start,
    end: _end,
    topic: _topic.text,
  );

  @override
  void dispose() {
    _topic.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isBefore(DateUtils.dateOnly(now)) ? now : _date,
      firstDate: DateUtils.dateOnly(now),
      lastDate: DateTime(now.year + 2),
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<void> _pickTime({required bool start}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: start ? _start : _end,
    );
    if (picked == null || !mounted) return;
    setState(() => start ? _start = picked : _end = picked);
  }

  Future<void> _submit() async {
    if (_sending || !_draft.validTime) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    final error = await widget.send(_draft);
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _sending = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ml = MaterialLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final border = OutlineInputBorder(borderRadius: AppRadius.borderMd);
    final error = _error;
    final valid = _draft.validTime;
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
    String hm(TimeOfDay t) =>
        ml.formatTimeOfDay(t, alwaysUse24HourFormat: true);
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
              widget.title,
              style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            AppSpacing.vGap4,
            Text(
              widget.subtitle,
              style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
            AppSpacing.vGap16,
            picker(
              const Key('teacher_ai_session_date'),
              l10n.teacherAiSessionDate,
              ml.formatFullDate(_date),
              _pickDate,
            ),
            AppSpacing.vGap12,
            Row(
              children: [
                Expanded(
                  child: picker(
                    const Key('teacher_ai_session_from'),
                    l10n.teacherAiSessionFrom,
                    hm(_start),
                    () => _pickTime(start: true),
                  ),
                ),
                AppSpacing.hGap12,
                Expanded(
                  child: picker(
                    const Key('teacher_ai_session_to'),
                    l10n.teacherAiSessionTo,
                    hm(_end),
                    () => _pickTime(start: false),
                  ),
                ),
              ],
            ),
            if (!valid) ...[
              AppSpacing.vGap4,
              Text(
                l10n.parentAiActionEventInvalidTime,
                style: tt.bodySmall?.copyWith(color: cs.error),
              ),
            ],
            if (widget.showTopic) ...[
              AppSpacing.vGap12,
              TextField(
                key: const Key('teacher_ai_session_topic'),
                controller: _topic,
                enabled: !_sending,
                maxLength: _sessionTopicMaxRunes,
                decoration: InputDecoration(
                  labelText: l10n.teacherAiSessionTopic,
                  border: border,
                  counterText: '',
                ),
              ),
            ],
            if (error != null) ...[
              AppSpacing.vGap12,
              Text(
                teacherAiErrorText(error, l10n),
                key: const Key('teacher_ai_session_error'),
                style: tt.bodySmall?.copyWith(color: cs.error),
              ),
            ],
            AppSpacing.vGap16,
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text(l10n.cancel),
                  ),
                ),
                AppSpacing.hGap12,
                Expanded(
                  child: FilledButton(
                    key: const Key('teacher_ai_session_submit'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: _sending || !valid ? null : _submit,
                    child: _sending
                        ? const SizedBox.square(
                            dimension: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            error != null
                                ? l10n.studentAiRetry
                                : widget.confirmLabel,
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
