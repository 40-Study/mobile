import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/core/utils/server_file_url.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_cubit.dart';
import 'package:study/features/parent/bloc/schedule/parent_session_actions_cubit.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/data/models/parent_schedule_session.dart';
import 'package:study/features/parent/data/models/parent_session_detail_model.dart';
import 'package:study/features/parent/presentation/absence/child_absence_form_screen.dart';
import 'package:study/features/parent/presentation/absence/child_absence_screen.dart';
import 'package:study/features/parent/presentation/attendance/child_records_common.dart';
import 'package:study/features/parent/presentation/messages/open_parent_messages.dart';
import 'package:study/features/parent/presentation/schedule/widgets/parent_room_label.dart';
import 'package:study/features/parent/presentation/schedule/widgets/parent_weekday_names.dart';
import 'package:study/features/parent/presentation/schedule/widgets/session_detail_dialogs.dart';
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';
import 'package:study/features/parent/presentation/widgets/parent_section.dart';
import 'package:study/features/parent/presentation/widgets/parent_summary_block.dart';
import 'package:study/features/parent/presentation/widgets/parent_tab_hero.dart';
import 'package:study/features/parent/repository/absence/child_absence_repository.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';
import 'package:url_launcher/url_launcher.dart';

/// Chi tiết buổi học (phụ huynh chỉ xem): tiêu đề + trạng thái chấm màu,
/// cặp nhãn–giá trị phẳng, nội dung; đáy nhắn giáo viên / xin nghỉ.
class ParentSessionDetailScreen extends StatefulWidget {
  const ParentSessionDetailScreen({
    super.key,
    required this.session,
    this.child,
    this.learningRepository,
    this.absenceRepository,
    this.onMessageTeacher,
  });

  final ParentScheduleSession session;
  final FamilyScopeChild? child;

  /// Inject cho test; mặc định lấy từ DI.
  final ParentLearningRepository? learningRepository;
  final ChildAbsenceRepository? absenceRepository;

  /// Mặc định [openParentTeacherChat]; inject cho test.
  final void Function(BuildContext context, String instructorId)?
  onMessageTeacher;

  static Future<void> open(
    BuildContext context, {
    required ParentScheduleSession session,
    FamilyScopeChild? child,
  }) {
    return Navigator.of(context).push<void>(
      parentScopedRoute<void>(
        context,
        (_) => ParentSessionDetailScreen(session: session, child: child),
      ),
    );
  }

  @override
  State<ParentSessionDetailScreen> createState() =>
      _ParentSessionDetailScreenState();
}

class _ParentSessionDetailScreenState extends State<ParentSessionDetailScreen> {
  late final ParentSessionDetail _detail;
  late final ParentSessionActionsCubit _actions;
  ChildAbsenceRepository? _absenceRepository;
  // Chặn bấm 2 lần push 2 màn
  bool _opening = false;

  ParentScheduleSession get _session => widget.session;

  @override
  void initState() {
    super.initState();
    _detail = ParentSessionDetail.fromSession(_session, child: widget.child);
    _absenceRepository =
        widget.absenceRepository ??
        (diContainer.isRegistered<ChildAbsenceRepository>()
            ? diContainer<ChildAbsenceRepository>()
            : null);
    _actions = ParentSessionActionsCubit(
      childId: _session.childId,
      sessionId: _session.id,
      classId: _session.classId,
      sessionInstructorId: _session.instructorId,
      sessionInstructorName: _session.instructorName,
      sessionStart: _session.startTime,
      isUpcoming: _session.status == ParentSessionStatus.upcoming,
      learningRepository:
          widget.learningRepository ??
          (diContainer.isRegistered<ParentLearningRepository>()
              ? diContainer<ParentLearningRepository>()
              : null),
      absenceRepository: _absenceRepository,
    )..load();
  }

  @override
  void dispose() {
    _actions.close();
    super.dispose();
  }

