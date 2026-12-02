import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/student/bloc/attendance/student_attendance_cubit.dart';
import 'package:study/features/student/data/models/student_attendance.dart';
import 'package:study/features/student/presentation/grades/student_records_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

class StudentAttendanceScreen extends StatelessWidget {
  const StudentAttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: context.surfaceBg,
      appBar: AppBar(title: Text(l10n.studentAttendanceTitle)),
      body: BlocBuilder<StudentAttendanceCubit, StudentAttendanceState>(
        builder: (context, state) {
          final cubit = context.read<StudentAttendanceCubit>();
          return StudentRecordsBody(
            loading:
                state.status == StudentAttendanceLoadStatus.initial ||
                state.status == StudentAttendanceLoadStatus.loading,
            failure: state.failure,
            empty: l10n.studentAttendanceEmpty,
            emptyIcon: Icons.fact_check_outlined,
            onRefresh: cubit.load,
            // Lỗi ở trang tiếp theo → thử lại trang đó; lỗi refresh → tải lại trang 1
            onRetry: state.failedOnLoadMore ? cubit.loadMore : cubit.load,
            children: [
              for (var i = 0; i < state.items.length; i++) ...[
                if (i > 0) const StudentRecordDivider(),
                _AttendanceTile(item: state.items[i]),
              ],
              if (state.hasMore)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    0,
                  ),
                  child: AppButton(
                    label: l10n.studentAttendanceLoadMore,
                    variant: AppButtonVariant.secondary,
                    loading: state.loadingMore,
                    onPressed:
                        state.loadingMore ||
                            state.status == StudentAttendanceLoadStatus.loading
                        ? null
                        : cubit.loadMore,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _AttendanceTile extends StatelessWidget {
  const _AttendanceTile({required this.item});
  final StudentAttendance item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final tokens = context.tokens;
    final start = item.sessionStartTime?.toUtc().add(const Duration(hours: 7));
    final (String label, Color fg, Color bg) = switch (item.status) {
      StudentAttendanceStatus.present => (
        l10n.studentAttendancePresent,
        tokens.onSuccessContainer,
        tokens.successContainer,
      ),
      StudentAttendanceStatus.absent => (
        l10n.studentAttendanceAbsent,
        cs.onErrorContainer,
        cs.errorContainer,
      ),
      StudentAttendanceStatus.late => (
        l10n.studentAttendanceLate,
        tokens.streak,
        tokens.streakContainer,
      ),
      StudentAttendanceStatus.excused => (
        l10n.studentAttendanceExcused,
        cs.onPrimaryContainer,
        cs.primaryContainer,
      ),
      StudentAttendanceStatus.unknown => (
        l10n.studentAttendanceUnknown,
        cs.onSurfaceVariant,
        cs.surfaceContainerHigh,
      ),
    };
    final sub = tt.bodySmall?.copyWith(color: cs.onSurfaceVariant);
    return StudentRecordRow(
      // Ngày/giờ buổi học bên trái
      leading: SizedBox(
        width: AppSpacing.xxxl + AppSpacing.xs,
        child: start == null
            ? Icon(Icons.event_outlined, color: cs.onSurfaceVariant)
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat.Md(l10n.localeName).format(start),
                    style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  Text(
                    DateFormat.Hm(l10n.localeName).format(start),
                    style: sub,
                  ),
                ],
              ),
      ),
      title: item.className ?? l10n.studentAttendanceUnknown,
      lines: [
        if (item.sessionTitle != null) Text(item.sessionTitle!, style: sub),
        if ((item.lateMinutes ?? 0) > 0)
          Text(
            l10n.studentAttendanceLateMinutes(item.lateMinutes!),
            style: tt.bodySmall?.copyWith(color: tokens.streak),
          ),
        if (item.note != null) Text(item.note!, style: sub),
      ],
      trailing: DecoratedBox(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: AppRadius.borderFull,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm + 2,
            vertical: AppSpacing.xs,
          ),
          child: Text(
            label,
            style: tt.labelMedium?.copyWith(
              color: fg,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
