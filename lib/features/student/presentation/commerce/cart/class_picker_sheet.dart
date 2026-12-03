import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/bloc/commerce/class_picker_cubit.dart';
import 'package:study/features/student/data/commerce/commerce_models.dart';
import 'package:study/features/student/data/commerce/commerce_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Mở sheet chọn lớp đang mở; trả lớp đã chọn hoặc null khi đóng.
Future<OpenClass?> showClassPickerSheet(
  BuildContext context, {
  required String courseId,
  required String courseTitle,
  required String actionLabel,
  String? initialClassId,
}) => showModalBottomSheet<OpenClass>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (_) => BlocProvider(
    create: (_) => ClassPickerCubit(
      diContainer<CommerceRepository>(),
      courseId,
      initialClassId: initialClassId,
    )..load(),
    child: ClassPickerSheet(courseTitle: courseTitle, actionLabel: actionLabel),
  ),
);

class ClassPickerSheet extends StatelessWidget {
  const ClassPickerSheet({
    super.key,
    required this.courseTitle,
    required this.actionLabel,
  });

  final String courseTitle;
  final String actionLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return BlocBuilder<ClassPickerCubit, ClassPickerState>(
      builder: (context, state) {
        final open = state.classes.where((c) => c.selectable).length;
        final empty = state.status == ClassPickerStatus.success && open == 0;
        final body = switch (state.status) {
          ClassPickerStatus.loading => const Padding(
            padding: EdgeInsets.all(AppSpacing.xl),
            child: Center(child: CircularProgressIndicator()),
          ),
          ClassPickerStatus.failure => AppStateView(
            icon: Icons.cloud_off_rounded,
            title: l10n.studentClassPickerLoadError,
            isError: true,
            actionLabel: l10n.tryAgainButton,
            onAction: context.read<ClassPickerCubit>().load,
          ),
          ClassPickerStatus.success when empty => AppStateView(
            icon: Icons.groups_outlined,
            title: l10n.studentClassPickerEmptyTitle,
            message: l10n.studentClassPickerEmptyBody,
          ),
          ClassPickerStatus.success => Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: state.classes.length,
              separatorBuilder: (_, _) => const Divider(
                height: 1,
                indent: AppSpacing.lg,
                endIndent: AppSpacing.lg,
              ),
              itemBuilder: (context, i) => _ClassRow(
                item: state.classes[i],
                selected: state.classes[i].id == state.selectedId,
                onTap: () => context.read<ClassPickerCubit>().select(
                  state.classes[i].id,
                ),
              ),
            ),
          ),
        };
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.studentClassPickerTitle, style: tt.titleLarge),
                  Text(
                    state.status == ClassPickerStatus.success && !empty
                        ? l10n.studentClassPickerSubtitle(courseTitle, open)
                        : courseTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            body,
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: empty || state.status == ClassPickerStatus.failure
                    ? AppButton(
                        label: l10n.close,
                        variant: AppButtonVariant.secondary,
                        onPressed: () => Navigator.pop(context),
                      )
                    : AppButton(
                        key: const Key('class_picker_confirm'),
                        label: actionLabel,
                        onPressed: state.selected == null
                            ? null
                            : () => Navigator.pop(context, state.selected),
                      ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ClassRow extends StatelessWidget {
  const _ClassRow({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final OpenClass item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final tokens = context.tokens;
    final enabled = item.selectable;
    final seats = item.seatsLeft;
    final (String seatText, Color seatColor) = item.isMember
        ? (l10n.studentClassPickerJoined, cs.onSurfaceVariant)
        : item.isFull || (seats != null && seats <= 0)
        ? (l10n.studentClassPickerFull, cs.onSurfaceVariant)
        : seats == null
        ? (l10n.studentClassPickerOpen, tokens.success)
        : (
            l10n.studentClassPickerSeats(seats),
            seats <= 3 ? tokens.streak : tokens.success,
          );
    final schedule = classScheduleText(context, item);
    final teachers = item.teachers.join(', ');
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      enabled: enabled,
      child: InkWell(
        onTap: enabled ? onTap : null,
        child: Opacity(
          opacity: enabled ? 1 : 0.5,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              child: Row(
                children: [
                  ExcludeSemantics(
                    child: Icon(
                      selected
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_unchecked_rounded,
                      color: selected ? cs.primary : cs.onSurfaceVariant,
                    ),
                  ),
                  AppSpacing.hGap12,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.name, style: tt.titleSmall),
                        if (schedule.isNotEmpty)
                          Text(
                            schedule,
                            style: tt.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        if (teachers.isNotEmpty)
                          Text(
                            teachers,
                            style: tt.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  AppSpacing.hGap8,
                  Text(
                    seatText,
                    style: tt.labelMedium?.copyWith(
                      color: seatColor,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "T3, T5 · 19:00–20:30 · từ 09/12"
String classScheduleText(BuildContext context, OpenClass item) {
  final l10n = AppLocalizations.of(context)!;
  final locale = l10n.localeName;
  // 07/01/2024 là Chủ nhật → cộng dayOfWeek ra đúng thứ
  String day(int d) =>
      DateFormat.E(locale).format(DateTime(2024, 1, 7 + d.clamp(0, 6)));
  final parts = <String>[];
  final schedules = [...item.schedules]
    ..sort((a, b) => ((a.dayOfWeek + 6) % 7).compareTo((b.dayOfWeek + 6) % 7));
  if (schedules.isNotEmpty) {
    parts.add(schedules.map((s) => day(s.dayOfWeek)).toSet().join(', '));
    final times = schedules.map((s) => '${s.startTime}–${s.endTime}').toSet();
    if (times.length == 1) parts.add(times.first);
  }
  final start = item.startDate;
  if (start != null) {
    parts.add(
      l10n.studentClassPickerFrom(DateFormat('dd/MM', locale).format(start)),
    );
  }
  return parts.join(' · ');
}
