import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_fetch_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/repository/teacher_contest_repository.dart';
import 'package:study/features/teacher/repository/teacher_contest_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/app_list_row.dart';

class TeacherContestResultScreen extends StatelessWidget {
  const TeacherContestResultScreen({
    super.key,
    this.api,
    required this.contestId,
    this.title = '',
  });
  final TeacherApi? api;
  final String contestId;
  final String title;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final repo = teacherRepo<TeacherContestRepository>(
      api,
      TeacherContestRepositoryImpl.new,
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.teacherCourseResults)),
      body: TeacherFetchView<Map<String, dynamic>>(
        fetch: () => repo.leaderboard(contestId),
        builder: (context, raw) {
          final items = teacherList(raw['rows']);
          final scores = items
              .map((e) => double.tryParse('${e['score']}') ?? 0)
              .toList();
          final average = scores.isEmpty
              ? 0.0
              : scores.reduce((a, b) => a + b) / scores.length;
          final highest = scores.fold<double>(0, (a, b) => a > b ? a : b);
          return ListView(
            padding: AppSpacing.paddingScreenAll,
            children: [
              if (title.isNotEmpty)
                Text(title, style: Theme.of(context).textTheme.titleLarge),
              AppSpacing.vGap16,
              TeacherInlineStats(
                items: [
                  ('${items.length}', l10n.teacherCourseParticipants),
                  (average.toStringAsFixed(1), l10n.teacherCourseAverage),
                  (highest.toStringAsFixed(1), l10n.teacherCourseHighest),
                ],
              ),
              AppSpacing.vGap16,
              if (items.isEmpty) ...[
                Text(l10n.teacherCourseResultsEmpty),
                Text(l10n.teacherCourseResultsHint),
              ],
              ...teacherDivided(context, [
                for (final item in items)
                  AppListRow(
                    leading: SizedBox(
                      width: 32,
                      child: Text(
                        '${item['rank'] ?? ''}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    title: '${item['user_name'] ?? ''}',
                    subtitle:
                        '${item['score']}/${item['total_points']} · ${Duration(seconds: int.tryParse('${item['time_spent_seconds']}') ?? 0).toString().split('.').first}',
                    trailing: Text('${item['score']}'),
                  ),
              ]),
            ],
          );
        },
      ),
    );
  }
}
