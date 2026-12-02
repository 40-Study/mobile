import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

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
  Future<void> _update(Map<String, dynamic> row, bool enabled) async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.api.put(
        '/reminders/settings',
        data: {
          'event_type': row['event_type'],
          'remind_before_minutes': row['remind_before_minutes'],
          'channels': row['channels'],
          'is_enabled': enabled,
        },
      );
      if (mounted) setState(() => _revision++);
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.teacherRemindersTitle)),
      body: TeacherAsyncView<List<Map<String, dynamic>>>(
        key: ValueKey(_revision),
        load: () async =>
            teacherList(await widget.api.get('/reminders/settings')),
        builder: (context, rows) => ListView(
          padding: const EdgeInsets.only(bottom: AppSpacing.xl),
          children: [
            if (_saving) const LinearProgressIndicator(minHeight: 2),
            if (rows.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xxl),
                child: AppStateView(
                  icon: Icons.notifications_none_rounded,
                  title: l10n.teacherRemindersEmpty,
                ),
              )
            else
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
                      title: switch (row['event_type']) {
                        'class' => l10n.teacherReminderEventClass,
                        'livestream' => l10n.teacherReminderEventLivestream,
                        'assignment' => l10n.teacherReminderEventAssignment,
                        'quiz' => l10n.teacherReminderEventQuiz,
                        _ => '${row['event_type']}',
                      },
                      // Chỉ "Trước N phút"; kênh nhận giữ nguyên khi lưu
                      subtitle: l10n.teacherReminderBefore(
                        (row['remind_before_minutes'] as List?)?.join(', ') ??
                            '',
                      ),
                      trailing: Switch(
                        value: row['is_enabled'] == true,
                        onChanged: _saving
                            ? null
                            : (enabled) => _update(row, enabled),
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
