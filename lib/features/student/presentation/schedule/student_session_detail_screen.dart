import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';
import 'package:study/features/parent/presentation/absence/child_absence_labels.dart';
import 'package:study/features/parent/presentation/attendance/child_records_common.dart';
import 'package:study/features/student/bloc/absence/student_session_absence_cubit.dart';
import 'package:study/features/student/bloc/session_detail/student_session_cubit.dart';
import 'package:study/features/student/bloc/session_detail/student_session_state.dart';
import 'package:study/features/student/data/models/schedule_item_model.dart';
import 'package:study/features/student/data/sessions/session_attendance_record.dart';
import 'package:study/features/student/presentation/absence/student_absence_detail_sheet.dart';
import 'package:study/features/student/presentation/absence/student_absence_form_screen.dart';
import 'package:study/features/student/presentation/absence/student_absence_widgets.dart';
import 'package:study/features/student/repository/absence/student_absence_repository.dart';
import 'package:study/features/student/repository/session_checkin_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Mở chi tiết buổi (chỉ buổi cụ thể có session_id)
void openStudentSessionDetail(
  BuildContext context,
  ScheduleItemModel item, {
  VoidCallback? onOpenCourse,
}) {
  final sessionId = item.sessionId;
  if (sessionId == null) return;
  Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => BlocProvider(
        create: (_) => StudentSessionCubit(
          diContainer<SessionCheckInRepository>(),
          sessionId,
          sessionDate: item.startTime,
        )..load(),
        child: StudentSessionDetailScreen(
          item: item,
          onOpenCourse: onOpenCourse,
          absenceRepository: diContainer<StudentAbsenceRepository>(),
        ),
      ),
    ),
  );
}

/// Chi tiết buổi học: thông tin buổi + check-in/check-out theo giờ.
class StudentSessionDetailScreen extends StatefulWidget {
  const StudentSessionDetailScreen({
    super.key,
    required this.item,
    this.onOpenCourse,
    this.clock,
    this.absenceRepository,
  });

  final ScheduleItemModel item;
  final VoidCallback? onOpenCourse;

  /// null = ẩn phần xin phép vắng (preview/test không cần).
  final StudentAbsenceRepository? absenceRepository;

  /// Giờ hiện tại (test inject)
  final DateTime Function()? clock;

  @override
  State<StudentSessionDetailScreen> createState() =>
      _StudentSessionDetailScreenState();
}