  Future<void> _guard(Future<void> Function() action) async {
    if (_opening) return;
    _opening = true;
    try {
      await action();
    } finally {
      _opening = false;
    }
  }

  // Mở form chọn sẵn buổi này; gửi xong sang danh sách đơn
  Future<void> _openAbsenceForm() => _guard(() async {
    final repo = _absenceRepository;
    if (repo == null) return;
    final created = await openChildAbsenceForm(
      context,
      childId: _session.childId,
      repository: repo,
      initialSessionId: _session.id,
    );
    if (created != null) _actions.absenceCreated(created);
  });

  Future<void> _openRequests() => _guard(
    () => Navigator.of(context).push<void>(
      parentScopedRoute<void>(
        context,
        (_) => ChildAbsenceScreen(
          childId: _session.childId,
          repository: _absenceRepository,
        ),
      ),
    ),
  );

  void _messageTeacher(String instructorId) =>
      (widget.onMessageTeacher ?? openParentTeacherChat)(context, instructorId);

  void _share() => showShareSessionSheet(
    context,
    childName: _session.childName,
    subjectName: _session.subjectName,
    timeRangeText: _session.timeRangeText,
    startTime: _session.startTime,
    roomOrPlatform: _session.roomOrPlatform,
    instructorName: _session.instructorName,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<ParentSessionActionsCubit, ParentSessionActionsState>(
      bloc: _actions,
      builder: (context, actions) => Scaffold(
        appBar: AppBar(
          title: Text(l10n.parentSessionDetailTitle),
          actions: [
            IconButton(
              key: const Key('session_share'),
              tooltip: l10n.parentSessionShareMenu,
              icon: const Icon(Icons.ios_share_rounded),
              onPressed: _share,
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.only(bottom: AppSpacing.xl),
          children: [
            _Header(detail: _detail, request: actions.absenceRequest),
            _InfoRows(
              detail: _detail,
              request: actions.absenceRequest,
              onTeacherTap:
                  actions.instructorId == null ||
                      (_session.instructorId?.trim().isNotEmpty == true
                          ? _session.instructorId!.trim() !=
                                actions.instructorId
                          : _session.instructorName.trim() !=
                                actions.instructorName)
                  ? null
                  : () => _messageTeacher(actions.instructorId!),
            ),
            ..._results(context),
            ..._content(context),
          ],
        ),
        bottomNavigationBar: _footer(context, actions),
      ),
    );
  }

  // Buổi đã học: nhận xét giáo viên (chỉ khi có dữ liệu thật)
  List<Widget> _results(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final comment = _detail.completedAnalysis?.teacherComment;
    if (!_detail.isCompleted || comment == null || comment.trim().isEmpty) {
      return const [];
    }
    return [
      ParentSection(
        title: l10n.parentSessionCommentTitle,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(comment, style: _bodyStyle(context)),
          ),
        ],
      ),
    ];
  }

  // Nội dung: tài liệu có link thật + việc cần chuẩn bị + lưu ý giáo viên
  List<Widget> _content(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final materials = _detail.materials
        .where((m) => safeServerFileUri(m.downloadUrl) != null)
        .toList();
    final guidance = _detail.hasGuidance ? _detail.parentGuidance : null;
    final rows = <Widget>[
      for (final item in _detail.checklist) AppListRow(title: item.title),
      for (final m in materials)
        AppListRow(
          title: m.fileName,
          subtitle: m.fileSize,
          trailing: const Icon(Icons.download_rounded),
          onTap: () => _openMaterial(m),
        ),
    ];
    if (rows.isEmpty && guidance == null) return const [];
    return [
      ParentSectionHeader(l10n.parentSessionContentTitle),
      if (rows.isNotEmpty) AppRowGroup(surface: false, children: rows),
      if (guidance != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(
            kParentSectionHPadding,
            6,
            kParentSectionHPadding,
            0,
          ),
          child: Text(guidance, style: _bodyStyle(context)),
        ),
    ];
  }

