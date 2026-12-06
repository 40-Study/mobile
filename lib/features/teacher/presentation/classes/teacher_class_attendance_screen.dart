import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/teacher/bloc/classes/teacher_class_attendance_cubit.dart';
import 'package:study/features/teacher/data/class_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_elements.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_attendance_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_load_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/repository/teacher_class_repository.dart';
import 'package:study/features/teacher/repository/teacher_class_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Nhãn ngoại lệ bằng chữ: "Vắng 3 · Muộn 1"; rỗng = đủ buổi.
String teacherAttendanceExceptions(
  AppLocalizations l10n,
  TeacherStudentAttendance s,
) {
  if (s.marked == 0) return l10n.teacherClassAttNoData;
  final parts = [
    if (s.count(TeacherAttendanceMark.absent) > 0)
      l10n.teacherClassAttAbsent(s.count(TeacherAttendanceMark.absent)),
    if (s.count(TeacherAttendanceMark.late) > 0)
      l10n.teacherClassAttLate(s.count(TeacherAttendanceMark.late)),
    if (s.count(TeacherAttendanceMark.excused) > 0)
      l10n.teacherClassAttExcused(s.count(TeacherAttendanceMark.excused)),
  ];
  return parts.isEmpty ? l10n.teacherClassAttFull : parts.join(' · ');
}

String teacherAttendanceMarkLabel(
  AppLocalizations l10n,
  TeacherAttendanceMark mark,
) => switch (mark) {
  TeacherAttendanceMark.present => l10n.teacherAttendancePresent,
  TeacherAttendanceMark.late => l10n.teacherAttendanceLate,
  TeacherAttendanceMark.absent => l10n.teacherAttendanceAbsent,
  TeacherAttendanceMark.excused => l10n.teacherAttendanceExcused,
  TeacherAttendanceMark.unmarked => l10n.teacherAttendanceNotMarked,
};

String _sessionTitle(AppLocalizations l10n, TeacherAttendanceSession s) =>
    s.number > 0
    ? l10n.teacherClassSessionTitle('${s.number}')
    : l10n.teacherClassSessionFallback;

/// Chuyên cần cả kỳ của lớp (chỉ xem): theo học sinh / theo buổi.
class TeacherClassAttendanceScreen extends StatelessWidget {
  const TeacherClassAttendanceScreen({
    super.key,
    this.api,
    required this.classId,
    this.className = '',
  });
  final TeacherApi? api;
  final String classId;
  final String className;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => TeacherClassAttendanceCubit(
      classes: teacherRepo<TeacherClassRepository>(
        api,
        TeacherClassRepositoryImpl.new,
      ),
      classId: classId,
    )..load(),
    child: _TeacherClassAttendanceView(screen: this),
  );
}

class _TeacherClassAttendanceView extends StatefulWidget {
  const _TeacherClassAttendanceView({required this.screen});
  final TeacherClassAttendanceScreen screen;
  @override
  State<_TeacherClassAttendanceView> createState() =>
      _TeacherClassAttendanceViewState();
}

