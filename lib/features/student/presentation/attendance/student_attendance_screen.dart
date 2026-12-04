import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/student/bloc/attendance/student_attendance_cubit.dart';
import 'package:study/features/student/data/models/student_attendance.dart';
import 'package:study/features/student/presentation/absence/student_absence_requests_screen.dart';
import 'package:study/features/student/presentation/grades/student_records_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

class StudentAttendanceScreen extends StatelessWidget {
  const StudentAttendanceScreen({super.key});

  void _openClass(BuildContext context, String? className) {
    final cubit = context.read<StudentAttendanceCubit>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: StudentAttendanceClassScreen(className: className),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: context.surfaceBg,
      appBar: AppBar(
        title: Text(l10n.studentAttendanceTitle),
        actions: [
          IconButton(
            key: const Key('attendance_absence_requests'),
            tooltip: l10n.studentAbsenceTitle,
            icon: const Icon(Icons.event_busy_outlined),
            onPressed: () => openStudentAbsenceRequests(context),
          ),
        ],
      ),
      body: BlocBuilder<StudentAttendanceCubit, StudentAttendanceState>(
        builder: (context, state) {
          final cubit = context.read<StudentAttendanceCubit>();
          // Nhóm theo tên lớp, giữ thứ tự xuất hiện đầu tiên
          final groups = <String?, List<StudentAttendance>>{};
          for (final item in state.items) {
            (groups[item.className] ??= []).add(item);
          }
          return StudentRecordsBody(
            loading: _isLoading(state),
            failure: state.failure,
            empty: l10n.studentAttendanceEmpty,
            emptyIcon: Icons.fact_check_outlined,
            onRefresh: cubit.load,
            // Lỗi trang sau → thử lại trang đó; lỗi refresh → tải lại trang 1
            onRetry: state.failedOnLoadMore ? cubit.loadMore : cubit.load,
            children: [
              if (groups.isNotEmpty) ...[
                StudentRecordsSectionHeader(
                  title: l10n.studentAttendanceByClass,
                ),
                for (final (i, group) in groups.entries.indexed) ...[
                  if (i > 0) const StudentRecordDivider(),
                  _ClassSummaryRow(
                    className: group.key,
                    items: group.value,
                    onTap: () => _openClass(context, group.key),
                  ),
                ],
                AppSpacing.vGap16,
                StudentRecordsSectionHeader(
                  title: l10n.studentAttendanceRecent,
                ),
              ],
              ..._sessionRows(context, state, state.items),
            ],
          );
        },
      ),
    );
  }
}

bool _isLoading(StudentAttendanceState state) =>
    state.status == StudentAttendanceLoadStatus.initial ||
    state.status == StudentAttendanceLoadStatus.loading;

/// Các dòng buổi học + nút "Xem thêm" (nạp trang tiếp theo của cubit).
List<Widget> _sessionRows(
  BuildContext context,
  StudentAttendanceState state,
  List<StudentAttendance> items,
) {
  final l10n = AppLocalizations.of(context)!;
  final cubit = context.read<StudentAttendanceCubit>();
  return [
    for (var i = 0; i < items.length; i++) ...[
      if (i > 0) const StudentRecordDivider(),
      _AttendanceTile(item: items[i]),
    ],
    if (state.hasMore && items.isNotEmpty)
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
  ];
}

(String, Color) _statusLabel(BuildContext context, StudentAttendanceStatus s) {
  final l10n = AppLocalizations.of(context)!;
  final cs = Theme.of(context).colorScheme;
  final tokens = context.tokens;
  return switch (s) {
    StudentAttendanceStatus.present => (
      l10n.studentAttendancePresent,
      tokens.success,
    ),
    StudentAttendanceStatus.absent => (l10n.studentAttendanceAbsent, cs.error),
    StudentAttendanceStatus.late => (l10n.studentAttendanceLate, tokens.streak),
    StudentAttendanceStatus.excused => (
      l10n.studentAttendanceExcused,
      cs.primary,
    ),
    StudentAttendanceStatus.unknown => (
      l10n.studentAttendanceUnknown,
      cs.onSurfaceVariant,
    ),
  };
}

/// Một lớp: tên, tóm tắt các buổi lệch (vắng/muộn/có phép), tỉ lệ có mặt.
class _ClassSummaryRow extends StatelessWidget {
  const _ClassSummaryRow({
    required this.className,
    required this.items,
    required this.onTap,
  });

