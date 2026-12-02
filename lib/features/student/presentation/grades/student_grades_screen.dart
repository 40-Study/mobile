import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/student/bloc/grades/student_grades_cubit.dart';
import 'package:study/features/student/data/models/student_grade.dart';
import 'package:study/features/student/repository/student_records_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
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
          // Mới nhất trước; chưa có ngày chấm xuống cuối, giữ thứ tự gốc
          final sorted = [...state.items.indexed]
            ..sort((a, b) {
              final ta = a.$2.gradedAt;
              final tb = b.$2.gradedAt;
              if (ta == null && tb == null) return a.$1.compareTo(b.$1);
              if (ta == null) return 1;
              if (tb == null) return -1;
              final c = tb.compareTo(ta);
              return c != 0 ? c : a.$1.compareTo(b.$1);
            });
          // Mỗi lớp một chip, theo thứ tự xuất hiện
          final classes = <String, String?>{};
          for (final item in state.items) {
            classes.putIfAbsent(item.classId, () => item.className);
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
              if (classId == null && classes.isNotEmpty)
                _ClassChips(
                  classes: classes,
                  onOpen: (id, name) => _openClass(context, id, name),
                ),
              for (var i = 0; i < sorted.length; i++) ...[
                if (i > 0) const StudentRecordDivider(),
                _GradeTile(grade: sorted[i].$2, showClass: classId == null),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// Chip lọc: "Mới nhất" (màn này) + mỗi lớp mở màn điểm riêng lớp đó.
class _ClassChips extends StatelessWidget {
  const _ClassChips({required this.classes, required this.onOpen});

  final Map<String, String?> classes;
  final void Function(String classId, String? className) onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.sm,
        ),
        child: Row(
          children: [
            ChoiceChip(
              label: Text(l10n.studentGradesLatest),
              selected: true,
              onSelected: (_) {},
            ),
            for (final c in classes.entries) ...[
              AppSpacing.hGap8,
              ChoiceChip(
                label: Text(c.value ?? l10n.studentGradesNoData),
                selected: false,
                tooltip: l10n.studentGradesViewClass,
                onSelected: (_) => onOpen(c.key, c.value),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Một điểm như tin nhắn từ giáo viên: avatar, người chấm · lớp · ngày,
/// tên bài, nhận xét; điểm to bên phải.
class _GradeTile extends StatelessWidget {
  const _GradeTile({required this.grade, required this.showClass});
  final StudentGrade grade;
  final bool showClass;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final tokens = context.tokens;
    final number = NumberFormat.decimalPattern(l10n.localeName);
    final ratio = grade.maxScore > 0 ? grade.score / grade.maxScore : 0.0;
    // Màu theo tỉ lệ điểm, chỉ để nhìn nhanh
    final tone = ratio >= 0.8
        ? tokens.success
        : ratio >= 0.5
        ? tokens.streak
        : cs.error;
    final teacher = grade.gradedByName?.trim();
    final initial = teacher == null || teacher.isEmpty
        ? null
        : teacher.characters.first.toUpperCase();
    final meta = [
      if (teacher != null && teacher.isNotEmpty) teacher,
      if (showClass) grade.className ?? l10n.studentGradesNoData,
      if (grade.gradedAt != null)
        DateFormat.yMd(
          l10n.localeName,
        ).format(grade.gradedAt!.toUtc().add(const Duration(hours: 7))),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: AppIconSize.avatar / 2 - AppSpacing.xs,
            backgroundColor: cs.secondaryContainer,
            foregroundColor: cs.onSecondaryContainer,
            child: initial == null
                ? const Icon(Icons.person_outline_rounded, size: AppIconSize.md)
                : Text(
                    initial,
                    style: tt.labelLarge?.copyWith(
                      color: cs.onSecondaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
          AppSpacing.hGap12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (meta.isNotEmpty) ...[
                  StudentRecordMeta(meta),
                  const SizedBox(height: 2),
                ],
                Text(
                  grade.title,
                  style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                if (grade.feedback != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    grade.feedback!,
                    style: tt.bodyMedium?.copyWith(color: cs.onSurface),
                  ),
                ],
              ],
            ),
          ),
          AppSpacing.hGap8,
          // Điểm đã to sẵn → clamp scale để không chiếm hết dòng khi chữ lớn
          Text(
            textScaler: MediaQuery.textScalerOf(
              context,
            ).clamp(maxScaleFactor: 1.3),
            l10n.studentGradesScore(
              number.format(grade.score),
              number.format(grade.maxScore),
            ),
            style: tt.titleLarge?.copyWith(
              color: tone,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
