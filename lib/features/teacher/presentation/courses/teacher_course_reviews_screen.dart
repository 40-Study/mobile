import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/course_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/app_list_row.dart';

class TeacherCourseReviewsScreen extends StatefulWidget {
  const TeacherCourseReviewsScreen({
    super.key,
    this.api,
    required this.courseId,
  });
  final TeacherApi? api;
  final String courseId;
  @override
  State<TeacherCourseReviewsScreen> createState() =>
      _TeacherCourseReviewsScreenState();
}

class _TeacherCourseReviewsScreenState
    extends State<TeacherCourseReviewsScreen> {
  late final api = widget.api ?? TeacherApi();
  int filter = 0;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.teacherCourseReviews)),
      body: TeacherAsyncView<dynamic>(
        load: () => teacherCoursePages(
          api,
          '/courses/${widget.courseId}/reviews',
          keys: const ['data'],
        ),
        builder: (context, raw) {
          final data = teacherMap(raw);
          final all = teacherList(data['rows']);
          final total = int.tryParse('${data['total']}') ?? all.length;
          final average = double.tryParse('${data['average_rating']}') ?? 0;
          final counts = data['rating_counts'] is Map
              ? Map<String, dynamic>.from(data['rating_counts'] as Map)
              : <String, dynamic>{};
          final items = all.where((e) {
            final stars = int.tryParse('${e['rating']}') ?? 0;
            return filter == 0 ||
                (filter == 3 ? stars <= 3 : stars == 6 - filter);
          }).toList();
          return ListView(
            children: [
              Padding(
                padding: AppSpacing.paddingScreenAll,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      average.toStringAsFixed(1),
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                    Text('$total ${l10n.teacherCourseReviewCount}'),
                    AppSpacing.vGap16,
                    for (var stars = 5; stars >= 1; stars--)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.xs,
                        ),
                        child: Row(
                          children: [
                            SizedBox(width: 32, child: Text('$stars★')),
                            Expanded(
                              child: LinearProgressIndicator(
                                value: total == 0
                                    ? 0
                                    : ((num.tryParse('${counts['$stars']}') ??
                                                  0) /
                                              total)
                                          .clamp(0, 1),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Text('${counts['$stars'] ?? 0}'),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              TeacherFilterChips(
                labels: [l10n.teacherFilterAll, '5★', '4★', '≤3★'],
                selected: filter,
                onSelected: (v) => setState(() => filter = v),
              ),
              if (items.isEmpty)
                Padding(
                  padding: AppSpacing.paddingScreenAll,
                  child: Text(l10n.teacherCourseReviewEmpty),
                ),
              ...teacherDivided(context, [
                for (final item in items)
                  Padding(
                    padding: AppSpacing.paddingScreenAll,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppListRow(
                          padding: EdgeInsets.zero,
                          title: '${item['user_name'] ?? ''}',
                          subtitle: teacherDisplayDate(
                            item['created_at'],
                          ).split(' · ').first,
                          trailing: Text('${item['rating'] ?? 0}★'),
                        ),
                        if ('${item['comment'] ?? ''}'.isNotEmpty)
                          SelectableText('${item['comment']}'),
                      ],
                    ),
                  ),
              ]),
            ],
          );
        },
      ),
    );
  }
}
