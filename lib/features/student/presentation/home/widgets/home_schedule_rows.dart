import 'package:flutter/material.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/features/student/presentation/home/widgets/home_status_chip.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// HH:mm theo giờ máy.
String homeTime(DateTime time) {
  final local = time.toLocal();
  return '${local.hour.toString().padLeft(2, '0')}:'
      '${local.minute.toString().padLeft(2, '0')}';
}

/// Dòng phụ buổi học: GV / địa điểm / tự học trực tuyến.
String homeScheduleSubtitle(AppLocalizations l10n, ScheduleItemModel item) {
  final teacher = item.instructorName;
  if (teacher != null && teacher.isNotEmpty) {
    return l10n.studentScheduleTeacherShort(teacher);
  }
  final location = item.location;
  if (location != null && location.isNotEmpty) return location;
  return l10n.studentScheduleSelfStudyOnline;
}

/// Lịch hôm nay: giờ bên trái, tên + GV, chip loại buổi; buổi đang/sắp diễn ra được tô.
class HomeScheduleRows extends StatelessWidget {
  const HomeScheduleRows({
    super.key,
    required this.items,
    required this.onTap,
    this.activeId,
  });

  final List<ScheduleItemModel> items;
  final String? activeId;
  final void Function(ScheduleItemModel) onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return Material(
      type: MaterialType.transparency,
      child: AppRowGroup(
        surface: false,
        indent: 0,
        children: [
          for (final item in items)
            AppListRow(
              padding: AppSpacing.paddingVerticalMd,
              onTap: () => onTap(item),
              leading: _TimeLeading(
                start: homeTime(item.startTime),
                end: homeTime(item.endTime),
                color: item.id == activeId ? cs.primary : null,
              ),
              title: item.title,
              subtitle: homeScheduleSubtitle(l10n, item),
              trailing: HomeStatusChip(
                label: _typeLabel(l10n, item.type),
                color: _typeColor(context, item.type),
              ),
            ),
        ],
      ),
    );
  }

  String _typeLabel(AppLocalizations l10n, String type) =>
      switch (type.toLowerCase()) {
        'livestream' => l10n.studentScheduleTypeLive,
        'quiz' => l10n.studentScheduleTypeQuiz,
        'deadline' => l10n.studentScheduleTypeDeadline,
        _ => l10n.studentScheduleTypeVideo,
      };

  Color _typeColor(BuildContext context, String type) {
    final cs = Theme.of(context).colorScheme;
    return switch (type.toLowerCase()) {
      'livestream' => cs.error,
      'quiz' => cs.tertiary,
      'deadline' => context.tokens.streak,
      _ => cs.primary,
    };
  }
}

class _TimeLeading extends StatelessWidget {
  const _TimeLeading({required this.start, required this.end, this.color});

  final String start;
  final String end;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    // scaleDown để giờ không xuống dòng khi phóng chữ lớn
    return SizedBox(
      width: AppSpacing.section - AppSpacing.sm,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              start,
              style: tt.titleMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              end,
              style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