class _TeacherClassAttendanceViewState
    extends State<_TeacherClassAttendanceView> {
  TeacherClassAttendanceScreen get _screen => widget.screen;

  // Màn điểm danh buổi cần TeacherApi: api truyền vào > DI > tạo mới
  late final TeacherApi _api = teacherRepo<TeacherApi>(_screen.api, (a) => a);
  bool _attentionOnly = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.watch<TeacherClassAttendanceCubit>();
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _screen.className.isEmpty
              ? l10n.teacherClassAttTitleShort
              : l10n.teacherClassAttTitle(_screen.className),
        ),
      ),
      body: TeacherLoadView<TeacherClassAttendance>(
        state: cubit.state,
        onRetry: cubit.load,
        builder: (context, data) {
          if (data.sessions.isEmpty) {
            return AppStateView(
              icon: Icons.event_available_outlined,
              title: l10n.teacherClassAttEmpty,
            );
          }
          final attention = data.attention;
          final rate = data.rate;
          return DefaultTabController(
            length: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    AppSpacing.sm,
                  ),
                  child: TeacherInlineStats(
                    items: [
                      (
                        rate == null ? '–' : '$rate%',
                        l10n.teacherClassAttPresent,
                      ),
                      ('${data.sessions.length}', l10n.teacherClassAttSessions),
                      ('${attention.length}', l10n.teacherClassAttAttention),
                    ],
                  ),
                ),
                TabBar(
                  dividerColor: Theme.of(context).colorScheme.outlineVariant,
                  tabs: [
                    Tab(text: l10n.teacherClassAttByStudent),
                    Tab(text: l10n.teacherClassAttBySession),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _byStudent(context, data, attention),
                      _bySession(context, data),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _byStudent(
    BuildContext context,
    TeacherClassAttendance data,
    List<TeacherStudentAttendance> attention,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final rows = _attentionOnly ? attention : data.students;
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      children: [
        TeacherFilterChips(
          labels: [
            l10n.all,
            l10n.teacherClassAttAttentionChip(attention.length),
          ],
          selected: _attentionOnly ? 1 : 0,
          onSelected: (i) => setState(() => _attentionOnly = i == 1),
        ),
        if (rows.isEmpty)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Text(
              _attentionOnly
                  ? l10n.teacherClassAttNoAttention
                  : l10n.teacherClassNoStudents,
            ),
          )
        else
          TeacherSection(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xs,
              AppSpacing.lg,
              0,
            ),
            children: [
              for (final s in rows)
                AppListRow(
                  key: Key('teacher_class_att_${s.id}'),
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  title: s.name,
                  subtitle: teacherAttendanceExceptions(l10n, s),
                  trailing: TeacherToneText(
                    s.rate == null ? '–' : '${s.rate}%',
                    tone: teacherRateTone(s.rate),
                  ),
                  showChevron: true,
                  onTap: () => teacherPush<void>(
                    context,
                    _StudentAttendanceView(
                      className: _screen.className,
                      student: s,
                      sessions: data.sessions,
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }

  Widget _bySession(BuildContext context, TeacherClassAttendance data) {
    final l10n = AppLocalizations.of(context)!;
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      children: [
        TeacherSection(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            0,
          ),
          children: [
            for (final s in data.sessions)
              AppListRow(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                leading: TeacherDateLead(s.date),
                title: _sessionTitle(l10n, s),
                subtitle: [
                  l10n.teacherClassAttSessionSummary(
                    '${s.count(TeacherAttendanceMark.present)}',
                    s.rosterSize,
                  ),
                  if (s.count(TeacherAttendanceMark.absent) > 0)
                    l10n.teacherClassAttAbsentLower(
                      s.count(TeacherAttendanceMark.absent),
                    ),
                  if (s.count(TeacherAttendanceMark.late) > 0)
                    l10n.teacherClassAttLateLower(
                      s.count(TeacherAttendanceMark.late),
                    ),
                  if (s.count(TeacherAttendanceMark.excused) > 0)
                    l10n.teacherClassAttExcusedLower(
                      s.count(TeacherAttendanceMark.excused),
                    ),
                ].join(' · '),
                trailing: s.missing > 0
                    ? TeacherStatus(
                        l10n.teacherClassAttMissing(s.missing),
                        tone: TeacherTone.warning,
                      )
                    : null,
                showChevron: true,
                onTap: () async {
                  await teacherPush<void>(
                    context,
                    TeacherAttendanceScreen(
                      api: _api,
                      classId: _screen.classId,
                      sessionId: s.id,
                      title: _sessionTitle(l10n, s),
                    ),
                  );
                  if (context.mounted) {
                    await context.read<TeacherClassAttendanceCubit>().refresh();
                  }
                },
              ),
          ],
        ),
      ],
    );
  }
}

/// Từng buổi của một học sinh: ngày, buổi, chip trạng thái ký hiệu + chữ.
class _StudentAttendanceView extends StatelessWidget {
  const _StudentAttendanceView({
    required this.className,
    required this.student,
    required this.sessions,
  });
  final String className;
  final TeacherStudentAttendance student;
  final List<TeacherAttendanceSession> sessions;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rate = student.rate;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.teacherClassAttTitleShort)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: [
          TeacherDetailHeader(
            overline: className,
            title: student.name,
            status: Row(
              children: [
                TeacherToneText(
                  rate == null ? '–' : '$rate%',
                  tone: teacherRateTone(rate),
                ),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Text(
                    l10n.teacherClassAttStudentSummary(
                      '${student.count(TeacherAttendanceMark.absent)}',
                      student.marked,
                    ),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
          TeacherSection(
            children: [
              for (final s in sessions)
                AppListRow(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  leading: TeacherDateLead(s.date),
                  title: _sessionTitle(l10n, s),
                  trailing: TeacherAttendanceChip(
                    mark: student.marks[s.id] ?? TeacherAttendanceMark.unmarked,
                    label: teacherAttendanceMarkLabel(
                      l10n,
                      student.marks[s.id] ?? TeacherAttendanceMark.unmarked,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
