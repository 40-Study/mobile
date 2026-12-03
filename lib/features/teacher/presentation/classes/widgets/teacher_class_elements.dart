import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Avatar chữ cái đầu cỡ nhỏ cho dòng người.
class TeacherClassAvatar extends StatelessWidget {
  const TeacherClassAvatar(this.name, {super.key});
  final String name;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final parts = name.trim().split(RegExp(r'\s+'))
      ..removeWhere((p) => p.isEmpty);
    final initials = parts.isEmpty
        ? '?'
        : parts.length == 1
        ? parts.first.characters.first.toUpperCase()
        : '${parts[parts.length - 2].characters.first}${parts.last.characters.first}'
              .toUpperCase();
    return ExcludeSemantics(
      child: CircleAvatar(
        radius: 18,
        backgroundColor: cs.surfaceContainerHighest,
        foregroundColor: cs.onSurfaceVariant,
        child: Text(
          initials,
          style: Theme.of(
            context,
          ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}

/// Ngày treo bên trái dòng buổi: "02" + "Th12".
class TeacherDateLead extends StatelessWidget {
  const TeacherDateLead(this.date, {super.key});
  final DateTime? date;
  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final d = date;
    return SizedBox(
      width: 40,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            d == null ? '–' : d.day.toString().padLeft(2, '0'),
            style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w900),
          ),
          if (d != null)
            Text(
              AppLocalizations.of(
                context,
              )!.teacherClassMonthShort('${d.month}'),
              style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
            ),
        ],
      ),
    );
  }
}

/// Nút ⋯ cho dòng (vùng chạm 44px).
class TeacherRowMore extends StatelessWidget {
  const TeacherRowMore({
    super.key,
    required this.tooltip,
    required this.onPressed,
  });
  final String tooltip;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
    onPressed: onPressed,
    icon: const Icon(Icons.more_horiz_rounded),
  );
}

/// Dòng hành động "+ …" cuối danh sách.
class TeacherAddRow extends StatelessWidget {
  const TeacherAddRow({super.key, required this.label, required this.onTap});
  final String label;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Row(
          children: [
            Icon(Icons.add_rounded, color: cs.primary),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: cs.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Số điểm kiểu Việt: 8,5 (tối đa 1 chữ số thập phân).
String teacherScore(num value, [String? locale]) =>
    NumberFormat('#0.#', locale ?? 'vi').format(value);

/// Tone cho điểm TB thang 10.
TeacherTone teacherScoreTone(num? value) => value == null
    ? TeacherTone.neutral
    : value >= 8
    ? TeacherTone.success
    : value < 6.5
    ? TeacherTone.danger
    : TeacherTone.neutral;

/// Tone cho % chuyên cần: đỏ < 80, cam < 90.
TeacherTone teacherRateTone(int? rate) => rate == null
    ? TeacherTone.neutral
    : rate < 80
    ? TeacherTone.danger
    : rate < 90
    ? TeacherTone.warning
    : TeacherTone.neutral;

/// Chữ đậm có màu theo tone (điểm, %), luôn kèm số nên không chỉ dựa màu.
class TeacherToneText extends StatelessWidget {
  const TeacherToneText(this.text, {super.key, required this.tone});
  final String text;
  final TeacherTone tone;
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(context).textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w900,
      color: tone == TeacherTone.neutral
          ? Theme.of(context).colorScheme.onSurface
          : teacherToneColor(context, tone),
    ),
  );
}

String teacherClassDate(dynamic value) {
  final date = DateTime.tryParse('$value');
  return date == null
      ? '$value'
      : DateFormat('dd/MM/yyyy').format(date.toLocal());
}

String teacherClassShortDate(dynamic value) {
  final date = value is DateTime ? value : DateTime.tryParse('$value');
  return date == null ? '' : DateFormat('dd/MM').format(date.toLocal());
}

/// Snackbar lỗi chuẩn cho thao tác trong nhóm Lớp.
void teacherClassSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}
