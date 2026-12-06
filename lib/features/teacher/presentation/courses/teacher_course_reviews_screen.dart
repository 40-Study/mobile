import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/teacher/bloc/common/teacher_load_cubit.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_load_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/repository/teacher_course_repository.dart';
import 'package:study/features/teacher/repository/teacher_course_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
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
  late final _cubit = TeacherLoadCubit<TeacherCourseReviews>(
    () => teacherRepo<TeacherCourseRepository>(
      widget.api,
      TeacherCourseRepositoryImpl.new,
    ).reviews(widget.courseId),
  )..load();
  int filter = 0;

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.teacherCourseReviews)),
      body:
          BlocBuilder<
            TeacherLoadCubit<TeacherCourseReviews>,
            TeacherLoadState<TeacherCourseReviews>
          >(
            bloc: _cubit,
            builder: (context, state) => TeacherLoadView<TeacherCourseReviews>(
              state: state,
              onRetry: _cubit.load,
              builder: _body,
            ),
          ),
    );
  }

  Widget _body(BuildContext context, TeacherCourseReviews reviews) {
    final l10n = AppLocalizations.of(context)!;
    final all = reviews.rows;
    final total = reviews.total;
    final average = reviews.average;
    final counts = reviews.ratingCounts;
    final items = all.where((e) {
      final stars = int.tryParse('${e['rating']}') ?? 0;
      return filter == 0 || (filter == 3 ? stars <= 3 : stars == 6 - filter);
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
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Row(
                    children: [
                      SizedBox(width: 32, child: Text('$stars★')),
                      Expanded(
                        child: LinearProgressIndicator(
                          value: total == 0
                              ? 0
                              : ((num.tryParse('${counts['$stars']}') ?? 0) /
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
  }
}