  final String? className;
  final List<StudentAttendance> items;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    int count(StudentAttendanceStatus s) =>
        items.where((e) => e.status == s).length;
    // Muộn tính có mặt, có phép thì không (khớp BE)
    final attended =
        count(StudentAttendanceStatus.present) +
        count(StudentAttendanceStatus.late);
    final deviations = [
      for (final s in const [
        StudentAttendanceStatus.absent,
        StudentAttendanceStatus.late,
        StudentAttendanceStatus.excused,
        StudentAttendanceStatus.unknown,
      ])
        if (count(s) > 0) '${_statusLabel(context, s).$1} ${count(s)}',
    ];
    final summary = deviations.isEmpty
        ? l10n.studentAttendanceClassCount(items.length)
        : deviations.join(' · ');
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSpacing.xxxl),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      className ?? l10n.studentAttendanceUnknown,
                      style: tt.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      summary,
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              AppSpacing.hGap8,
              Text(
                '$attended/${items.length}',
                style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

/// Các buổi của một lớp, mới nhất trước; dùng chung cubit với màn tổng.
/// Các buổi của một lớp, dùng chung cubit với màn tổng.
class StudentAttendanceClassScreen extends StatelessWidget {
  const StudentAttendanceClassScreen({super.key, required this.className});
  final String? className;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: context.surfaceBg,
      appBar: AppBar(title: Text(className ?? l10n.studentAttendanceUnknown)),
      body: BlocBuilder<StudentAttendanceCubit, StudentAttendanceState>(
        builder: (context, state) {
          final cubit = context.read<StudentAttendanceCubit>();
          final indexed =
              [
                  for (final (i, item) in state.items.indexed)
                    if (item.className == className) (i, item),
                ]
                // Mới nhất trước; buổi chưa có giờ xuống cuối, giữ thứ tự gốc
                ..sort((a, b) {
                  final ta = a.$2.sessionStartTime;
                  final tb = b.$2.sessionStartTime;
                  if (ta == null && tb == null) return a.$1.compareTo(b.$1);
                  if (ta == null) return 1;
                  if (tb == null) return -1;
                  final c = tb.compareTo(ta);
                  return c != 0 ? c : a.$1.compareTo(b.$1);
                });
          return StudentRecordsBody(
            loading: _isLoading(state),
            failure: state.failure,
            empty: l10n.studentAttendanceEmpty,
            emptyIcon: Icons.fact_check_outlined,
            onRefresh: cubit.load,
            onRetry: state.failedOnLoadMore ? cubit.loadMore : cubit.load,
            children: _sessionRows(context, state, [
              for (final e in indexed) e.$2,
            ]),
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
    // Backend trả kèm offset; hiển thị theo giờ máy
    final start = item.sessionStartTime?.toLocal();
    final (label, tone) = _statusLabel(context, item.status);
    final sub = tt.bodySmall?.copyWith(color: cs.onSurfaceVariant);
    final meta = [
      item.className ?? l10n.studentAttendanceUnknown,
      if ((item.lateMinutes ?? 0) > 0)
        l10n.studentAttendanceLateMinutes(item.lateMinutes!),
      ?item.note,
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Ngày/giờ buổi học bên trái
          SizedBox(
            width: AppSpacing.xxxl + AppSpacing.xs,
            child: start == null
                ? Icon(Icons.event_outlined, color: cs.onSurfaceVariant)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat('d/M').format(start),
                        style: tt.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        DateFormat.Hm(l10n.localeName).format(start),
                        style: sub,
                      ),
                    ],
                  ),
          ),
          AppSpacing.hGap12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.sessionTitle ??
                      item.className ??
                      l10n.studentAttendanceUnknown,
                  style: tt.titleSmall,
                ),
                const SizedBox(height: 2),
                StudentRecordMeta(meta),
              ],
            ),
          ),
          AppSpacing.hGap8,
          // Trạng thái: chữ màu + chấm nhỏ, không nền
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(color: tone, shape: BoxShape.circle),
                child: const SizedBox.square(dimension: AppSpacing.sm - 2),
              ),
              AppSpacing.hGap4,
              Text(
                label,
                style: tt.labelLarge?.copyWith(
                  color: tone,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
