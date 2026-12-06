import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/teacher/bloc/account/teacher_reminders_cubit.dart';
import 'package:study/features/teacher/data/account_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_load_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/repository/teacher_account_repository.dart';
import 'package:study/features/teacher/repository/teacher_account_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Loại bộ gửi nhắc thật sự đọc cài đặt (LessonReminderService, 04/12).
const teacherReminderSentTypes = ['class', 'livestream'];

/// Mốc gợi ý trong sheet (phút); BE nhận 1..1440.
const teacherReminderPresetMinutes = [10, 15, 30, 60, 1440];

/// Nhắc lịch: bật/tắt + chọn mốc cho class/livestream, lưu ngay qua
/// PUT /reminders/settings; assignment/quiz BE chưa gửi nên chỉ ghi chú.
class TeacherRemindersScreen extends StatefulWidget {
  const TeacherRemindersScreen({super.key, required this.api});
  final TeacherApi api;

  @override
  State<TeacherRemindersScreen> createState() => _TeacherRemindersScreenState();
}

class _TeacherRemindersScreenState extends State<TeacherRemindersScreen> {
  late final TeacherRemindersCubit _cubit = TeacherRemindersCubit(
    account: teacherRepo<TeacherAccountRepository>(
      widget.api,
      TeacherAccountRepositoryImpl.new,
    ),
  )..load();

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _save(
    Map<String, dynamic> current, {
    bool? enabled,
    List<int>? minutes,
  }) async {
    final ok = await _cubit.save(current, enabled: enabled, minutes: minutes);
    if (ok || !mounted) return;
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.teacherReminderSaveFailed)));
  }

  Future<void> _pickMinutes(Map<String, dynamic> row) async {
    final l10n = AppLocalizations.of(context)!;
    final type = '${row['event_type']}';
    final picked = await showModalBottomSheet<List<int>>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _ReminderMinutesSheet(
        title: type == 'livestream'
            ? l10n.teacherReminderSheetLivestream
            : l10n.teacherReminderSheetClass,
        initial: teacherReminderValidMinutes(row),
      ),
    );
    if (picked == null || !mounted) return;
    await _save(row, minutes: picked);
  }

  String _title(AppLocalizations l10n, String type) => switch (type) {
    'class' => l10n.teacherReminderEventClass,
    'livestream' => l10n.teacherReminderEventLivestream,
    'assignment' => l10n.teacherReminderEventAssignment,
    'quiz' => l10n.teacherReminderEventQuiz,
    _ => type,
  };

  IconData _icon(String type) => switch (type) {
    'class' => Icons.calendar_month_outlined,
    'livestream' => Icons.videocam_outlined,
    'assignment' => Icons.description_outlined,
    _ => Icons.fact_check_outlined,
  };

  Widget _badge(BuildContext context, String type, {required bool active}) {
    final cs = Theme.of(context).colorScheme;
    return AppIconBadge(
      _icon(type),
      color: active ? null : cs.onSurfaceVariant,
      background: active ? null : cs.surfaceContainerHighest,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.teacherRemindersTitle)),
      body: BlocBuilder<TeacherRemindersCubit, TeacherRemindersState>(
        bloc: _cubit,
        builder: (context, state) => TeacherLoadView<TeacherReminderRows>(
          state: state.load,
          onRetry: _cubit.load,
          builder: (context, _) =>
              _list(context, l10n, (type) => state.rowOf(type)!),
        ),
      ),
    );
  }

  Widget _list(
    BuildContext context,
    AppLocalizations l10n,
    Map<String, dynamic> Function(String type) rowOf,
  ) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      children: [
        TeacherSection(
          title: l10n.teacherReminderGroupBeforeStart,
          children: [
            for (final type in teacherReminderSentTypes)
              Builder(
                builder: (context) {
                  final row = rowOf(type);
                  final on = row['is_enabled'] != false;
                  return AppListRow(
                    key: Key('teacher_reminder_$type'),
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm,
                    ),
                    leading: _badge(context, type, active: on),
                    title: _title(l10n, type),
                    subtitle: on
                        ? teacherReminderOffsetsLabel(
                            l10n,
                            teacherReminderValidMinutes(row),
                          )
                        : l10n.teacherReminderOff,
                    onTap: on ? () => _pickMinutes(row) : null,
                    trailing: Switch(
                      key: Key('teacher_reminder_switch_$type'),
                      value: on,
                      onChanged: (value) => _save(row, enabled: value),
                    ),
                  );
                },
              ),
          ],
        ),
        TeacherSection(
          title: l10n.teacherReminderGroupNotSent,
          children: [
            for (final type in teacherReminderEventTypes)
              if (!teacherReminderSentTypes.contains(type))
                AppListRow(
                  key: Key('teacher_reminder_$type'),
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  leading: _badge(context, type, active: false),
                  title: _title(l10n, type),
                  subtitle: l10n.teacherReminderNotSentHint,
                ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            0,
          ),
          child: Text(
            l10n.teacherReminderFooter,
            key: const Key('teacher_reminders_footer'),
            style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}

/// "15 phút" / "1 giờ" / "1 ngày".
String teacherReminderOffset(AppLocalizations l10n, int minutes) {
  if (minutes % 1440 == 0) {
    return l10n.teacherReminderOffsetDays(minutes ~/ 1440);
  }
  if (minutes % 60 == 0) {
    return l10n.teacherReminderOffsetHours(minutes ~/ 60);
  }
  return l10n.teacherReminderOffsetMinutes(minutes);
}

/// "Trước 15 phút, 1 ngày".
String teacherReminderOffsetsLabel(AppLocalizations l10n, List<int> minutes) =>
    l10n.teacherReminderBeforeList(
      minutes.map((m) => teacherReminderOffset(l10n, m)).join(', '),
    );

/// Sheet chọn nhiều mốc; bắt buộc ≥1, giữ cả mốc đã lưu ngoài danh sách gợi ý.
class _ReminderMinutesSheet extends StatefulWidget {
  const _ReminderMinutesSheet({required this.title, required this.initial});
  final String title;
  final List<int> initial;

  @override
  State<_ReminderMinutesSheet> createState() => _ReminderMinutesSheetState();
}

class _ReminderMinutesSheetState extends State<_ReminderMinutesSheet> {
  late final Set<int> _selected = {...widget.initial};
  late final List<int> _options = ({
    ...teacherReminderPresetMinutes,
    ...widget.initial,
  }.toList()..sort());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.title,
              style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.teacherReminderSheetHint,
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.sm),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final m in _options)
                    CheckboxListTile(
                      key: Key('teacher_reminder_option_$m'),
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      value: _selected.contains(m),
                      title: Text(teacherReminderOffsetsLabel(l10n, [m])),
                      onChanged: (v) => setState(
                        () =>
                            v == true ? _selected.add(m) : _selected.remove(m),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              key: const Key('teacher_reminder_save'),
              onPressed: _selected.isEmpty
                  ? null
                  : () => Navigator.pop(context, _selected.toList()..sort()),
              child: Text(l10n.teacherReminderSave),
            ),
          ],
        ),
      ),
    );
  }
}
