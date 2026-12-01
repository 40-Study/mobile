import 'package:flutter/material.dart';
import 'package:study/utils/string_resources.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_elements.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_teachers_panel.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/theme/theme.dart';

class TeacherClassOverview extends StatelessWidget {
  const TeacherClassOverview({
    super.key,
    required this.detail,
    required this.loadTeachers,
    required this.onManageTeachers,
    required this.onOpenSchedules,
    this.onEditClass,
    this.teachersRevision,
  });
  final TeacherClassData detail;
  final Future<List<Map<String, dynamic>>> Function() loadTeachers;
  final VoidCallback onManageTeachers;
  final VoidCallback onOpenSchedules;
  final VoidCallback? onEditClass;
  final Object? teachersRevision;
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(AppSpacing.lg),
    children: [
      if (detail.canManage && detail.json['status'] == 'draft') ...[
        TeacherClassPanel(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Lớp đang ở bản nháp. Thêm lịch hoặc chỉnh trạng thái khi lớp sẵn sàng.',
              ),
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  TextButton(
                    onPressed: onOpenSchedules,
                    child: const Text('Mở lịch định kỳ'),
                  ),
                ],
              ),
            ],
          ),
        ),
        AppSpacing.vGap12,
      ],
      TeacherClassPanel(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.teacherClassGeneralInfo,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            if ('${detail.json['description'] ?? ''}'.trim().isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Text(
                  '${detail.json['description']}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            AppSpacing.vGap12,
            _classFact(
              context,
              Icons.info_outline,
              context.l10n.status,
              teacherStatus(detail.json['status']),
            ),
            _classFact(
              context,
              Icons.event_seat_outlined,
              'Sức chứa',
              '${detail.json['max_students'] ?? 'Chưa đặt'}',
            ),
            if (onEditClass != null)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: onEditClass,
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(context.l10n.teacherClassEditTitle),
                ),
              ),
            AppSpacing.vGap12,
            Wrap(
              spacing: AppSpacing.xl,
              runSpacing: AppSpacing.md,
              children: [
                _summary(
                  context,
                  Icons.people_outline,
                  '${detail.json['student_count'] ?? '—'}',
                  context.l10n.students,
                ),
                _summary(
                  context,
                  Icons.school_outlined,
                  '${detail.json['teacher_count'] ?? '—'}',
                  context.l10n.teacherClassSummaryTeachers,
                ),
              ],
            ),
            if (detail.json['start_date'] != null ||
                detail.json['end_date'] != null)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: Divider(height: 1),
              ),
            if (detail.json['start_date'] != null)
              _classFact(
                context,
                Icons.event_available_outlined,
                context.l10n.teacherClassStart,
                teacherClassDate(detail.json['start_date']),
              ),
            if (detail.json['end_date'] != null)
              _classFact(
                context,
                Icons.event_outlined,
                context.l10n.teacherClassEnd,
                teacherClassDate(detail.json['end_date']),
              ),
          ],
        ),
      ),
      TeacherSectionTitle(title: context.l10n.teacherClassAssignedTeachers),
      TeacherClassTeachersPanel(
        load: loadTeachers,
        refreshToken: teachersRevision,
      ),
      AppSpacing.vGap8,
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton.icon(
          onPressed: onManageTeachers,
          icon: const Icon(Icons.groups_outlined),
          label: Text(
            detail.canAssignTeachers
                ? 'Quản lý giáo viên'
                : 'Xem danh sách giáo viên',
          ),
        ),
      ),
    ],
  );
  Widget _summary(
    BuildContext context,
    IconData icon,
    String value,
    String label,
  ) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, color: Theme.of(context).colorScheme.primary),
      AppSpacing.hGap12,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    ],
  );
  Widget _classFact(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: AppIconSize.md,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        AppSpacing.hGap8,
        Expanded(
          child: Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              Text(
                value,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