class _StudentSessionDetailScreenState
    extends State<StudentSessionDetailScreen> {
  DateTime get _now => (widget.clock ?? DateTime.now)();

  String _hm(DateTime t) => DateFormat('HH:mm').format(t);

  StudentSessionAbsenceCubit? _absence;
  bool _openingForm = false;

  /// Buổi theo giờ VN (start_time là giờ tường VN) để so như backend.
  AbsenceSessionOption get _option {
    final start = widget.item.startTime;
    return AbsenceSessionOption(
      id: widget.item.sessionId ?? widget.item.id,
      date: DateTime(start.year, start.month, start.day),
      startTime: _hm(start),
    );
  }

  /// Chỉ xin phép được trước giờ bắt đầu (backend 422), buổi chưa huỷ.
  bool get _canShowAbsence =>
      widget.absenceRepository != null &&
      widget.item.sessionId != null &&
      !widget.item.cancelled &&
      !_option.hasStarted(_now);

  @override
  void initState() {
    super.initState();
    final repo = widget.absenceRepository;
    if (repo != null && _canShowAbsence) {
      _absence = StudentSessionAbsenceCubit(
        repo,
        sessionId: widget.item.sessionId!,
      )..load();
    }
  }

  @override
  void dispose() {
    _absence?.close();
    super.dispose();
  }

  Future<void> _openAbsenceForm() async {
    final cubit = _absence;
    final repo = widget.absenceRepository;
    if (_openingForm || cubit == null || repo == null) return;
    _openingForm = true;
    final item = widget.item;
    try {
      final created = await openStudentAbsenceForm(
        context,
        repository: repo,
        session: StudentAbsenceSessionInfo(
          sessionId: item.sessionId!,
          className: item.title,
          date: _option.date,
          startTime: _hm(item.startTime),
          endTime: _hm(item.endTime),
        ),
      );
      if (created == null || !mounted) return;
      cubit.requestCreated(created);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.studentAbsenceCreatedNotice,
          ),
        ),
      );
    } finally {
      _openingForm = false;
    }
  }

  Future<void> _openAbsenceDetail(AbsenceRequest request) async {
    final cubit = _absence;
    if (cubit == null) return;
    final cancel = await showStudentAbsenceDetail(context, request);
    if (!cancel || !mounted) return;
    final failure = await cubit.cancel();
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            failure == null
                ? l10n.parentP2AbsenceCancelledNotice
                : studentAbsenceFailureText(
                    l10n,
                    failure,
                    action: ChildRecordsAction.cancel,
                  ),
          ),
        ),
      );
  }

  void _onState(BuildContext context, StudentSessionState state) {
    final l10n = AppLocalizations.of(context)!;
    final message = switch (state.error) {
      SessionCheckError.closed => l10n.sessionDetailCheckClosed,
      SessionCheckError.network => l10n.errorNetworkError,
      _ => l10n.sessionDetailCheckFailed,
    };
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final item = widget.item;
    final date = DateFormat(
      'EEEE dd/MM',
      l10n.localeName,
    ).format(item.startTime);
    final headline = '$date · ${_hm(item.startTime)}–${_hm(item.endTime)}';
    final topic = item.topic;

    final absenceCubit = _absence;
    if (absenceCubit == null) return _build(context, null, headline, topic);
    return BlocBuilder<StudentSessionAbsenceCubit, StudentSessionAbsenceState>(
      bloc: absenceCubit,
      builder: (context, absence) => _build(context, absence, headline, topic),
    );
  }

  Widget _build(
    BuildContext context,
    StudentSessionAbsenceState? absence,
    String headline,
    String? topic,
  ) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context)!;
    final item = widget.item;
    // Hết giờ khi đang mở màn → ẩn luôn (backend 422)
    final showAbsence = absence != null && _canShowAbsence;
    final absenceRequest = showAbsence ? absence.request : null;
    final showAbsenceButton = showAbsence && absence.canRequest;
    return BlocConsumer<StudentSessionCubit, StudentSessionState>(
      listenWhen: (a, b) => a.errorCount != b.errorCount,
      listener: _onState,
      builder: (context, state) {
        final record = state.record;
        final action = state.status == StudentSessionStatus.ready
            ? sessionCheckAction(
                start: item.startTime,
                end: item.endTime,
                now: _now,
                record: record,
                cancelled: item.cancelled,
              )
            : SessionCheckAction.none;
        final checkIn = record?.checkInTime;
        final checkOut = record?.checkOutTime;
        final (
          String attendance,
          Color attendanceColor,
        ) = switch (state.status) {
          StudentSessionStatus.loading => ('…', cs.onSurfaceVariant),
          _ when checkIn != null && checkOut != null => (
            l10n.sessionDetailAttendedRange(_hm(checkIn), _hm(checkOut)),
            tokens.success,
          ),
          _ when checkIn != null => (
            l10n.sessionDetailCheckedInAt(_hm(checkIn)),
            tokens.success,
          ),
          _ => (l10n.sessionDetailNotCheckedIn, cs.onSurfaceVariant),
        };

        return Scaffold(
          backgroundColor: cs.surface,
          appBar: AppBar(
            title: Text(l10n.sessionDetailTitle),
            centerTitle: false,
            backgroundColor: cs.surface,
            surfaceTintColor: Colors.transparent,
            scrolledUnderElevation: 0,
          ),
          body: ListView(
            padding: const EdgeInsets.only(bottom: AppSpacing.xl),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      headline,
                      style: tt.bodyMedium?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    AppSpacing.vGap4,
                    Text(
                      topic == null || topic.isEmpty
                          ? item.title
                          : '${item.title} · $topic',
                      style: tt.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              AppRowGroup(
                surface: false,
                children: [
                  _InfoRow(label: l10n.sessionDetailClass, value: item.title),
                  if (item.instructorName?.isNotEmpty ?? false)
                    _InfoRow(
                      label: l10n.sessionDetailTeacher,
                      value: item.instructorName!,
                    ),
                  if (item.location?.isNotEmpty ?? false)
                    _InfoRow(
                      label: l10n.sessionDetailRoom,
                      value: item.location!,
                    ),
                  if (item.notes?.isNotEmpty ?? false)
                    _InfoRow(
                      label: l10n.sessionDetailNotes,
                      value: item.notes!,
                    ),
                  // Lỗi tải lịch sử điểm danh → ẩn dòng thay vì báo sai
                  if (state.status != StudentSessionStatus.failure)
                    _InfoRow(
                      key: const Key('session_attendance_row'),
                      label: l10n.sessionDetailAttendance,
                      value: attendance,
                      valueColor: attendanceColor,
                    ),
                ],
              ),
              if (widget.onOpenCourse != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.sm,
                    AppSpacing.sm,
                    AppSpacing.sm,
                    0,
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: widget.onOpenCourse,
                      icon: const Icon(Icons.menu_book_outlined),
                      label: Text(l10n.sessionDetailOpenCourse),
                    ),
                  ),
                ),
              if (absenceRequest != null) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    0,
                  ),
                  child: AppSectionTitle(l10n.studentAbsenceSection),
                ),
                _AbsenceStatusRow(
                  request: absenceRequest,
                  onTap: () => _openAbsenceDetail(absenceRequest),
                ),
              ],
            ],
          ),
          bottomNavigationBar:
              action == SessionCheckAction.none && !showAbsenceButton
              ? null
              : SafeArea(
                  minimum: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    AppSpacing.md,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (action != SessionCheckAction.none)
                        _checkButton(context, state, action, l10n),
                      if (showAbsenceButton) ...[
                        if (action != SessionCheckAction.none) AppSpacing.vGap8,
                        AppButton(
                          key: const Key('session_request_absence'),
                          label: l10n.studentAbsenceRequestAction,
                          variant: AppButtonVariant.secondary,
                          onPressed: _openAbsenceForm,
                        ),
                      ],
                    ],
                  ),
                ),
        );
      },
    );
  }

  Widget _checkButton(
    BuildContext context,
    StudentSessionState state,
    SessionCheckAction action,
    AppLocalizations l10n,
  ) => action == SessionCheckAction.checkIn
      ? AppButton(
          key: const Key('session_check_in'),
          label: l10n.sessionDetailCheckIn,
          icon: Icons.check_rounded,
          loading: state.submitting,
          onPressed: () => context.read<StudentSessionCubit>().checkIn(),
        )
      : AppButton(
          key: const Key('session_check_out'),
          label: l10n.sessionDetailCheckOut,
          icon: Icons.logout_rounded,
          variant: AppButtonVariant.secondary,
          loading: state.submitting,
          onPressed: () => context.read<StudentSessionCubit>().checkOut(),
        );
}

