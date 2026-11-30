import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/student/bloc/attendance/student_attendance_cubit.dart';
import 'package:study/features/student/data/models/student_attendance.dart';
import 'package:study/features/student/presentation/grades/student_records_widgets.dart';
import 'package:study/l10n/app_localizations.dart';

class StudentAttendanceScreen extends StatelessWidget {
  const StudentAttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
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
            onRefresh: cubit.load,
            // Lỗi ở trang tiếp theo → thử lại trang đó; lỗi refresh → tải lại trang 1
            onRetry: state.failedOnLoadMore ? cubit.loadMore : cubit.load,
            children: [
              for (final item in state.items) _AttendanceTile(item: item),
              if (state.hasMore)
                TextButton(
                  onPressed:
                      state.loadingMore ||
                          state.status == StudentAttendanceLoadStatus.loading
                      ? null
                      : cubit.loadMore,
                  child: state.loadingMore
                      ? const CircularProgressIndicator()
                      : Text(l10n.studentAttendanceLoadMore),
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
    final start = item.sessionStartTime;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.className ?? l10n.studentAttendanceUnknown,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (item.sessionTitle != null) Text(item.sessionTitle!),
            if (start != null)
              Text(
                DateFormat.yMd(
                  l10n.localeName,
                ).add_Hm().format(start.toUtc().add(const Duration(hours: 7))),
              ),
            Text(switch (item.status) {
              StudentAttendanceStatus.present => l10n.studentAttendancePresent,
              StudentAttendanceStatus.absent => l10n.studentAttendanceAbsent,
              StudentAttendanceStatus.late => l10n.studentAttendanceLate,
              StudentAttendanceStatus.excused => l10n.studentAttendanceExcused,
              StudentAttendanceStatus.unknown => l10n.studentAttendanceUnknown,
            }),
            if ((item.lateMinutes ?? 0) > 0)
              Text(l10n.studentAttendanceLateMinutes(item.lateMinutes!)),
            if (item.note != null) Text(item.note!),
          ],
        ),
      ),
    );
  }
}