  // .body: 13 / 1.55
  static TextStyle? _bodyStyle(BuildContext context) => Theme.of(
    context,
  ).textTheme.bodyMedium?.copyWith(fontSize: 13, height: 1.55);

  Future<void> _openMaterial(SessionMaterial m) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    // Chỉ https (http khi không phải release), chặn intent:/tel:/deep link lạ
    final uri = safeServerFileUri(m.downloadUrl);
    var opened = false;
    if (uri != null) {
      try {
        opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (_) {
        opened = false;
      }
    }
    if (!opened) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.parentMaterialNoLink(m.fileName))),
      );
    }
  }

  Widget? _footer(BuildContext context, ParentSessionActionsState actions) {
    final l10n = AppLocalizations.of(context)!;
    final instructorId = actions.instructorId;
    final teacher = actions.instructorName?.trim() ?? '';
    final chatLabel = teacher.isEmpty
        ? l10n.parentSessionMessageTeacher
        : l10n.parentSessionMessageNamed(teacher);
    final Widget? primary;
    if (actions.absenceRequest != null) {
      primary = AppButton(
        key: const Key('session_view_request'),
        label: l10n.parentSessionViewRequest,
        variant: AppButtonVariant.secondary,
        onPressed: _openRequests,
      );
    } else if (actions.canRequestAbsence) {
      primary = AppButton(
        key: const Key('session_request_leave'),
        label: l10n.parentSessionRequestLeave,
        onPressed: _openAbsenceForm,
      );
    } else {
      primary = null;
    }
    if (primary == null) {
      if (instructorId == null) return null;
      return ChildRecordsFooter(
        child: AppButton(
          key: const Key('session_message_teacher'),
          label: chatLabel,
          variant: AppButtonVariant.secondary,
          icon: Icons.chat_bubble_outline_rounded,
          onPressed: () => _messageTeacher(instructorId),
        ),
      );
    }
    return ChildRecordsFooter(
      child: Row(
        children: [
          if (instructorId != null) ...[
            IconButton.outlined(
              key: const Key('session_message_teacher'),
              tooltip: chatLabel,
              constraints: const BoxConstraints.tightFor(
                width: AppButton.height,
                height: AppButton.height,
              ),
              icon: const Icon(Icons.chat_bubble_outline_rounded),
              onPressed: () => _messageTeacher(instructorId),
            ),
            AppSpacing.hGap12,
          ],
          Expanded(child: primary),
        ],
      ),
    );
  }
}

/// Khối tóm tắt v7: tên buổi + trạng thái + giờ / phòng.
class _Header extends StatelessWidget {
  const _Header({required this.detail, required this.request});

  final ParentSessionDetail detail;
  final AbsenceRequest? request;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final s = detail.session;
    final title = s.lessonTopic.trim().isNotEmpty
        ? s.lessonTopic
        : s.subjectName;
    final (label, _) = _status(l10n, s.status, request);
    final hm = DateFormat.Hm();
    final start = s.startTime;
    final room = s.roomOrPlatform?.trim() ?? '';
    // Khối tóm tắt: tên buổi + trạng thái + giờ / phòng
    return ParentSummaryBlock(
      title: title,
      subtitle: label,
      stats: [
        ParentSummaryStat(
          value: '${hm.format(start)}–${hm.format(s.endTime)}',
          label:
              '${parentWeekdayShort(l10n, start.weekday)} '
              '${formatChildShortDay(start)}',
        ),
        ParentSummaryStat(
          // "Phòng" đã ở nhãn → chỉ ghi mã phòng
          value: room.isEmpty ? l10n.parentOnline : parentRoomValue(room),
          label: l10n.parentSessionKvRoom,
        ),
      ],
    );
  }

  static (String, ChildRecordsTone) _status(
    AppLocalizations l10n,
    ParentSessionStatus status,
    AbsenceRequest? request,
  ) {
    if (request != null) {
      return request.status == AbsenceRequestStatus.approved
          ? (l10n.parentSessionLeaveApproved, ChildRecordsTone.success)
          : (l10n.parentSessionLeavePending, ChildRecordsTone.warning);
    }
    return switch (status) {
      ParentSessionStatus.upcoming => (
        l10n.parentSessionStatusUpcoming,
        ChildRecordsTone.info,
      ),
      ParentSessionStatus.inProgress => (
        l10n.parentSessionStatusLive,
        ChildRecordsTone.success,
      ),
      ParentSessionStatus.completed => (
        l10n.parentSessionStatusEnded,
        ChildRecordsTone.neutral,
      ),
      ParentSessionStatus.rescheduled => (
        l10n.parentSessionStatusRescheduled,
        ChildRecordsTone.warning,
      ),
      ParentSessionStatus.cancelled => (
        l10n.parentSessionStatusCancelled,
        ChildRecordsTone.danger,
      ),
    };
  }
}