/// Đơn xin phép của buổi (ai gửi cũng hiện); bấm mở chi tiết đơn.
class _AbsenceStatusRow extends StatelessWidget {
  const _AbsenceStatusRow({required this.request, required this.onTap});

  final AbsenceRequest request;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tone = request.status.tone;
    final color = childRecordsToneColor(context, tone);
    final createdAt = request.createdAt;
    // Đơn mình gửi: thời điểm gửi; đơn phụ huynh: "Phụ huynh gửi"
    final sub = [
      if (!request.isFiledByStudent)
        l10n.studentAbsenceFiledByParent
      else if (createdAt != null)
        l10n.parentP2AbsenceSentAt(formatChildVnDateTime(createdAt)),
      request.reason,
    ].where((s) => s.isNotEmpty).join(' · ');
    return AppListRow(
      key: const Key('session_absence_status'),
      leading: AppIconBadge(
        Icons.description_outlined,
        color: color,
        background: color.withValues(alpha: 0.12),
      ),
      title: l10n.studentAbsenceRowTitle,
      subtitle: sub,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ChildRecordsStatus(
            label: request.status.label(l10n),
            tone: tone,
            trailing: true,
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ],
      ),
      onTap: onTap,
    );
  }
}

/// Dòng nhãn – giá trị phẳng.
class _InfoRow extends StatelessWidget {
  const _InfoRow({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: Text(
                label,
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
            ),
            AppSpacing.hGap12,
            Expanded(
              flex: 3,
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: tt.bodyMedium?.copyWith(
                  color: valueColor ?? cs.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
