import 'package:flutter/material.dart';
import 'package:study/theme/theme.dart';

/// Tone màu dùng chung cho trạng thái (chỉ tô chữ/chấm/chip nhỏ, không tô nền dòng).
enum TeacherTone { neutral, primary, success, warning, danger }

Color teacherToneColor(BuildContext context, TeacherTone tone) {
  final cs = Theme.of(context).colorScheme;
  final t = context.tokens;
  return switch (tone) {
    TeacherTone.neutral => cs.onSurfaceVariant,
    TeacherTone.primary => cs.primary,
    TeacherTone.success => t.success,
    TeacherTone.warning => t.streak,
    TeacherTone.danger => cs.error,
  };
}

Color teacherToneContainer(BuildContext context, TeacherTone tone) {
  final cs = Theme.of(context).colorScheme;
  final t = context.tokens;
  return switch (tone) {
    TeacherTone.neutral => cs.surfaceContainerHighest,
    TeacherTone.primary => cs.primaryContainer,
    TeacherTone.success => t.successContainer,
    TeacherTone.warning => t.streakContainer,
    TeacherTone.danger => cs.errorContainer,
  };
}

/// Trạng thái bằng chấm + chữ màu (không chỉ dựa vào màu).
class TeacherStatus extends StatelessWidget {
  const TeacherStatus(this.label, {super.key, this.tone = TeacherTone.neutral});
  final String label;
  final TeacherTone tone;

  @override
  Widget build(BuildContext context) {
    final color = teacherToneColor(context, tone);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

/// Trạng thái điểm danh: ký hiệu + chữ (✓ Có mặt · M Muộn · ✕ Vắng · P Có phép).
enum TeacherAttendanceMark { unmarked, present, late, absent, excused }

extension TeacherAttendanceMarkX on TeacherAttendanceMark {
  /// Map sang enum BE (present/absent/late/excused); unmarked = chưa có bản ghi.
  String? get apiValue => switch (this) {
    TeacherAttendanceMark.unmarked => null,
    TeacherAttendanceMark.present => 'present',
    TeacherAttendanceMark.late => 'late',
    TeacherAttendanceMark.absent => 'absent',
    TeacherAttendanceMark.excused => 'excused',
  };

  String get symbol => switch (this) {
    TeacherAttendanceMark.unmarked => '',
    TeacherAttendanceMark.present => '✓',
    TeacherAttendanceMark.late => 'M',
    TeacherAttendanceMark.absent => '✕',
    TeacherAttendanceMark.excused => 'P',
  };

  TeacherTone get tone => switch (this) {
    TeacherAttendanceMark.unmarked => TeacherTone.neutral,
    TeacherAttendanceMark.present => TeacherTone.success,
    TeacherAttendanceMark.late => TeacherTone.warning,
    TeacherAttendanceMark.absent => TeacherTone.danger,
    TeacherAttendanceMark.excused => TeacherTone.primary,
  };

  static TeacherAttendanceMark fromApi(String? value) => switch (value) {
    'present' => TeacherAttendanceMark.present,
    'late' => TeacherAttendanceMark.late,
    'absent' => TeacherAttendanceMark.absent,
    'excused' => TeacherAttendanceMark.excused,
    _ => TeacherAttendanceMark.unmarked,
  };
}

/// Chip trạng thái điểm danh; "Có mặt" chỉ viền, ngoại lệ có nền nhạt.
class TeacherAttendanceChip extends StatelessWidget {
  const TeacherAttendanceChip({
    super.key,
    required this.mark,
    required this.label,
    this.caret = false,
  });
  final TeacherAttendanceMark mark;
  final String label;
  final bool caret;

  @override
  Widget build(BuildContext context) {
    final color = teacherToneColor(context, mark.tone);
    final filled =
        mark != TeacherAttendanceMark.present &&
        mark != TeacherAttendanceMark.unmarked;
    final cs = Theme.of(context).colorScheme;
    return Container(
      constraints: const BoxConstraints(minHeight: 32),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: filled ? teacherToneContainer(context, mark.tone) : null,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(
          color: filled ? Colors.transparent : cs.outlineVariant,
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (mark.symbol.isNotEmpty) ...[
            ExcludeSemantics(
              child: Text(
                mark.symbol,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: mark == TeacherAttendanceMark.unmarked
                  ? cs.onSurfaceVariant
                  : color,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (caret) ...[
            const SizedBox(width: 2),
            Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: color),
          ],
        ],
      ),
    );
  }
}

/// Tiêu đề nhóm trong màn (h4 17px) + link phải tuỳ chọn.
class TeacherSection extends StatelessWidget {
  const TeacherSection({
    super.key,
    this.title,
    this.actionLabel,
    this.onAction,
    required this.children,
    this.padding = const EdgeInsets.fromLTRB(
      AppSpacing.lg,
      AppSpacing.lg,
      AppSpacing.lg,
      0,
    ),
  });
  final String? title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final List<Widget> children;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            Row(
              children: [
                Expanded(
                  child: Text(
                    title!,
                    style: tt.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (actionLabel != null)
                  TextButton(onPressed: onAction, child: Text(actionLabel!)),
              ],
            ),
          ...teacherDivided(context, children),
        ],
      ),
    );
  }
}

/// Chèn Divider mảnh giữa các dòng phẳng.
List<Widget> teacherDivided(BuildContext context, List<Widget> rows) => [
  for (var i = 0; i < rows.length; i++) ...[
    if (i > 0)
      Divider(height: 1, color: Theme.of(context).colorScheme.outlineVariant),
    rows[i],
  ],
];

/// Đầu màn chi tiết: dòng nhỏ · tiêu đề to · trạng thái.
class TeacherDetailHeader extends StatelessWidget {
  const TeacherDetailHeader({
    super.key,
    this.overline,
    required this.title,
    this.status,
  });
  final String? overline;
  final String title;
  final Widget? status;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (overline != null && overline!.isNotEmpty)
            Text(
              overline!,
              style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          Text(
            title,
            style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
          ),
          if (status != null) ...[const SizedBox(height: 4), status!],
        ],
      ),
    );
  }
}

