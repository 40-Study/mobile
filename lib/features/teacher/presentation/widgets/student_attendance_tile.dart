import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:study/theme/theme.dart';

/// Trạng thái điểm danh của buổi học.
enum AttendanceStatus {
  /// Chưa đánh dấu - không có bản ghi đã lưu
  unmarked,

  /// Có mặt
  present,

  /// Đi muộn
  late,

  /// Vắng
  absent,

  /// Có phép
  excused,
}

extension AttendanceStatusX on AttendanceStatus {
  String get label => switch (this) {
    AttendanceStatus.unmarked => 'Chưa đánh dấu',
    AttendanceStatus.present => 'Có mặt',
    AttendanceStatus.late => 'Đi muộn',
    AttendanceStatus.absent => 'Vắng',
    AttendanceStatus.excused => 'Có phép',
  };

  String get apiValue => switch (this) {
    AttendanceStatus.unmarked => '',
    AttendanceStatus.present => 'present',
    AttendanceStatus.late => 'late',
    AttendanceStatus.absent => 'absent',
    AttendanceStatus.excused => 'excused',
  };

  IconData get icon => switch (this) {
    AttendanceStatus.unmarked => Icons.radio_button_unchecked,
    AttendanceStatus.present => Icons.check_circle_outline,
    AttendanceStatus.late => Icons.schedule,
    AttendanceStatus.absent => Icons.cancel_outlined,
    AttendanceStatus.excused => Icons.event_available_outlined,
  };

  (Color, Color) colors(ColorScheme cs) => switch (this) {
    AttendanceStatus.present => (
      cs.secondaryContainer,
      cs.onSecondaryContainer,
    ),
    AttendanceStatus.late => (cs.tertiaryContainer, cs.onTertiaryContainer),
    AttendanceStatus.absent => (cs.errorContainer, cs.onErrorContainer),
    AttendanceStatus.excused => (cs.primaryContainer, cs.onPrimaryContainer),
    AttendanceStatus.unmarked => (cs.surfaceContainerHigh, cs.onSurface),
  };

  static AttendanceStatus fromApi(String? value) => switch (value) {
    'present' => AttendanceStatus.present,
    'late' => AttendanceStatus.late,
    'absent' => AttendanceStatus.absent,
    'excused' => AttendanceStatus.excused,
    _ => AttendanceStatus.unmarked,
  };
}

/// Hàng học viên phẳng; nền và đường kẻ do danh sách quyết định.
class StudentAttendanceTile extends StatelessWidget {
  const StudentAttendanceTile({
    super.key,
    required this.name,
    required this.status,
    required this.onStatusChanged,
    this.identifier,
    this.note,
    this.onNoteEdit,
    this.avatarUrl,
    this.isDisabled = false,
  });

  final String name;
  final AttendanceStatus status;
  final ValueChanged<AttendanceStatus> onStatusChanged;
  final String? identifier;
  final String? note;
  final VoidCallback? onNoteEdit;
  final String? avatarUrl;
  final bool isDisabled;

  static const _choices = [
    AttendanceStatus.present,
    AttendanceStatus.late,
    AttendanceStatus.absent,
    AttendanceStatus.excused,
  ];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final hasNote = note?.trim().isNotEmpty == true;
    final muted = tt.bodySmall?.copyWith(color: cs.onSurfaceVariant);
    final (avatarBackground, avatarForeground) = status.colors(cs);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.sm,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: avatarBackground,
                foregroundColor: avatarForeground,
                backgroundImage: avatarUrl != null
                    ? NetworkImage(avatarUrl!)
                    : null,
                child: avatarUrl == null
                    ? Text(
                        name.isEmpty
                            ? '?'
                            : name
                                  .trim()
                                  .split(' ')
                                  .last
                                  .characters
                                  .first
                                  .toUpperCase(),
                      )
                    : null,
              ),
              AppSpacing.hGap12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: tt.titleMedium),
                    if (identifier != null) Text(identifier!, style: muted),
                    if (hasNote)
                      Text(
                        note!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: muted,
                      ),
                  ],
                ),
              ),
              if (onNoteEdit != null)
                IconButton(
                  tooltip: hasNote
                      ? 'Sửa ghi chú điểm danh của $name'
                      : 'Ghi chú điểm danh của $name',
                  onPressed: isDisabled ? null : onNoteEdit,
                  icon: Icon(
                    hasNote ? Icons.sticky_note_2 : Icons.edit_note,
                    color: hasNote ? cs.primary : cs.onSurfaceVariant,
                  ),
                  constraints: const BoxConstraints.tightFor(
                    width: 48,
                    height: 48,
                  ),
                ),
            ],
          ),
          AppSpacing.vGap8,
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: LayoutBuilder(
              builder: (context, box) {
                // Màn hẹp hoặc chữ lớn: lưới 2×2
                final columns =
                    box.maxWidth < 300 ||
                        MediaQuery.textScalerOf(context).scale(14) > 18
                    ? 2
                    : 4;
                final width =
                    (box.maxWidth - AppSpacing.xs * (columns - 1)) / columns;
                return Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final choice in _choices)
                      SizedBox(
                        width: width - 0.01,
                        child: _StatusButton(
                          status: choice,
                          studentName: name,
                          isSelected: status == choice,
                          onPressed: isDisabled
                              ? null
                              : () {
                                  HapticFeedback.selectionClick();
                                  onStatusChanged(choice);
                                },
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusButton extends StatelessWidget {
  const _StatusButton({
    required this.status,
    required this.studentName,
    required this.isSelected,
    required this.onPressed,
  });

  final AttendanceStatus status;
  final String studentName;
  final bool isSelected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final (selectedBackground, selectedForeground) = status.colors(cs);
    final background = isSelected
        ? selectedBackground
        : cs.surfaceContainerHigh;
    final foreground = isSelected ? selectedForeground : cs.onSurface;

    return MergeSemantics(
      child: Semantics(
        label: studentName,
        selected: isSelected,
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: background,
            foregroundColor: foreground,
            disabledBackgroundColor: background,
            disabledForegroundColor: foreground,
            minimumSize: const Size(48, 48),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            shape: RoundedRectangleBorder(
              borderRadius: AppRadius.borderMd,
              side: isSelected
                  ? BorderSide(color: selectedForeground)
                  : BorderSide.none,
            ),
            textStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
            animationDuration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 150),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isSelected) ...[
                Icon(status.icon, size: AppIconSize.xs),
                AppSpacing.hGap4,
              ],
              Flexible(
                child: Text(
                  status.label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
