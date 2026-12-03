import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/parent/bloc/payment/parent_open_classes_cubit.dart';
import 'package:study/features/parent/data/models/parent_open_class.dart';
import 'package:study/features/parent/presentation/payment/checkout/parent_checkout_messages.dart';
import 'package:study/features/parent/presentation/schedule/widgets/parent_weekday_names.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Sheet chọn lớp cho con (bản phụ huynh): mỗi lớp một dòng chọn tròn,
/// lớp hết chỗ mờ và không chọn được. Trả lớp đã chọn hoặc null.
Future<ParentOpenClass?> showParentClassPicker(
  BuildContext context, {
  required ParentPaymentRepository repository,
  required String courseId,
  required String courseTitle,
  String? selectedId,
}) => showModalBottomSheet<ParentOpenClass>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => BlocProvider(
    create: (_) => ParentOpenClassesCubit(repository, courseId)..load(),
    child: _ClassPickerSheet(courseTitle: courseTitle, selectedId: selectedId),
  ),
);

class _ClassPickerSheet extends StatefulWidget {
  const _ClassPickerSheet({required this.courseTitle, this.selectedId});

  final String courseTitle;
  final String? selectedId;

  @override
  State<_ClassPickerSheet> createState() => _ClassPickerSheetState();
}

class _ClassPickerSheetState extends State<_ClassPickerSheet> {
  late String? _selected = widget.selectedId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        child: BlocBuilder<ParentOpenClassesCubit, ParentOpenClassesState>(
          builder: (context, state) {
            final classes = state.classes;
            final picked = classes.where((c) => c.id == _selected).firstOrNull;
            final body = switch (state.status) {
              ParentOpenClassesStatus.loading => const Padding(
                padding: EdgeInsets.all(AppSpacing.xl),
                child: Center(child: CircularProgressIndicator()),
              ),
              ParentOpenClassesStatus.failure => AppStateView(
                icon: Icons.error_outline_rounded,
                isError: true,
                title: parentCheckoutFailureText(l10n, state.failure!),
                actionLabel: l10n.tryAgainButton,
                onAction: context.read<ParentOpenClassesCubit>().load,
              ),
              ParentOpenClassesStatus.success when classes.isEmpty =>
                AppStateView(
                  key: const Key('parent_class_picker_empty'),
                  icon: Icons.groups_outlined,
                  title: l10n.parentBuyNoOpenClass,
                  message: l10n.parentBuyNoOpenClassHint,
                ),
              ParentOpenClassesStatus.success => Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: classes.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, i) => _ClassRow(
                    openClass: classes[i],
                    selected: classes[i].id == _selected,
                    onTap: () => setState(() => _selected = classes[i].id),
                  ),
                ),
              ),
            };
            return Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.parentBuyPickClassTitle,
                      style: tt.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  Text(
                    widget.courseTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                  AppSpacing.vGap8,
                  body,
                  AppSpacing.vGap12,
                  if (state.status == ParentOpenClassesStatus.success &&
                      classes.isNotEmpty)
                    AppButton(
                      key: const Key('parent_class_picker_confirm'),
                      label: l10n.parentBuyPickClassConfirm,
                      onPressed: picked == null || picked.isFull
                          ? null
                          : () => Navigator.pop(context, picked),
                    )
                  else
                    AppButton(
                      label: l10n.parentBuyClose,
                      variant: AppButtonVariant.secondary,
                      onPressed: () => Navigator.pop(context),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ClassRow extends StatelessWidget {
  const _ClassRow({
    required this.openClass,
    required this.selected,
    required this.onTap,
  });

  final ParentOpenClass openClass;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final c = openClass;
    final days = c.schedules
        .map((s) => parentWeekdayShort(l10n, s.weekday))
        .toSet()
        .join(', ');
    final first = c.schedules.firstOrNull;
    final schedule = [
      if (first != null) '$days · ${first.startTime}–${first.endTime}',
      if (c.startDate != null)
        l10n.parentBuyClassFrom(DateFormat('dd/MM').format(c.startDate!)),
    ].join(' · ');
    final seats = c.seatsLeft;
    final (seatText, seatColor) = c.isFull
        ? (l10n.parentBuyClassFull, cs.onSurfaceVariant)
        : seats == null
        ? (null, cs.onSurfaceVariant)
        : (
            l10n.parentBuyClassSeats(seats),
            seats <= 3 ? context.tokens.warningText : context.tokens.success,
          );
    final content = Opacity(
      opacity: c.isFull ? 0.5 : 1,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: selected ? cs.primary : cs.onSurfaceVariant,
            ),
            AppSpacing.hGap12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    c.name.isEmpty ? l10n.parentClassDefaultName : c.name,
                    style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  if (schedule.isNotEmpty)
                    Text(
                      schedule,
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  if (c.teacherNames.isNotEmpty)
                    Text(
                      c.teacherNames.join(', '),
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                ],
              ),
            ),
            if (seatText != null) ...[
              AppSpacing.hGap8,
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width * 0.28,
                ),
                child: Text(
                  seatText,
                  textAlign: TextAlign.end,
                  style: tt.labelSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: seatColor,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
    return MergeSemantics(
      child: Semantics(
        selected: selected,
        enabled: !c.isFull,
        button: true,
        child: InkWell(
          key: Key('parent_class_option_${c.id}'),
          onTap: c.isFull ? null : onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: content,
          ),
        ),
      ),
    );
  }
}
