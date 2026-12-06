import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/assignments/teacher_assignment_detail_cubit.dart';
import 'package:study/features/teacher/data/class_api.dart'
    show teacherLanguageLabel;
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_assignment_manage_api.dart';
import 'package:study/features/teacher/presentation/classes/tools/assignment_format.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_assignment_detail_sheets.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_assignment_detail_tabs.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_assignment_editor.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_assignment_records.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_assignment_screen.dart'
    show teacherAssignmentState;
import 'package:study/features/teacher/presentation/classes/tools/teacher_submission_detail.dart';
import 'package:study/features/teacher/presentation/classes/tools/tool_form.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_elements.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_load_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/repository/teacher_assignment_repository.dart';
import 'package:study/features/teacher/repository/teacher_assignment_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Quản lý một bài tập: đầu màn 4 số, tab Học viên / Thống kê / Gia hạn,
/// đáy Nhắc nộp + Chốt điểm, menu ⋯ cho thao tác hàng loạt. Bài nháp chỉ hiện
/// thông tin + nút công bố. Không có quyền ghi thì chỉ xem.
class TeacherAssignmentDetail extends StatelessWidget {
  const TeacherAssignmentDetail({
    super.key,
    required this.api,
    required this.id,
    required this.canWrite,
    this.initialTab = 0,
  });
  final int initialTab;
  final TeacherApi api;
  final String id;

  /// Quyền mặc định (vd. can_manage của lớp) khi BE chưa trả `can_write`.
  final bool canWrite;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => TeacherAssignmentDetailCubit(
      assignments: teacherRepo<TeacherAssignmentRepository>(
        api,
        TeacherAssignmentRepositoryImpl.new,
      ),
      assignmentId: id,
    )..load(),
    child: _AssignmentDetailView(screen: this),
  );
}

class _AssignmentDetailView extends StatefulWidget {
  const _AssignmentDetailView({required this.screen});
  final TeacherAssignmentDetail screen;
  @override
  State<_AssignmentDetailView> createState() => _AssignmentDetailViewState();
}

