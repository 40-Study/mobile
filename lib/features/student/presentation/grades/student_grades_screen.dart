import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/student/bloc/grades/student_grades_cubit.dart';
import 'package:study/features/student/data/models/student_grade.dart';
import 'package:study/features/student/repository/student_records_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';
import 'student_records_widgets.dart';

class StudentGradesScreen extends StatelessWidget {
  const StudentGradesScreen({super.key, this.classId, this.className});
  final String? classId;
  final String? className;

  void _openClass(
    BuildContext context,
    String groupClassId,
    String? groupClassName,
  ) {
    final repository = context.read<StudentRecordsRepository>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RepositoryProvider.value(
          value: repository,
          child: BlocProvider(
            create: (_) =>
                StudentGradesCubit(repository, classId: groupClassId)..load(),
            child: StudentGradesScreen(
              classId: groupClassId,
              className: groupClassName,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: context.surfaceBg,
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
            emptyIcon: Icons.description_outlined,
            onRefresh: context.read<StudentGradesCubit>().load,
            children: [
              for (final group in groups.entries) ...[
                // Mục theo lớp: tên lớp + "Xem lớp" mở điểm riêng lớp đó
                if (classId == null)
                  StudentRecordsSectionHeader(
                    title:
                        group.value.first.className ?? l10n.studentGradesNoData,
                    actionLabel: l10n.studentGradesViewClass,
                    onTap: () => _openClass(
                      context,
                      group.key,
                      group.value.first.className,
                    ),
                  ),
                for (var i = 0; i < group.value.length; i++) ...[
                  if (i > 0) const StudentRecordDivider(),
                  _GradeTile(grade: group.value[i]),
                ],
              ],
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
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final tokens = context.tokens;
    final number = NumberFormat.decimalPattern(l10n.localeName);
    final ratio = grade.maxScore > 0 ? grade.score / grade.maxScore : 0.0;
    // Màu theo tỉ lệ điểm, chỉ để nhìn nhanh
    final (Color tone, Color toneBg) = ratio >= 0.8
        ? (tokens.onSuccessContainer, tokens.successContainer)
        : ratio >= 0.5
        ? (tokens.streak, tokens.streakContainer)
        : (cs.onErrorContainer, cs.errorContainer);
    final meta = [
      if (grade.gradedByName != null)
        l10n.studentGradesGradedBy(grade.gradedByName!),
      if (grade.gradedAt != null)
        DateFormat.yMd(
          l10n.localeName,
        ).format(grade.gradedAt!.toUtc().add(const Duration(hours: 7))),
    ].join(' · ');
    return StudentRecordRow(
      leading: AppIconBadge(
        Icons.description_outlined,
        color: tone,
        background: toneBg,
      ),
      title: grade.title,
      lines: [
        if (meta.isNotEmpty)
          Text(meta, style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
        if (grade.feedback != null)
          Text(
            grade.feedback!,
            style: tt.bodySmall?.copyWith(
              color: cs.onSurface,
              fontStyle: FontStyle.italic,
            ),
          ),
      ],
      trailing: Text(
        l10n.studentGradesScore(
          number.format(grade.score),
          number.format(grade.maxScore),
        ),
        style: tt.titleMedium?.copyWith(
          color: tone,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