class _InfoRows extends StatelessWidget {
  const _InfoRows({
    required this.detail,
    required this.request,
    required this.onTeacherTap,
  });

  final ParentSessionDetail detail;
  final AbsenceRequest? request;
  final VoidCallback? onTeacherTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final s = detail.session;
    final teacher = s.instructorName.trim();
    final note = detail.rescheduleReason?.trim();
    final quiz = detail.completedAnalysis;
    final quizScore = quiz?.quizScore;
    // Chi tiết mở từ lịch cả nhà có thể khác con đang chọn trên shell.
    final scope = context.read<ParentChildScopeCubit?>()?.state;
    final showChild =
        s.childName.trim().isNotEmpty &&
        (scope == null ||
            scope.isAllChildren ||
            scope.singleChildId != s.childId);
    final className = detail.className?.trim() ?? '';
    final rows = <Widget>[
      // Lớp khi tên buổi là chủ đề bài (khác lớp/môn)
      if (className.isNotEmpty &&
          className != s.lessonTopic.trim() &&
          className != s.subjectName)
        _Kv(label: l10n.parentSessionKvClass, value: className),
      if (teacher.isNotEmpty)
        _Kv(
          label: l10n.parentSessionKvTeacher,
          value: teacher,
          onTap: onTeacherTap,
        ),
      if (showChild) _Kv(label: l10n.parentSessionKvChild, value: s.childName),
      if (request != null)
        _Kv(label: l10n.parentP2FormReasonLabel, value: request!.reason),
      if (note != null &&
          note.isNotEmpty &&
          (s.status == ParentSessionStatus.rescheduled ||
              s.status == ParentSessionStatus.cancelled))
        _Kv(label: l10n.parentSessionKvNote, value: note),
      if (detail.isCompleted && quizScore != null)
        _Kv(
          label: l10n.parentSessionKvQuiz,
          value: '${_trim(quizScore)} / ${_trim(quiz!.maxQuizScore)}',
        ),
    ];
    // psec 10/18/4; kẻ giữa các dòng, dòng cuối không kẻ
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        kParentSectionHPadding,
        10,
        kParentSectionHPadding,
        4,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, row) in rows.indexed) ...[
            if (i > 0)
              Divider(
                height: 1,
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            row,
          ],
        ],
      ),
    );
  }

  static String _trim(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);
}

/// Cặp nhãn–giá trị (kv): padding dọc 9, chữ 12.5; nhãn mờ trái, giá trị
/// 700 căn phải; [onTap] biến giá trị thành link.
class _Kv extends StatelessWidget {
  const _Kv({required this.label, required this.value, this.onTap});

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final base = tt.bodyMedium?.copyWith(fontSize: 12.5);
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: base?.copyWith(color: cs.onSurfaceVariant)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: base?.copyWith(
                color: onTap == null ? null : cs.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return row;
    return InkWell(onTap: onTap, child: row);
  }
}
