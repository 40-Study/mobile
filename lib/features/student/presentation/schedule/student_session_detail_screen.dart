import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/bloc/session_detail/student_session_cubit.dart';
import 'package:study/features/student/bloc/session_detail/student_session_state.dart';
import 'package:study/features/student/data/models/schedule_item_model.dart';
import 'package:study/features/student/data/sessions/session_attendance_record.dart';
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
  });

  final ScheduleItemModel item;
  final VoidCallback? onOpenCourse;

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
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context)!;
    final item = widget.item;
    final date = DateFormat(
      'EEEE dd/MM',
      l10n.localeName,
    ).format(item.startTime);
    final headline = '$date · ${_hm(item.startTime)}–${_hm(item.endTime)}';
    final topic = item.topic;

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
            ],
          ),
          bottomNavigationBar: action == SessionCheckAction.none
              ? null
              : SafeArea(
                  minimum: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    AppSpacing.md,
                  ),
                  child: action == SessionCheckAction.checkIn
                      ? AppButton(
                          key: const Key('session_check_in'),
                          label: l10n.sessionDetailCheckIn,
                          icon: Icons.check_rounded,
                          loading: state.submitting,
                          onPressed: () =>
                              context.read<StudentSessionCubit>().checkIn(),
                        )
                      : AppButton(
                          key: const Key('session_check_out'),
                          label: l10n.sessionDetailCheckOut,
                          icon: Icons.logout_rounded,
                          variant: AppButtonVariant.secondary,
                          loading: state.submitting,
                          onPressed: () =>
                              context.read<StudentSessionCubit>().checkOut(),
                        ),
                ),
        );
      },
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
