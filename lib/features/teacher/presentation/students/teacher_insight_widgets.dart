import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/teacher/bloc/students/teacher_student_insight_cubit.dart'
    show teacherAlertNotOpenCode;
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_student_insights_api.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_conversation_screen.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_elements.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/repository/teacher_messaging_repository.dart';
import 'package:study/features/teacher/repository/teacher_messaging_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

String teacherSignalLabel(AppLocalizations l10n, String signal) =>
    switch (signal) {
      'absent_streak' => l10n.teacherInsightSignalAbsent,
      'missed_assignments' => l10n.teacherInsightSignalMissed,
      'score_drop' => l10n.teacherInsightSignalScoreDrop,
      'inactive' => l10n.teacherInsightSignalInactive,
      'ai_needs_attention' => l10n.teacherInsightSignalAi,
      'no_parent' => l10n.teacherInsightSignalNoParent,
      _ => signal,
    };

TeacherTone teacherLevelTone(String level) => switch (level) {
  'high' => TeacherTone.danger,
  'medium' => TeacherTone.warning,
  _ => TeacherTone.success,
};

String teacherLevelLabel(AppLocalizations l10n, String level) =>
    switch (level) {
      'high' => l10n.teacherInsightLevelHigh,
      'medium' => l10n.teacherInsightLevelMedium,
      _ => l10n.teacherInsightLevelNone,
    };

/// 62.5 → "63%"; null → "—".
String teacherPercent(double? value) =>
    value == null ? '—' : '${value.round()}%';

/// Điểm TB BE thang 100 → hiển thị thang 10 như sổ điểm.
String teacherScore10(double? value) =>
    value == null ? '—' : teacherScore(value / 10);

String teacherInsightDay(DateTime? value) =>
    value == null ? '' : DateFormat('dd/MM').format(value);

/// Lỗi riêng của theo dõi học viên, còn lại theo [teacherFailureMessage].
String teacherInsightFailureText(Failure failure, AppLocalizations l10n) {
  if (failure is ServerFailure && failure.code == teacherAlertNotOpenCode) {
    return l10n.teacherInsightAlertClosed;
  }
  final invalid = teacherInvalidThresholdOf(failure);
  if (invalid != null) {
    return l10n.teacherThresholdInvalid(invalid.$2, invalid.$3);
  }
  return teacherFailureMessage(failure, l10n: l10n);
}

void teacherInsightSnack(BuildContext context, String text) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));

/// Mở hội thoại 1-1 qua POST /conversations/direct (luồng nhắn tin sẵn có).
Future<void> teacherOpenDirectChat(
  BuildContext context,
  TeacherApi api, {
  required String userId,
  required String title,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final repo = teacherRepo<TeacherMessagingRepository>(
    api,
    TeacherMessagingRepositoryImpl.new,
  );
  final result = await repo.directConversation(userId);
  if (!context.mounted) return;
  await result.when(
    success: (conversationId) => teacherPush<void>(
      context,
      TeacherConversationScreen(
        api: api,
        conversationId: conversationId,
        title: title,
      ),
    ),
    failure: (failure) async => teacherInsightSnack(
      context,
      teacherFailureMessage(failure, l10n: l10n),
    ),
  );
}

/// Nhãn tín hiệu nhỏ (chữ + nền nhạt, không chỉ dựa vào màu).
class TeacherSignalTag extends StatelessWidget {
  const TeacherSignalTag(this.label, {super.key, required this.tone});
  final String label;
  final TeacherTone tone;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: teacherToneContainer(context, tone),
      borderRadius: BorderRadius.circular(AppRadius.full),
    ),
    child: Text(
      label,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: teacherToneColor(context, tone),
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
