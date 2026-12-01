import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';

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
          padding: const EdgeInsets.all(16),
          children: [
            if (rows.isEmpty) Text(l10n.teacherRemindersEmpty),
            for (final row in rows)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(switch (row['event_type']) {
                  'class' => l10n.teacherReminderEventClass,
                  'livestream' => l10n.teacherReminderEventLivestream,
                  'assignment' => l10n.teacherReminderEventAssignment,
                  'quiz' => l10n.teacherReminderEventQuiz,
                  _ => '${row['event_type']}',
                }),
                subtitle: Text(
                  '${l10n.teacherReminderBefore((row['remind_before_minutes'] as List?)?.join(', ') ?? '')}\n'
                  '${(row['channels'] as List?)?.join(', ') ?? ''}',
                ),
                value: row['is_enabled'] == true,
                onChanged: _saving ? null : (enabled) => _update(row, enabled),
              ),
            if (_saving) const LinearProgressIndicator(),
            if (_error != null)
              Text(
                teacherErrorMessage(
                  _error!,
                  l10n: AppLocalizations.of(context),
                ),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      ),
    );
  }
}
