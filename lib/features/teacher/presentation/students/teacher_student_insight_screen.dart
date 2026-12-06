import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/students/teacher_student_insight_cubit.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_student_insights_api.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_elements.dart';
import 'package:study/features/teacher/presentation/students/teacher_insight_widgets.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_fetch_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/repository/teacher_insights_repository.dart';
import 'package:study/features/teacher/repository/teacher_insights_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Hồ sơ học tập của một học viên: 4 số + 5 tab, nhắn học viên/phụ huynh.
/// [classId] thu hẹp về một lớp (BE: ?class_id=).
class TeacherStudentInsightScreen extends StatefulWidget {
  const TeacherStudentInsightScreen({
    super.key,
    this.api,
    required this.studentId,
    this.classId,
    this.studentName = '',
  });
  final TeacherApi? api;
  final String studentId;
  final String? classId;
  final String studentName;
  @override
  State<TeacherStudentInsightScreen> createState() =>
      _TeacherStudentInsightScreenState();
}

class _TeacherStudentInsightScreenState
    extends State<TeacherStudentInsightScreen> {
  // Màn hội thoại dùng chung api
  late final TeacherApi _api = teacherRepo<TeacherApi>(widget.api, (a) => a);
  late final TeacherStudentInsightCubit _cubit = TeacherStudentInsightCubit(
    insights: teacherRepo<TeacherInsightsRepository>(
      widget.api,
      TeacherInsightsRepositoryImpl.new,
    ),
    studentId: widget.studentId,
    classId: widget.classId,
  )..load();

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _dismiss(TeacherStudentAlert alert) async {
    final l10n = AppLocalizations.of(context)!;
    final result = await _cubit.dismiss(alert.id);
    if (result == null || !mounted) return;
    // 409 STUDENT_ALERT_NOT_OPEN: cubit đã ẩn cảnh báo, chỉ báo câu riêng
    final failure = result.errorOrNull;
    teacherInsightSnack(
      context,
      failure == null
          ? l10n.teacherInsightDismissed
          : teacherInsightFailureText(failure, l10n),
    );
  }

  Future<void> _messageParent(TeacherInsightProfile profile) async {
    final l10n = AppLocalizations.of(context)!;
    var parent = profile.parents.first;
    if (profile.parents.length > 1) {
      final picked = await showModalBottomSheet<TeacherInsightRef>(
        context: context,
        showDragHandle: true,
        builder: (context) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Text(
                  l10n.teacherInsightPickParent,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              for (final p in profile.parents)
                AppListRow(
                  title: p.name,
                  subtitle: '${p.json['relationship'] ?? ''}',
                  onTap: () => Navigator.pop(context, p),
                ),
            ],
          ),
        ),
      );
      if (picked == null || !mounted) return;
      parent = picked;
    }
    await teacherOpenDirectChat(
      context,
      _api,
      userId: parent.id,
      title: parent.name,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocProvider.value(
      value: _cubit,
      child:
          BlocBuilder<TeacherStudentInsightCubit, TeacherStudentInsightState>(
            builder: (context, state) {
              final load = state.load;
              final profile = load.data;
              final failure = load.failure;
              final name = profile?.student.name ?? widget.studentName;
              return DefaultTabController(
                length: 5,
                child: Scaffold(
                  appBar: AppBar(
                    title: Text(
                      name.isEmpty ? l10n.teacherStudentFallbackName : name,
                    ),
                  ),
                  body:
                      load.status == TeacherLoadStatus.failure &&
                          failure != null
                      ? TeacherErrorView(failure: failure, onRetry: _cubit.load)
                      : profile == null
                      ? const Center(child: CircularProgressIndicator())
                      : _body(context, l10n, state, profile),
                  bottomNavigationBar: profile == null
                      ? null
                      : _actions(context, l10n, profile, name),
                ),
              );
            },
          ),
    );
  }

  Widget _actions(
    BuildContext context,
    AppLocalizations l10n,
    TeacherInsightProfile profile,
    String name,
  ) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              key: const Key('teacher_insight_message_student'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: () => teacherOpenDirectChat(
                context,
                _api,
                userId: widget.studentId,
                title: name,
              ),
              child: Text(l10n.teacherInsightMessageStudent),
            ),
          ),
          // Không có phụ huynh liên kết → ẩn nút
          if (profile.parents.isNotEmpty) ...[
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton(
                key: const Key('teacher_insight_message_parent'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: () => _messageParent(profile),
                child: Text(l10n.teacherInsightMessageParent),
              ),
            ),
          ],
        ],
      ),
    ),
  );

  Widget _body(
    BuildContext context,
    AppLocalizations l10n,
    TeacherStudentInsightState state,
    TeacherInsightProfile profile,
  ) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final classes = profile.classes;
    final current =
        classes.where((c) => c.classRef.id == widget.classId).firstOrNull ??
        classes.firstOrNull;
    final metrics = current?.metrics;
    final summary = [
      ?current?.classRef.name,
      if (current?.enrolledAt != null)
        l10n.teacherInsightJoined(teacherInsightDay(current!.enrolledAt)),
      if (profile.lastActiveDate != null)
        l10n.teacherInsightLastActive(
          teacherInsightDay(profile.lastActiveDate),
        ),
      profile.hasParent
          ? l10n.teacherInsightHasParent
          : l10n.teacherInsightNoParent,
    ].where((e) => e.isNotEmpty).join(' · ');
    final alerts = [
      for (final c in classes)
        for (final a in c.openAlerts)
          if (!state.closed.contains(a.id)) a,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.xs,
            AppSpacing.lg,
            0,
          ),
          child: Text(
            summary,
            style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: AppStatStrip(
            stats: [
              AppStat(
                value: teacherPercent(metrics?.attendanceRate),
                label: l10n.teacherInsightAttendance,
              ),
              AppStat(
                value: teacherPercent(metrics?.submissionRate),
                label: l10n.teacherInsightSubmission,
              ),
              AppStat(
                value: teacherScore10(metrics?.avgScore),
                label: l10n.teacherInsightAvgScore,
              ),
              AppStat(
                value: '${profile.currentStreak}',
                label: l10n.teacherInsightStreak,
              ),
            ],
          ),
        ),
        TabBar(
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          dividerColor: cs.outlineVariant,
          tabs: [
            Tab(text: l10n.teacherInsightTabAlerts),
            Tab(text: l10n.teacherInsightTabAssignments),
            Tab(text: l10n.teacherInsightTabAttendance),
            Tab(text: l10n.teacherInsightTabGrades),
            Tab(text: l10n.teacherInsightTabAi),
          ],
        ),
        Expanded(
          child: TabBarView(
            children: [
              _alertsTab(context, l10n, alerts, state.busyAlert),
              _AssignmentsTab(
                repo: _cubit.repository,
                studentId: widget.studentId,
                classId: widget.classId,
              ),
              _AttendanceTab(
                repo: _cubit.repository,
                studentId: widget.studentId,
                classId: widget.classId,
              ),
              _GradesTab(
                repo: _cubit.repository,
                studentId: widget.studentId,
                classId: widget.classId,
              ),
              _EvaluationsTab(
                repo: _cubit.repository,
                studentId: widget.studentId,
                classId: widget.classId,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _alertsTab(
    BuildContext context,
    AppLocalizations l10n,
    List<TeacherStudentAlert> alerts,
    String? busyAlert,
  ) {
    if (alerts.isEmpty) {
      return _EmptyTab(l10n.teacherInsightNoOpenAlerts);
    }
    return ListView(
      key: const Key('teacher_insight_alerts'),
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      children: [
        TeacherSection(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          children: [
            for (final a in alerts)
              AppListRow(
                key: Key('teacher_insight_alert_${a.id}'),
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                leading: Icon(
                  Icons.warning_amber_rounded,
                  color: teacherToneColor(
                    context,
                    teacherLevelTone(a.studentLevel),
                  ),
                ),
                title: teacherSignalLabel(l10n, a.signal),
                subtitle: a.reason,
                trailing: TextButton(
                  key: Key('teacher_insight_dismiss_${a.id}'),
                  onPressed: busyAlert == null ? () => _dismiss(a) : null,
                  child: Text(l10n.teacherInsightDismiss),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _EmptyTab extends StatelessWidget {
  const _EmptyTab(this.title);
  final String title;
  @override
  Widget build(BuildContext context) => ListView(
    children: [
      Padding(
        padding: const EdgeInsets.only(top: AppSpacing.xxl),
        child: AppStateView(icon: Icons.inbox_outlined, title: title),
      ),
    ],
  );
}

/// Tab tải lười: chỉ gọi API khi tab được mở lần đầu.
class _ListTab<T> extends StatelessWidget {
  const _ListTab({required this.load, required this.rows});
  final Future<ApiResult<List<T>>> Function() load;
  final List<Widget> Function(BuildContext, List<T>) rows;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return TeacherFetchView<List<T>>(
      fetch: load,
      builder: (context, items) {
        final children = rows(context, items);
        if (children.isEmpty) return _EmptyTab(l10n.teacherInsightEmptyTab);
        return ListView(
          padding: const EdgeInsets.only(bottom: AppSpacing.xl),
          children: children,
        );
      },
    );
  }
}

String _assignmentStatus(AppLocalizations l10n, String status) =>
    switch (status) {
      'submitted' => l10n.teacherInsightAsgSubmitted,
      'late' => l10n.teacherInsightAsgLate,
      'missed' => l10n.teacherInsightAsgMissed,
      'not_required' => l10n.teacherInsightAsgNotRequired,
      _ => l10n.teacherInsightAsgPending,
    };

TeacherTone _assignmentTone(String status) => switch (status) {
  'submitted' => TeacherTone.success,
  'late' => TeacherTone.warning,
  'missed' => TeacherTone.danger,
  _ => TeacherTone.neutral,
};

class _AssignmentsTab extends StatelessWidget {
  const _AssignmentsTab({
    required this.repo,
    required this.studentId,
    this.classId,
  });
  final TeacherInsightsRepository repo;
  final String studentId;
  final String? classId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _ListTab<TeacherProfileAssignment>(
      load: () => repo.assignments(studentId, classId: classId),
      rows: (context, items) => [
        if (items.isNotEmpty)
          TeacherSection(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            children: [
              for (final a in items)
                AppListRow(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  title: a.title,
                  subtitle: [
                    if (a.deadline != null)
                      l10n.teacherInsightDeadline(
                        teacherInsightDay(a.deadline),
                      ),
                    _assignmentStatus(l10n, a.status),
                  ].join(' · '),
                  trailing: a.bestScore != null
                      ? Text(
                          '${a.bestScore}',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        )
                      : TeacherStatus(
                          _assignmentStatus(l10n, a.status),
                          tone: _assignmentTone(a.status),
                        ),
                ),
            ],
          ),
      ],
    );
  }
}

class _AttendanceTab extends StatelessWidget {
  const _AttendanceTab({
    required this.repo,
    required this.studentId,
    this.classId,
  });
  final TeacherInsightsRepository repo;
  final String studentId;
  final String? classId;

  String _label(AppLocalizations l10n, TeacherProfileSession s) {
    if (s.cancelled) return l10n.teacherInsightCancelled;
    return switch (s.attendance) {
      'present' => l10n.teacherAttendancePresent,
      'late' => l10n.teacherAttendanceLate,
      'absent' => l10n.teacherAttendanceAbsent,
      'excused' => l10n.teacherAttendanceExcused,
      _ => l10n.teacherInsightNotRecorded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _ListTab<TeacherProfileSession>(
      load: () => repo.attendance(studentId, classId: classId),
      rows: (context, items) => [
        if (items.isNotEmpty)
          TeacherSection(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            children: [
              for (final s in items)
                AppListRow(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  title: [
                    l10n.teacherInsightSession(s.sessionNumber),
                    if ((s.topic ?? '').isNotEmpty) s.topic!,
                  ].join(' · '),
                  subtitle: s.date == null
                      ? null
                      : DateFormat('dd/MM/yyyy').format(s.date!),
                  trailing: TeacherStatus(
                    _label(l10n, s),
                    tone: s.cancelled
                        ? TeacherTone.neutral
                        : TeacherAttendanceMarkX.fromApi(s.attendance).tone,
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _GradesTab extends StatelessWidget {
  const _GradesTab({required this.repo, required this.studentId, this.classId});
  final TeacherInsightsRepository repo;
  final String studentId;
  final String? classId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _ListTab<TeacherProfileGradebook>(
      load: () => repo.grades(studentId, classId: classId),
      rows: (context, books) => [
        for (final b in books)
          if (b.grades.isNotEmpty)
            TeacherSection(
              title: b.classRef.name,
              children: [
                for (final g in b.grades)
                  AppListRow(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.md,
                    ),
                    title: g.title,
                    subtitle: teacherInsightDay(g.gradedAt),
                    trailing: Text(
                      '${teacherScore(g.score)}/${teacherScore(g.maxScore)}',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                if (b.weightedAverage != null)
                  AppListRow(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.md,
                    ),
                    title: l10n.teacherInsightFinalAverage(
                      teacherScore(b.weightedAverage!),
                    ),
                  ),
              ],
            ),
      ],
    );
  }
}

class _EvaluationsTab extends StatelessWidget {
  const _EvaluationsTab({
    required this.repo,
    required this.studentId,
    this.classId,
  });
  final TeacherInsightsRepository repo;
  final String studentId;
  final String? classId;

  (String, TeacherTone) _band(AppLocalizations l10n, String band) =>
      switch (band) {
        'excellent' => (l10n.teacherInsightBandExcellent, TeacherTone.success),
        'good' => (l10n.teacherInsightBandGood, TeacherTone.primary),
        'average' => (l10n.teacherInsightBandAverage, TeacherTone.warning),
        'needs_attention' => (
          l10n.teacherInsightBandNeedsAttention,
          TeacherTone.danger,
        ),
        _ => (band, TeacherTone.neutral),
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _ListTab<TeacherProfileEvaluation>(
      load: () => repo.evaluations(studentId, classId: classId),
      rows: (context, items) => [
        if (items.isNotEmpty)
          TeacherSection(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            children: [
              for (final e in items)
                AppListRow(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  title: e.title,
                  subtitle: [
                    teacherInsightDay(e.startedAt),
                    '${e.overallScore}/100',
                  ].where((v) => v.isNotEmpty).join(' · '),
                  trailing: TeacherStatus(
                    _band(l10n, e.band).$1,
                    tone: _band(l10n, e.band).$2,
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
