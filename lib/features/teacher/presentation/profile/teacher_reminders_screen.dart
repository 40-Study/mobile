import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Loại nhắc lịch BE hỗ trợ (check constraint event_type).
const teacherReminderEventTypes = ['class', 'livestream', 'assignment', 'quiz'];

/// Mốc nhắc cố định của BE (LessonReminderService.Sweep nhắc T−15).
const teacherReminderFixedMinutes = 15;

// Mặc định như BE GetReminderSettings: bật, trước 15 phút, in_app
Map<String, dynamic> _defaultRow(String type) => {
  'event_type': type,
  'remind_before_minutes': const [15],
  'channels': const ['in_app'],
  'is_enabled': true,
};

/// Chỉ xem: BE (LessonReminderService.Sweep) chưa đọc reminder_settings, luôn
/// nhắc trước 15 phút qua in_app → ẩn phần chỉnh để tránh hiểu nhầm.
class TeacherRemindersScreen extends StatelessWidget {
  const TeacherRemindersScreen({super.key, required this.api});
  final TeacherApi api;

  Future<List<Map<String, dynamic>>> _load() async {
    final saved = teacherList(await api.get('/reminders/settings'));
    final byType = {for (final r in saved) '${r['event_type']}': r};
    return [
      for (final type in teacherReminderEventTypes)
        byType[type] ?? _defaultRow(type),
      // Giữ loại lạ BE trả về (nếu có)
      for (final r in saved)
        if (!teacherReminderEventTypes.contains('${r['event_type']}')) r,
    ];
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
        load: _load,
        builder: (context, rows) => ListView(
          padding: const EdgeInsets.only(bottom: AppSpacing.xl),
          children: [
            TeacherNote(
              key: const Key('teacher_reminders_system_note'),
              text: l10n.teacherRemindersSystemNote,
              tone: TeacherTone.neutral,
              icon: Icons.info_outline_rounded,
            ),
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
                    // Hiện mốc BE thật sự gửi, không hiện giá trị đã lưu
                    // (Sweep bỏ qua) để khỏi hiểu nhầm
                    subtitle: l10n.teacherReminderBefore(
                      '$teacherReminderFixedMinutes',
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
