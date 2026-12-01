import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/features/teacher/data/teacher_absence_request_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/student_attendance_tile.dart';
import 'package:study/theme/theme.dart';

/// Duyệt đơn ghi đè điểm danh, nên cho xem trạng thái hiện tại trước.
class ApproveAbsenceSheet extends StatefulWidget {
  const ApproveAbsenceSheet({
    super.key,
    required this.api,
    required this.request,
  });
  final TeacherApi api;
  final AbsenceRequest request;

  @override
  State<ApproveAbsenceSheet> createState() => _ApproveAbsenceSheetState();
}

class _ApproveAbsenceSheetState extends State<ApproveAbsenceSheet> {
  late final Future<AttendanceStatus> _current = _load();

  Future<AttendanceStatus> _load() async {
    final rows = teacherList(
      await widget.api.get('/sessions/${widget.request.sessionId}/attendances'),
    );
    for (final row in rows) {
      if (row['student_id']?.toString() == widget.request.studentId) {
        return AttendanceStatusX.fromApi(row['status']?.toString());
      }
    }
    return AttendanceStatus.unmarked;
  }

  String _impact(AsyncSnapshot<AttendanceStatus> snapshot, String name) {
    if (snapshot.hasError) {
      return 'Chưa kiểm tra được điểm danh hiện tại. Duyệt đơn sẽ ghi Có phép '
          'cho $name, thay trạng thái đang có.';
    }
    return switch (snapshot.data) {
      null => 'Đang kiểm tra điểm danh hiện tại…',
      AttendanceStatus.unmarked => 'Duyệt đơn sẽ ghi Có phép cho $name.',
      AttendanceStatus.excused => '$name đã được ghi Có phép.',
      final status =>
        'Duyệt đơn sẽ đổi điểm danh của $name từ ${status.label} sang Có phép.',
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final request = widget.request;
    final time = [
      request.startTime,
      request.endTime,
    ].where((value) => value.isNotEmpty).join('–');
    final name = request.studentName.trim().isEmpty
        ? 'học viên'
        : request.studentName;
    return SafeArea(
      child: FutureBuilder<AttendanceStatus>(
        future: _current,
        builder: (context, snapshot) {
          final ready = snapshot.connectionState == ConnectionState.done;
          final conflict =
              snapshot.hasError ||
              snapshot.data == AttendanceStatus.present ||
              snapshot.data == AttendanceStatus.late;
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Cho phép $name vắng?',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                AppSpacing.vGap4,
                Text(
                  [
                    request.className,
                    DateFormat('dd/MM/yyyy').format(request.sessionDate),
                    time,
                  ].where((value) => value.isNotEmpty).join(' · '),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
                AppSpacing.vGap16,
                Text('Lý do', style: theme.textTheme.titleSmall),
                AppSpacing.vGap4,
                Text(
                  request.reason.trim().isEmpty
                      ? 'Phụ huynh không ghi lý do.'
                      : request.reason,
                  style: theme.textTheme.bodyLarge,
                ),
                AppSpacing.vGap16,
                Container(
                  padding: AppSpacing.paddingMd,
                  decoration: BoxDecoration(
                    color: conflict
                        ? cs.tertiaryContainer
                        : cs.surfaceContainerHigh,
                    borderRadius: AppRadius.borderMd,
                  ),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      _impact(snapshot, name),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: conflict ? cs.onTertiaryContainer : cs.onSurface,
                      ),
                    ),
                  ),
                ),
                AppSpacing.vGap16,
                FilledButton(
                  onPressed: ready ? () => Navigator.pop(context, true) : null,
                  child: Text(
                    conflict ? 'Vẫn duyệt và ghi Có phép' : 'Duyệt đơn',
                  ),
                ),
                AppSpacing.vGap8,
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Để sau'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
