import 'package:intl/intl.dart';
import 'package:study/l10n/app_localizations.dart';

String teacherAssignmentDeadline(AppLocalizations l10n, dynamic value) {
  final date = DateTime.tryParse('$value');
  return date == null
      ? l10n.teacherAssignmentNoDeadline
      : l10n.teacherAssignmentDeadline(
          DateFormat('dd/MM/yyyy · HH:mm').format(date.toLocal()),
        );
}

String teacherAssignmentDifficulty(AppLocalizations l10n, dynamic value) =>
    switch (value) {
      'easy' => l10n.teacherDifficultyEasy,
      'medium' => l10n.teacherDifficultyMedium,
      'hard' => l10n.teacherDifficultyHard,
      _ => '$value',
    };