/// Hàng chip lọc cuộn ngang; selected = -1 nghĩa là không chọn.
class TeacherFilterChips extends StatelessWidget {
  const TeacherFilterChips({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelected,
  });
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.lg,
      AppSpacing.md,
      AppSpacing.lg,
      0,
    ),
    child: Row(
      children: [
        for (var i = 0; i < labels.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          ChoiceChip(
            label: Text(labels[i]),
            selected: i == selected,
            onSelected: (_) => onSelected(i),
          ),
        ],
      ],
    ),
  );
}

/// Cặp nhãn · giá trị một dòng (thông tin chi tiết).
class TeacherKeyValue extends StatelessWidget {
  const TeacherKeyValue(this.label, this.value, {super.key});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: tt.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

/// Hộp ghi chú duy nhất trên màn (cảnh báo / lý do từ chối).
class TeacherNote extends StatelessWidget {
  const TeacherNote({
    super.key,
    required this.text,
    this.title,
    this.tone = TeacherTone.primary,
    this.icon = Icons.info_outline_rounded,
  });
  final String text;
  final String? title;
  final TeacherTone tone;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        0,
      ),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: teacherToneContainer(context, tone),
        borderRadius: AppRadius.borderMd,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: teacherToneColor(context, tone)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null)
                  Text(
                    title!,
                    style: tt.labelLarge?.copyWith(fontWeight: FontWeight.w800),
                  ),
                Text(text, style: tt.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Số liệu chữ in đậm inline: "**14** đang xem · **32:10**".
class TeacherInlineStats extends StatelessWidget {
  const TeacherInlineStats({super.key, required this.items});

  /// (value, label) — label rỗng thì chỉ in đậm value.
  final List<(String, String)> items;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 16,
      runSpacing: 4,
      children: [
        for (final (value, label) in items)
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w900),
                ),
                if (label.isNotEmpty)
                  TextSpan(
                    text: ' $label',
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Sheet xác nhận chuẩn cho thao tác rủi ro; trả true khi bấm nút chính.
Future<bool> teacherConfirmSheet(
  BuildContext context, {
  required String title,
  String? message,
  required String confirmLabel,
  required String cancelLabel,
  bool danger = false,
  Widget? extra,
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) {
      final cs = Theme.of(context).colorScheme;
      final tt = Theme.of(context).textTheme;
      return SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w900),
              ),
              if (message != null) ...[
                const SizedBox(height: 6),
                Text(
                  message,
                  style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
              if (extra != null) ...[const SizedBox(height: 12), extra],
              const SizedBox(height: 16),
              FilledButton(
                style: danger
                    ? FilledButton.styleFrom(
                        backgroundColor: cs.error,
                        foregroundColor: cs.onError,
                      )
                    : null,
                onPressed: () => Navigator.pop(context, true),
                child: Text(confirmLabel),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(cancelLabel),
              ),
            ],
          ),
        ),
      );
    },
  );
  return result ?? false;
}

/// Ngày kiểu "T4 · 02/12" dùng ở dòng lịch.
String teacherShortDay(DateTime date) {
  final d = date.toLocal();
  final wd = d.weekday == DateTime.sunday ? 'CN' : 'T${d.weekday + 1}';
  return '$wd · ${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';
}

/// Che số tiền khi đang ẩn (nút 👁).
String teacherMaskMoney(String formatted, {required bool hidden}) =>
    hidden ? '•••••• đ' : formatted;