class _AssignmentDetailViewState extends State<_AssignmentDetailView>
    with SingleTickerProviderStateMixin {
  late final _tabs = TabController(
    length: 3,
    initialIndex: widget.screen.initialTab.clamp(0, 2),
    vsync: this,
  );

  TeacherAssignmentDetailCubit get _cubit =>
      context.read<TeacherAssignmentDetailCubit>();
  TeacherApi get _api => widget.screen.api;
  String get _id => widget.screen.id;
  TeacherAssignmentDetailData? get _data => _cubit.state.data;
  bool get busy => _cubit.state.busy;

  /// Ưu tiên `assignment.can_write` của /stats, rồi `can_write` phẳng của
  /// GET /assignments/:id; vắng cả hai → theo `canWrite` truyền vào.
  bool get _canWrite =>
      _data?.canWrite(widget.screen.canWrite) ?? widget.screen.canWrite;

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _refresh() => _cubit.refresh();

  /// Báo kết quả lệnh nút (cubit đã khoá nút + tải lại khi thành công).
  void _report<T>(ApiResult<T>? result, String? Function(T value) message) {
    if (result == null || !mounted) return;
    final text = result.when(
      success: message,
      failure: (f) =>
          teacherFailureMessage(f, l10n: AppLocalizations.of(context)),
    );
    if (text != null) teacherClassSnack(context, text);
  }

  Future<void> mutate(String action) async {
    final l10n = AppLocalizations.of(context)!;
    final publish = action == 'publish';
    final ok = await teacherConfirmSheet(
      context,
      title: publish
          ? l10n.teacherAssignmentPublishConfirm
          : l10n.teacherAssignmentUnpublishConfirm,
      message: publish ? null : l10n.teacherAssignmentUnpublishMessage,
      confirmLabel: publish
          ? l10n.teacherAssignmentPublish
          : l10n.teacherAssignmentUnpublishAction,
      cancelLabel: l10n.cancel,
      danger: !publish,
    );
    if (!ok || !mounted) return;
    _report(
      await _cubit.setPublished(published: publish),
      (_) => publish ? l10n.teacherAssignmentPublishedToast : null,
    );
  }

  Future<void> _push(Widget screen) async {
    final cubit = _cubit;
    await teacherPush<Object?>(context, screen);
    await cubit.refresh();
  }

  void _records({required bool tests}) => _push(
    TeacherAssignmentRecords(
      api: _api,
      id: _id,
      tests: tests,
      canWrite: tests && _canWrite,
      classId: _data?.assignment['class_id']?.toString(),
      assignmentTitle: '${_data?.assignment['title'] ?? ''}',
    ),
  );

  void _openSubmission(RosterRow row) => _push(
    TeacherSubmissionDetail(
      api: _api,
      submissionId: row.submission!.id,
      assignmentTitle: '${_data?.assignment['title'] ?? ''}',
      attempt: row.attempts > 0 ? row.attempts : null,
      studentName: row.name,
    ),
  );

  // ---------- Nhắc nộp ----------

  String _remindText(AppLocalizations l10n, RemindResult r) {
    final parts = <String>[
      if (r.reminded.isNotEmpty)
        l10n.teacherManageRemindedToast(r.reminded.length),
    ];
    final cooldown = r.skipped.where((s) => s.reason == 'cooldown').length;
    final next = r.nextAllowedAt;
    if (cooldown > 0 && next != null) {
      parts.add(
        l10n.teacherManageRemindSkipped(
          cooldown,
          DateFormat('HH:mm dd/MM').format(next.toLocal()),
        ),
      );
    }
    return parts.isEmpty
        ? l10n.teacherManageErrNothingToRemind
        : parts.join('. ');
  }

  Future<void> _remind([String? studentId]) async {
    final l10n = AppLocalizations.of(context)!;
    _report(
      await _cubit.remind(studentId: studentId),
      (r) => _remindText(l10n, r),
    );
  }

  // ---------- Chốt điểm ----------

  Future<void> _finalize() async {
    final l10n = AppLocalizations.of(context)!;
    final done = await showTeacherFinalizeSheet(
      context,
      run: (mode, dryRun) => _cubit.finalize(mode, dryRun: dryRun),
    );
    if (done == null || !mounted) return;
    teacherClassSnack(
      context,
      l10n.teacherManageFinalizedToast(done.finalized),
    );
    _refresh();
  }

  // ---------- Gia hạn từng học viên ----------

  Future<void> _decide(ExtensionRequest r) async {
    final l10n = AppLocalizations.of(context)!;
    var approved = false;
    final done = await showTeacherExtensionSheet(
      context,
      request: r,
      approve: (until, note) async {
        final result = await _cubit.approveExtension(
          r.id,
          until: until,
          note: note,
        );
        approved = result.isSuccess;
        return result;
      },
      reject: (note) => _cubit.rejectExtension(r.id, note: note),
    );
    if (!done || !mounted) return;
    teacherClassSnack(
      context,
      approved
          ? l10n.teacherManageExtApprovedToast
          : l10n.teacherManageExtRejectedToast,
    );
    _refresh();
  }

  // ---------- Menu ⋯ ----------

  Future<void> _extendAll() async {
    final l10n = AppLocalizations.of(context)!;
    final label = l10n.teacherManageNewDeadline;
    DateTime? saved;
    final ok = await teacherToolForm(
      context,
      title: l10n.teacherManageExtendTitle,
      fields: {label: '${_data?.assignment['end_time'] ?? ''}'},
      dateFields: {label},
      validate: (v) => DateTime.tryParse(v[label] ?? '') == null
          ? l10n.teacherManageNewDeadlineRequired
          : null,
      submit: (v) {
        saved = DateTime.parse(v[label]!);
        return _cubit.extend(saved!);
      },
    );
    if (!ok || !mounted || saved == null) return;
    teacherClassSnack(
      context,
      l10n.teacherManageExtendedToast(teacherManageTime(saved!)),
    );
    _refresh();
  }

  Future<void> _close() async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await teacherConfirmSheet(
      context,
      title: l10n.teacherManageCloseConfirm,
      message: l10n.teacherManageCloseMessage,
      confirmLabel: l10n.teacherManageClose,
      cancelLabel: l10n.cancel,
      danger: true,
    );
    if (!ok || !mounted) return;
    _report(
      await _cubit.closeAssignment(),
      (_) => l10n.teacherManageClosedToast,
    );
  }

  Future<void> _reopen() async {
    final l10n = AppLocalizations.of(context)!;
    _report(await _cubit.reopen(), (_) => l10n.teacherManageReopenedToast);
  }

  Future<void> _regrade() async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await teacherConfirmSheet(
      context,
      title: l10n.teacherManageRegradeConfirm,
      message: l10n.teacherManageRegradeHint,
      confirmLabel: l10n.teacherManageRegrade,
      cancelLabel: l10n.cancel,
    );
    if (!ok || !mounted) return;
    _report(await _cubit.regrade(), (r) {
      final marked = num.tryParse('${r['marked']}')?.toInt() ?? 0;
      final finalized = num.tryParse('${r['finalized_grades']}')?.toInt() ?? 0;
      return [
        l10n.teacherManageRegradeToast(marked),
        if (finalized > 0) l10n.teacherManageRegradeFinalized(finalized),
      ].join(' ');
    });
  }

  Future<void> _duplicate() async {
    final l10n = AppLocalizations.of(context)!;
    final targets = await _cubit.duplicateTargets();
    if (!mounted) return;
    final failure = targets.errorOrNull;
    if (failure != null) {
      teacherClassSnack(context, teacherFailureMessage(failure, l10n: l10n));
      return;
    }
    final classes = targets.valueOrNull ?? const [];
    if (classes.isEmpty) {
      teacherClassSnack(context, l10n.teacherManageNoTargetClass);
      return;
    }
    final classLabel = l10n.teacherManageTargetClass;
    final titleLabel = l10n.teacherManageCopyTitle;
    var copied = 0;
    final ok = await teacherToolForm(
      context,
      title: l10n.teacherManageDuplicateTitle,
      fields: {
        classLabel: classes.first.id,
        titleLabel: '${_data?.assignment['title'] ?? ''}',
      },
      choices: {
        classLabel: {for (final c in classes) c.id: c.name},
      },
      validate: (v) => (v[titleLabel] ?? '').trim().isEmpty
          ? l10n.teacherAssignmentEditInvalid
          : null,
      submit: (v) async {
        final r = await _cubit.duplicate(
          classId: v[classLabel]!,
          title: v[titleLabel],
        );
        copied = r.valueOrNull ?? 0;
        return r;
      },
    );
    if (ok && mounted) {
      teacherClassSnack(context, l10n.teacherManageDuplicatedToast(copied));
    }
  }

  Future<void> _zero() async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await teacherConfirmSheet(
      context,
      title: l10n.teacherManageZeroConfirm(
        _data?.zeroCandidates(DateTime.now()) ?? 0,
      ),
      message: l10n.teacherManageZeroMessage,
      confirmLabel: l10n.teacherManageZeroAction,
      cancelLabel: l10n.cancel,
      danger: true,
    );
    if (!ok || !mounted) return;
    _report(
      await _cubit.zeroGrades(),
      (r) => l10n.teacherManageZeroToast(r.affected.length),
    );
  }

  Future<void> _undoZero(RosterRow row) async {
    final l10n = AppLocalizations.of(context)!;
    _report(
      await _cubit.undoZero(row.studentId),
      (_) => l10n.teacherManageUndoZeroToast,
    );
  }

  Future<void> _menu() async {
    final l10n = AppLocalizations.of(context)!;
    final data = _data;
    if (data == null) return;
    final now = DateTime.now();
    final a = data.assignment;
    final write = _canWrite;
    final published = data.published;
    final submitted = data.roster?.count('submitted');
    // Chỉ cho thu hồi khi chưa ai nộp (tránh ẩn bài đã làm)
    final canUnpublish = write && published && submitted == 0;
    final kind = '${data.ref['kind'] ?? _kindOf(a)}';
    final closed = assignmentClosed({...a, ...data.ref}, now);
    final action = await showTeacherManageMenu(
      context,
      title: l10n.teacherManageMenuTitle,
      items: [
        if (write)
          TeacherManageMenuItem(
            'edit',
            Icons.edit_outlined,
            l10n.teacherAssignmentEdit,
          ),
        TeacherManageMenuItem(
          'tests',
          Icons.rule_rounded,
          l10n.teacherAssignmentTestcases,
        ),
        if (published) ...[
          TeacherManageMenuItem(
            'info',
            Icons.description_outlined,
            l10n.teacherAssignmentStatement,
          ),
          TeacherManageMenuItem(
            'submissions',
            Icons.history_rounded,
            l10n.teacherAssignmentSubmissionList,
          ),
        ],
        if (write && published) ...[
          TeacherManageMenuItem(
            'extend',
            Icons.schedule_rounded,
            l10n.teacherManageExtendAll,
            subtitle: l10n.teacherManageExtendAllHint,
          ),
          if (closed)
            TeacherManageMenuItem(
              'reopen',
              Icons.lock_open_rounded,
              l10n.teacherManageReopen,
              subtitle: l10n.teacherManageReopenHint,
            )
          else
            TeacherManageMenuItem(
              'close',
              Icons.lock_outline_rounded,
              l10n.teacherManageClose,
              subtitle: l10n.teacherManageCloseHint,
            ),
          if (kind == 'code')
            TeacherManageMenuItem(
              'regrade',
              Icons.replay_rounded,
              l10n.teacherManageRegrade,
              subtitle: l10n.teacherManageRegradeHint,
            ),
        ],
        if (write)
          TeacherManageMenuItem(
            'duplicate',
            Icons.copy_rounded,
            l10n.teacherManageDuplicate,
            subtitle: l10n.teacherManageDuplicateHint,
          ),
        // Nút "Cho 0 điểm" = đã hết cửa sổ nộp bài && can_write (như web)
        if (write && assignmentZeroGradeAllowed({...a, ...data.ref}, now))
          TeacherManageMenuItem(
            'zero',
            Icons.close_rounded,
            l10n.teacherManageZero,
            subtitle: l10n.teacherManageZeroHint,
            danger: true,
          ),
        if (canUnpublish)
          TeacherManageMenuItem(
            'unpublish',
            Icons.visibility_off_outlined,
            l10n.teacherAssignmentUnpublishAction,
            danger: true,
          ),
      ],
    );
    if (!mounted || action == null) return;
    switch (action) {
      case 'edit':
        await _push(TeacherAssignmentEditor(api: _api, initial: a));
      case 'tests':
        _records(tests: true);
      case 'submissions':
        _records(tests: false);
      case 'info':
        await teacherPush<void>(
          context,
          Scaffold(
            appBar: AppBar(title: Text(l10n.teacherAssignmentStatement)),
            body: ListView(
              padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
              children: _info(context, a),
            ),
          ),
        );
      case 'extend':
        await _extendAll();
      case 'close':
        await _close();
      case 'reopen':
        await _reopen();
      case 'regrade':
        await _regrade();
      case 'duplicate':
        await _duplicate();
      case 'zero':
        await _zero();
      case 'unpublish':
        await mutate('unpublish');
    }
  }

  static String _kindOf(Map<String, dynamic> a) {
    final langs = (a['language'] as List? ?? const []).map((e) => '$e');
    if (langs.contains('json')) return 'multiple_choice';
    if (langs.contains('text')) return 'essay';
    return 'code';
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<TeacherAssignmentDetailCubit, TeacherAssignmentDetailState>(
        builder: _content,
      );

  Widget _content(BuildContext context, TeacherAssignmentDetailState state) {
    final l10n = AppLocalizations.of(context)!;
    final data = state.data;
    final now = DateTime.now();
    final roster = data?.roster;
    final remindable =
        roster?.items.where((r) => r.remindable(now)).length ?? 0;
    final awaiting = roster?.count(RosterState.awaiting) ?? 0;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.teacherAssignmentDetailTitle),
        actions: [
          if (data != null)
            IconButton(
              tooltip: l10n.teacherClassMoreActions,
              onPressed: busy ? null : _menu,
              icon: const Icon(Icons.more_horiz_rounded),
            ),
        ],
      ),
      body: TeacherLoadView<TeacherAssignmentDetailData>(
        state: state.load,
        onRetry: _cubit.load,
        builder: (context, d) => d.published
            ? _manageBody(context, d, now)
            : ListView(
                padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
                children: [
                  _header(context, d, now),
                  ..._info(context, d.assignment),
                ],
              ),
      ),
      bottomNavigationBar: data == null || !_canWrite
          ? null
          : !data.published
          ? _bottom(
              FilledButton(
                onPressed: busy ? null : () => mutate('publish'),
                child: Text(l10n.teacherAssignmentPublish),
              ),
            )
          : roster == null
          ? null
          : _bottom(
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const Key('remind_all'),
                      onPressed: busy || remindable == 0 ? null : _remind,
                      child: Text(l10n.teacherManageRemindAll(remindable)),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: FilledButton(
                      key: const Key('finalize_open'),
                      onPressed: busy || awaiting == 0 ? null : _finalize,
                      child: Text(l10n.teacherManageFinalizeCount(awaiting)),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _bottom(Widget child) => SafeArea(
    top: false,
    child: Padding(padding: const EdgeInsets.all(AppSpacing.lg), child: child),
  );

  String _statusLabel(AppLocalizations l10n, String status) => switch (status) {
    'scheduled' => l10n.teacherManageStatusScheduled,
    'closed' => l10n.teacherAssignmentsClosed,
    'past_due' => l10n.teacherManageStatusPastDue,
    _ => l10n.teacherAssignmentsOpen,
  };

  Widget _header(
    BuildContext context,
    TeacherAssignmentDetailData d,
    DateTime now,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final a = d.assignment;
    final ref = d.ref;
    final status = '${ref['status'] ?? ''}';
    final (label, tone) = status.isEmpty
        ? teacherAssignmentState(l10n, a)
        : (
            _statusLabel(l10n, status),
            status == 'open' ? TeacherTone.success : TeacherTone.neutral,
          );
    final end = DateTime.tryParse('${ref['end_time'] ?? a['end_time']}');
    final kind = '${ref['kind'] ?? _kindOf(a)}';
    final overline = [
      '${ref['class_name'] ?? a['class_name'] ?? ''}',
      switch (kind) {
        'multiple_choice' => l10n.teacherManageKindQuiz,
        'essay' => l10n.teacherManageKindEssay,
        _ => l10n.teacherManageKindCode,
      },
      if (end != null) l10n.teacherAssignmentsDue(teacherManageTime(end)),
    ].where((s) => s.isNotEmpty).join(' · ');
    return TeacherDetailHeader(
      overline: overline,
      title: '${a['title'] ?? ''}',
      status: TeacherStatus(label, tone: tone),
    );
  }

  Widget _manageBody(
    BuildContext context,
    TeacherAssignmentDetailData d,
    DateTime now,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final roster = d.roster;
    final stats = d.stats;
    final pendingExt = d.extensions?.where((r) => r.pending).length;
    final avg = stats?.averageScore;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _header(context, d, now),
        TeacherSection(
          children: [
            TeacherInlineStats(
              items: [
                (
                  roster == null
                      ? '–'
                      : '${roster.count('submitted')}/${roster.count('all')}',
                  l10n.teacherAssignmentSubmitted,
                ),
                (
                  avg == null ? '–' : teacherManageScore10(avg),
                  l10n.teacherAssignmentAvgScore,
                ),
                (
                  roster == null
                      ? '–'
                      : '${roster.count(RosterState.awaiting)}',
                  l10n.teacherManageAwaiting,
                ),
                (
                  pendingExt == null ? '–' : '$pendingExt',
                  l10n.teacherManageExtensionCount,
                ),
              ],
            ),
          ],
        ),
        if (!_canWrite)
          TeacherNote(
            text: l10n.teacherManageReadOnly,
            icon: Icons.lock_outline,
          ),
        TabBar(
          controller: _tabs,
          tabs: [
            Tab(text: l10n.teacherManageTabStudents),
            Tab(text: l10n.teacherManageTabStats),
            Tab(text: l10n.teacherManageTabExtensions),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabs,
            children: [
              _rosterTab(context, d, now),
              stats == null
                  ? teacherManageTabError(d.statsFailure!, _refresh)
                  : TeacherAssignmentStatsView(
                      stats: stats,
                      canWrite: _canWrite,
                      now: now,
                      onRemind: busy ? null : _remind,
                    ),
              d.extensions == null
                  ? teacherManageTabError(d.extensionsFailure!, _refresh)
                  : TeacherExtensionRequestsView(
                      requests: d.extensions!,
                      canWrite: _canWrite && !busy,
                      onDecide: _decide,
                    ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _rosterTab(
    BuildContext context,
    TeacherAssignmentDetailData d,
    DateTime now,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final roster = d.roster;
    if (roster == null) {
      return teacherManageTabError(d.rosterFailure!, _refresh);
    }
    if (roster.items.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [Text(l10n.teacherManageRosterEmpty)],
      );
    }
    final write = _canWrite && !busy;
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      children: [
        TeacherSection(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          children: [
            for (final row in roster.items)
              TeacherRosterTile(
                row: row,
                canWrite: write,
                now: now,
                onOpen: () => _openSubmission(row),
                onRemind: () => _remind(row.studentId),
                onUndoZero: () => _undoZero(row),
                onExtension: () => _tabs.animateTo(2),
              ),
          ],
        ),
      ],
    );
  }

  List<Widget> _info(BuildContext context, Map<String, dynamic> a) {
    final l10n = AppLocalizations.of(context)!;
    final end = DateTime.tryParse('${a['end_time']}');
    return [
      TeacherSection(
        children: [
          TeacherKeyValue(
            l10n.teacherAssignmentFieldDeadline,
            end == null
                ? l10n.teacherAssignmentNoDeadline
                : DateFormat('dd/MM/yyyy · HH:mm').format(end.toLocal()),
          ),
          TeacherKeyValue(
            l10n.teacherAssignmentLate,
            a['allow_late_submission'] == true
                ? l10n.teacherAssignmentLateValue(
                    '${a['late_penalty_percent'] ?? 0}',
                  )
                : l10n.teacherAssignmentDisallow,
          ),
          TeacherKeyValue(
            l10n.teacherAssignmentLanguage,
            (a['language'] as List? ?? const [])
                .map((e) => teacherLanguageLabel('$e'))
                .join(', '),
          ),
          TeacherKeyValue(
            l10n.teacherAssignmentFieldDifficulty,
            teacherAssignmentDifficulty(l10n, a['difficulty']),
          ),
        ],
      ),
      TeacherSection(
        title: l10n.teacherAssignmentStatement,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: SelectableText('${a['description'] ?? ''}'),
          ),
        ],
      ),
    ];
  }
}
