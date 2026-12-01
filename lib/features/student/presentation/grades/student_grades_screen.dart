import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/student/bloc/grades/student_grades_cubit.dart';
import 'package:study/features/student/data/models/student_grade.dart';
import 'package:study/features/student/repository/student_records_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'student_records_widgets.dart';

class StudentGradesScreen extends StatelessWidget {
  const StudentGradesScreen({super.key, this.classId, this.className});
  final String? classId;
  final String? className;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(className ?? l10n.studentGradesTitle)),
      body: BlocBuilder<StudentGradesCubit, StudentGradesState>(
        builder: (context, state) {
          final groups = <String, List<StudentGrade>>{};
          for (final item in state.items) {
            (groups[item.classId] ??= []).add(item);
          }
          return StudentRecordsBody(
            loading:
                state.status == StudentGradesStatus.loading ||
                state.status == StudentGradesStatus.initial,
            failure: state.failure,
            empty: l10n.studentGradesEmpty,
            onRefresh: context.read<StudentGradesCubit>().load,
            children: [
              for (final group in groups.entries)
                Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (classId == null)
                        ListTile(
                          title: Text(
                            group.value.first.className ??
                                l10n.studentGradesNoData,
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            final repository = context
                                .read<StudentRecordsRepository>();
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => RepositoryProvider.value(
                                  value: repository,
                                  child: BlocProvider(
                                    create: (_) => StudentGradesCubit(
                                      repository,
                                      classId: group.key,
                                    )..load(),
                                    child: StudentGradesScreen(
                                      classId: group.key,
                                      className: group.value.first.className,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      for (final grade in group.value) _GradeTile(grade: grade),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _GradeTile extends StatelessWidget {
  const _GradeTile({required this.grade});
  final StudentGrade grade;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final number = NumberFormat.decimalPattern(l10n.localeName);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(grade.title, style: Theme.of(context).textTheme.titleMedium),
          Text(
            l10n.studentGradesScore(
              number.format(grade.score),
              number.format(grade.maxScore),
            ),
          ),
          if (grade.gradedByName != null)
            Text(l10n.studentGradesGradedBy(grade.gradedByName!)),
          if (grade.gradedAt != null)
            Text(
              DateFormat.yMd(
                l10n.localeName,
              ).format(grade.gradedAt!.toUtc().add(const Duration(hours: 7))),
            ),
          if (grade.feedback != null) Text(grade.feedback!),
        ],
      ),
    );
  }
}
