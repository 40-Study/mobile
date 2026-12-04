import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Loại nhắc lịch BE hỗ trợ (check constraint event_type).
const teacherReminderEventTypes = ['class', 'livestream', 'assignment', 'quiz'];

/// Loại bộ gửi nhắc thật sự đọc cài đặt (LessonReminderService, 04/12).
const teacherReminderSentTypes = ['class', 'livestream'];

/// Mốc gợi ý trong sheet (phút); BE nhận 1..1440.
const teacherReminderPresetMinutes = [10, 15, 30, 60, 1440];

const _minOffset = 1;
const _maxOffset = 1440;

// Mặc định như BE GetReminderSettings: bật, trước 15 phút, in_app
Map<String, dynamic> _defaultRow(String type) => {
  'event_type': type,
  'remind_before_minutes': const [15],
  'channels': const ['in_app'],
  'is_enabled': true,
};

List<int> _minutesOf(Map<String, dynamic> row) {
  final raw = row['remind_before_minutes'];
  if (raw is! List) return const [];
  return raw
      .map((e) => e is num ? e.toInt() : int.tryParse('$e'))
      .whereType<int>()
      .toList();
}

/// Mốc hợp lệ theo BE (1..1440, bỏ trùng, tăng dần); rỗng thì BE nhắc 15 phút.
List<int> teacherReminderValidMinutes(Map<String, dynamic> row) {
  final valid = {
    for (final m in _minutesOf(row))
      if (m >= _minOffset && m <= _maxOffset) m,
  }.toList()..sort();
  return valid.isEmpty ? const [15] : valid;
}

/// Nhắc lịch: bật/tắt + chọn mốc cho class/livestream, lưu ngay qua
/// PUT /reminders/settings; assignment/quiz BE chưa gửi nên chỉ ghi chú.
class TeacherRemindersScreen extends StatefulWidget {
  const TeacherRemindersScreen({super.key, required this.api});
  final TeacherApi api;

  @override
  State<TeacherRemindersScreen> createState() => _TeacherRemindersScreenState();
}

class _TeacherRemindersScreenState extends State<TeacherRemindersScreen> {
  // Dòng đã sửa trên máy, đè lên dữ liệu tải về (optimistic)
  final Map<String, Map<String, dynamic>> _local = {};

  Future<Map<String, Map<String, dynamic>>> _load() async {
    final saved = teacherList(await widget.api.get('/reminders/settings'));
    final byType = {for (final r in saved) '${r['event_type']}': r};
    return {
      for (final type in teacherReminderEventTypes)
        type: byType[type] ?? _defaultRow(type),
    };
  }

  Future<void> _save(
    Map<String, dynamic> current, {
    bool? enabled,
    List<int>? minutes,
  }) async {
    final type = '${current['event_type']}';
    final channels =
        current['channels'] is List && (current['channels'] as List).isNotEmpty
        ? List<String>.from((current['channels'] as List).map((e) => '$e'))
        : const ['in_app'];
    final next = <String, dynamic>{
      ...current,
      'remind_before_minutes': minutes ?? teacherReminderValidMinutes(current),
      'channels': channels,
      'is_enabled': enabled ?? current['is_enabled'] != false,
    };
    final hadLocal = _local.containsKey(type);
    final previous = _local[type];
    setState(() => _local[type] = next);
    try {
      await widget.api.put(
        '/reminders/settings',
        data: {
          'event_type': type,
          'remind_before_minutes': next['remind_before_minutes'],
          'channels': channels,
          'is_enabled': next['is_enabled'],
        },
      );
    } catch (_) {
      if (!mounted) return;
      // Chỉ trả về khi chưa có lần đổi mới hơn đè lên
      if (identical(_local[type], next)) {
        setState(() {
          if (hadLocal) {
            _local[type] = previous!;
          } else {
            _local.remove(type);
          }
        });
      }
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.teacherReminderSaveFailed)));
    }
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
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.teacherRemindersTitle)),
      body: TeacherAsyncView<Map<String, Map<String, dynamic>>>(
        load: _load,
        builder: (context, loaded) {
          Map<String, dynamic> rowOf(String type) =>
              _local[type] ?? loaded[type]!;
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
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.sm,
                        ),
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
        },
      ),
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
