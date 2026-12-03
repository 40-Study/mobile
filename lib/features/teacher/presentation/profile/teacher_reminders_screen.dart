import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Loại nhắc lịch BE hỗ trợ (check constraint event_type).
const teacherReminderEventTypes = ['class', 'livestream', 'assignment', 'quiz'];

/// Mốc "nhắc trước N phút" cho người dùng chọn.
const teacherReminderMinuteOptions = [10, 15, 30, 60];

// GET chỉ trả dòng đã lưu → loại chưa có dùng mặc định (tắt), PUT sẽ upsert
Map<String, dynamic> _defaultRow(String type) => {
  'event_type': type,
  'remind_before_minutes': const [30],
  'channels': const ['push'],
  'is_enabled': false,
};

class TeacherRemindersScreen extends StatefulWidget {
  const TeacherRemindersScreen({super.key, required this.api});
  final TeacherApi api;
  @override
  State<TeacherRemindersScreen> createState() => _TeacherRemindersScreenState();
}

class _TeacherRemindersScreenState extends State<TeacherRemindersScreen> {
  int _revision = 0;
  bool _saving = false;
  Object? _error;

  Future<List<Map<String, dynamic>>> _load() async {
    final saved = teacherList(await widget.api.get('/reminders/settings'));
    final byType = {for (final r in saved) '${r['event_type']}': r};
    return [
      for (final type in teacherReminderEventTypes)
        byType[type] ?? _defaultRow(type),
      // Giữ loại lạ BE trả về (nếu có)
      for (final r in saved)
        if (!teacherReminderEventTypes.contains('${r['event_type']}')) r,
    ];
  }

  Future<void> _update(
    Map<String, dynamic> row, {
    bool? enabled,
    List<int>? minutes,
  }) async {
    setState(() {
      _saving = true;
      _error = null;
    });
    final channels = (row['channels'] as List?) ?? const [];
    try {
      await widget.api.put(
        '/reminders/settings',
        data: {
          'event_type': row['event_type'],
          'remind_before_minutes': minutes ?? row['remind_before_minutes'],
          // BE bắt buộc channels; dòng cũ rỗng thì mặc định push
          'channels': channels.isEmpty ? const ['push'] : channels,
          'is_enabled': enabled ?? row['is_enabled'] == true,
        },
      );
      if (mounted) setState(() => _revision++);
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickMinutes(Map<String, dynamic> row) async {
    final l10n = AppLocalizations.of(context)!;
    final current = (row['remind_before_minutes'] as List?)?.firstOrNull;
    final picked = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: Text(
                l10n.teacherReminderPickBefore,
                style: Theme.of(sheet).textTheme.titleMedium,
              ),
            ),
            for (final m in teacherReminderMinuteOptions)
              ListTile(
                key: Key('teacher_reminder_minutes_$m'),
                minTileHeight: 48,
                selected: current is num && current.toInt() == m,
                title: Text(l10n.teacherReminderBefore('$m')),
                trailing: current is num && current.toInt() == m
                    ? const Icon(Icons.check_rounded)
                    : null,
                onTap: () => Navigator.pop(sheet, m),
              ),
          ],
        ),
      ),
    );
    if (picked == null || !mounted) return;
    await _update(row, minutes: [picked]);
  }

  String _title(AppLocalizations l10n, Object? type) => switch (type) {
    'class' => l10n.teacherReminderEventClass,
    'livestream' => l10n.teacherReminderEventLivestream,
    'assignment' => l10n.teacherReminderEventAssignment,
    'quiz' => l10n.teacherReminderEventQuiz,
    _ => '$type',
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.teacherRemindersTitle)),
      body: TeacherAsyncView<List<Map<String, dynamic>>>(
        key: ValueKey(_revision),
        load: _load,
        builder: (context, rows) => ListView(
          padding: const EdgeInsets.only(bottom: AppSpacing.xl),
          children: [
            if (_saving) const LinearProgressIndicator(minHeight: 2),
            TeacherSection(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                0,
              ),
              children: [
                for (final row in rows)
                  AppListRow(
                    key: Key('teacher_reminder_${row['event_type']}'),
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm,
                    ),
                    title: _title(l10n, row['event_type']),
                    // Chạm dòng để đổi "Trước N phút"; kênh nhận giữ nguyên
                    subtitle: l10n.teacherReminderBefore(
                      (row['remind_before_minutes'] as List?)?.join(', ') ?? '',
                    ),
                    onTap: _saving ? null : () => _pickMinutes(row),
                    trailing: Switch.adaptive(
                      value: row['is_enabled'] == true,
                      onChanged: _saving
                          ? null
                          : (enabled) => _update(row, enabled: enabled),
                    ),
                  ),
              ],
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  0,
                ),
                child: Text(
                  teacherErrorMessage(_error!, l10n: l10n),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
