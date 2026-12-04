import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/features/teacher/data/assignment_todo_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_assignment_detail.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

String _day(DateTime? d) => d == null ? '' : DateFormat('dd/MM').format(d);
String _clock(DateTime? d) =>
    d == null ? '' : DateFormat('HH:mm dd/MM').format(d);

/// Tóm tắt nhóm cho dòng "Việc bài tập" ở Hôm nay (chỉ các nhóm tính badge).
String teacherTodoSummary(AppLocalizations l10n, TeacherTodoCount c) => [
  if (c.extensions > 0) l10n.teacherTodoSumExtensions(c.extensions),
  if (c.overdue > 0) l10n.teacherTodoSumOverdue(c.overdue),
  if (c.awaiting > 0) l10n.teacherTodoSumAwaiting(c.awaiting),
  if (c.stuck > 0) l10n.teacherTodoSumStuck(c.stuck),
].join(' · ');

/// Việc bài tập (GET /teacher/assignments/todo): 6 nhóm, nhóm rỗng thì ẩn,
/// nút cuối dòng là việc nhanh (gia hạn, chốt điểm, nhắc nộp, chấm lại).
class TeacherAssignmentTodoScreen extends StatefulWidget {
  const TeacherAssignmentTodoScreen({
    super.key,
    this.api,
    this.organizationId,
    this.onCounts,
  });
  final TeacherApi? api;

  /// Tổ chức đang chọn; null = cá nhân (không hỏi scope=org).
  final String? organizationId;

  /// Báo số mới (scope me) sau mỗi lần tải để badge menu/Hôm nay khớp ngay,
  /// không chờ cache 30 giây của /todo/count.
  final ValueChanged<TeacherTodoCount>? onCounts;
  @override
  State<TeacherAssignmentTodoScreen> createState() =>
      _TeacherAssignmentTodoScreenState();
}

class _TeacherAssignmentTodoScreenState
    extends State<TeacherAssignmentTodoScreen> {
  late final TeacherApi _api = widget.api ?? TeacherApi();
  int _revision = 0;
  bool _busy = false;
  TeacherTodoScope _scope = TeacherTodoScope.me;

  /// null = chưa hỏi; chỉ true khi BE trả 200 cho scope=org (chủ tổ chức).
  bool? _orgAllowed;

  void _reload() => setState(() => _revision++);

  Future<TeacherAssignmentTodo> _load() async {
    if (_orgAllowed == null) {
      if (widget.organizationId == null) {
        _orgAllowed = false;
      } else {
        // BE trả 403 cho người không phải chủ → ẩn "Cả tổ chức"
        try {
          final c = await teacherAssignmentTodoCount(
            _api,
            scope: TeacherTodoScope.org,
          );
          _orgAllowed = c.orgBadgeCount != null;
        } catch (_) {
          _orgAllowed = false;
        }
      }
    }
    if (_orgAllowed != true) _scope = TeacherTodoScope.me;
    try {
      final todo = await teacherAssignmentTodo(_api, scope: _scope);
      if (todo.scope == TeacherTodoScope.me) widget.onCounts?.call(todo.counts);
      return todo;
    } on DioException catch (e) {
      // Mất quyền chủ tổ chức giữa chừng → quay về "Của tôi"
      if (_scope == TeacherTodoScope.org && e.response?.statusCode == 403) {
        _orgAllowed = false;
        _scope = TeacherTodoScope.me;
        final todo = await teacherAssignmentTodo(_api);
        widget.onCounts?.call(todo.counts);
        return todo;
      }
      rethrow;
    }
  }

  void _toast(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  /// Chạy việc nhanh: khoá nút, báo lỗi theo mã BE, xong thì tải lại + badge.
  Future<void> _run(Future<String?> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final message = await action();
      if (!mounted) return;
      if (message != null) {
        _toast(message);
        _revision++;
      }
    } catch (e) {
      if (mounted) {
        _toast(teacherErrorMessage(e, l10n: AppLocalizations.of(context)));
        // Lỗi kiểu "đã xử lý" nghĩa là dữ liệu đã cũ → tải lại
        _revision++;
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _open(String assignmentId, {bool canWrite = true}) async {
    await teacherPush<void>(
      context,
      TeacherAssignmentDetail(api: _api, id: assignmentId, canWrite: canWrite),
    );
    if (mounted) _reload();
  }

  Future<void> _extension(TeacherTodoExtension e) async {
    final l10n = AppLocalizations.of(context)!;
    final decision = await showModalBottomSheet<(bool, String)>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => _ExtensionSheet(request: e),
    );
    if (decision == null || !mounted) return;
    final (approve, note) = decision;
    await _run(() async {
      await teacherDecideExtension(
        _api,
        e.requestId,
        approve: approve,
        note: note,
      );
      return approve
          ? l10n.teacherTodoExtApproved
          : l10n.teacherTodoExtRejected;
    });
  }

  Future<void> _finalize(TeacherTodoAssignment a) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed =
        await showModalBottomSheet<
          (TeacherFinalizeResult, TeacherFinalizeMode)
        >(
          context: context,
          showDragHandle: true,
          isScrollControlled: true,
          builder: (context) => _FinalizeSheet(api: _api, assignment: a),
        );
    if (confirmed == null || !mounted) return;
    await _run(() async {
      final (preview, mode) = confirmed;
      final ids = preview.studentIds;
      final result = await teacherFinalizeGrades(
        _api,
        a.id,
        mode: mode,
        dryRun: false,
        // BE nhận tối đa 500 id; vượt thì để BE tự chọn theo chế độ
        studentIds: ids.length <= 500 ? ids : null,
      );
      return l10n.teacherTodoFinalizeDone(result.finalized);
    });
  }

  Future<void> _remind(TeacherTodoAssignment a) => _run(() async {
    final l10n = AppLocalizations.of(context)!;
    final r = await teacherRemindAssignment(_api, a.id);
    return [
      l10n.teacherTodoRemindDone(r.reminded),
      if (r.skipped > 0) l10n.teacherTodoRemindSkipped(r.skipped),
    ].join(' · ');
  });

  Future<void> _regrade(TeacherTodoAssignment a) => _run(() async {
    final l10n = AppLocalizations.of(context)!;
    final r = await teacherRegradeAssignment(_api, a.id);
    return [
      l10n.teacherTodoRegradeDone(r.marked),
      if (!r.started) l10n.teacherTodoRegradeQueued,
      if (r.finalizedGrades > 0)
        l10n.teacherTodoRegradeFinalized(r.finalizedGrades),
    ].join(' ');
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.teacherTodoTitle)),
      body: Column(
        children: [
          if (_busy) const LinearProgressIndicator(minHeight: 3),
          Expanded(
            child: TeacherAsyncView<TeacherAssignmentTodo>(
              refreshToken: _revision,
              load: _load,
              builder: (context, todo) => RefreshIndicator(
                onRefresh: () async => _reload(),
                child: ListView(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                  children: [
                    if (_orgAllowed == true)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          AppSpacing.sm,
                          AppSpacing.lg,
                          0,
                        ),
                        child: SegmentedButton<TeacherTodoScope>(
                          key: const Key('teacher_todo_scope'),
                          showSelectedIcon: false,
                          segments: [
                            ButtonSegment(
                              value: TeacherTodoScope.me,
                              label: Text(l10n.teacherTodoScopeMe),
                            ),
                            ButtonSegment(
                              value: TeacherTodoScope.org,
                              label: Text(l10n.teacherTodoScopeOrg),
                            ),
                          ],
                          selected: {_scope},
                          onSelectionChanged: (s) => setState(() {
                            _scope = s.first;
                            _revision++;
                          }),
                        ),
                      ),
                    if (todo.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.xxl),
                        child: AppStateView(
                          key: const Key('teacher_todo_empty'),
                          icon: Icons.task_alt_rounded,
                          title: l10n.teacherTodoEmptyTitle,
                          message: l10n.teacherTodoEmptyText,
                        ),
                      )
                    else
                      ..._buckets(context, todo),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buckets(BuildContext context, TeacherAssignmentTodo todo) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    Widget action(String label, VoidCallback onTap, String key) => TextButton(
      key: Key(key),
      onPressed: _busy ? null : onTap,
      child: Text(label),
    );
    Widget icon(IconData data, Color color) => Icon(data, color: color);
    String join(List<String> parts) =>
        parts.where((p) => p.isNotEmpty).join(' · ');
    return [
      _Bucket(
        key: const Key('teacher_todo_extensions'),
        title: l10n.teacherTodoExtensions,
        bucket: todo.extensions,
        rows: [
          for (final e in todo.extensions.items)
            AppListRow(
              key: Key('teacher_todo_ext_${e.requestId}'),
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              leading: icon(Icons.more_time_rounded, cs.tertiary),
              title: l10n.teacherTodoExtensionTitle(
                e.studentName,
                _day(e.requestedUntil),
              ),
              subtitle: join([
                e.assignmentTitle,
                e.className,
                if (e.reason.isNotEmpty) '"${e.reason}"',
              ]),
              trailing: action(
                l10n.teacherTodoActionView,
                () => _extension(e),
                'teacher_todo_ext_action_${e.requestId}',
              ),
              onTap: () => _open(e.assignmentId),
            ),
        ],
      ),
      _Bucket(
        key: const Key('teacher_todo_awaiting'),
        title: l10n.teacherTodoAwaiting,
        bucket: todo.awaiting,
        rows: [
          for (final a in todo.awaiting.items)
            _row(
              a,
              'awaiting',
              icon(Icons.fact_check_outlined, cs.primary),
              join([
                a.className,
                if (a.awaitingCount > 0)
                  l10n.teacherTodoAwaitingSub(a.awaitingCount),
                if (a.manualCount > 0) l10n.teacherTodoManualSub(a.manualCount),
              ]),
              // Chỉ còn bài cần chấm tay thì chốt hàng loạt không làm được gì
              a.awaitingCount > 0
                  ? action(
                      l10n.teacherTodoActionFinalize,
                      () => _finalize(a),
                      'teacher_todo_finalize_${a.id}',
                    )
                  : null,
            ),
        ],
      ),
      _Bucket(
        key: const Key('teacher_todo_overdue'),
        title: l10n.teacherTodoOverdue,
        bucket: todo.overdue,
        rows: [
          for (final a in todo.overdue.items)
            _row(
              a,
              'overdue',
              icon(Icons.schedule_rounded, cs.error),
              join([
                a.className,
                if (a.endTime != null) l10n.teacherTodoDue(_day(a.endTime)),
                l10n.teacherTodoMissingSub(a.missingCount),
              ]),
              action(
                l10n.teacherTodoActionHandle,
                () => _open(a.id, canWrite: a.canWrite),
                'teacher_todo_handle_${a.id}',
              ),
            ),
        ],
      ),
      _Bucket(
        key: const Key('teacher_todo_due_soon'),
        title: l10n.teacherTodoDueSoon,
        bucket: todo.dueSoon,
        rows: [
          for (final a in todo.dueSoon.items)
            _row(
              a,
              'due_soon',
              icon(Icons.schedule_rounded, cs.tertiary),
              join([
                a.className,
                if (a.endTime != null) l10n.teacherTodoDue(_clock(a.endTime)),
                l10n.teacherTodoSubmittedSub(a.submittedCount, a.studentCount),
              ]),
              action(
                l10n.teacherTodoActionRemind,
                () => _remind(a),
                'teacher_todo_remind_${a.id}',
              ),
            ),
        ],
      ),
      _Bucket(
        key: const Key('teacher_todo_stuck'),
        title: l10n.teacherTodoStuck,
        bucket: todo.stuck,
        rows: [
          for (final a in todo.stuck.items)
            _row(
              a,
              'stuck',
              icon(Icons.sync_problem_rounded, cs.onSurfaceVariant),
              join([
                a.className,
                if (a.stuckCount > 0) l10n.teacherTodoStuckSub(a.stuckCount),
                if (a.judgeErrorCount > 0)
                  l10n.teacherTodoJudgeErrorSub(a.judgeErrorCount),
              ]),
              action(
                l10n.teacherTodoActionRegrade,
                () => _regrade(a),
                'teacher_todo_regrade_${a.id}',
              ),
            ),
        ],
      ),
      _Bucket(
        key: const Key('teacher_todo_unpublished'),
        title: l10n.teacherTodoUnpublished,
        bucket: todo.unpublished,
        rows: [
          for (final a in todo.unpublished.items)
            _row(
              a,
              'unpublished',
              icon(Icons.description_outlined, cs.onSurfaceVariant),
              join([
                a.className,
                a.status == 'scheduled' && a.startTime != null
                    ? l10n.teacherTodoScheduled(_clock(a.startTime))
                    : l10n.teacherTodoDraft,
              ]),
              null,
            ),
        ],
      ),
    ].where((b) => !b.bucket.isEmpty).toList();
  }

  Widget _row(
    TeacherTodoAssignment a,
    String group,
    Widget leading,
    String subtitle,
    Widget? quick,
  ) => AppListRow(
    key: Key('teacher_todo_${group}_${a.id}'),
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
    leading: leading,
    title: a.title,
    subtitle: subtitle,
    // Không có quyền ghi (vd quản trị xem cả tổ chức) → chỉ mở chi tiết
    trailing: a.canWrite ? quick : null,
    showChevron: !a.canWrite || quick == null,
    onTap: () => _open(a.id, canWrite: a.canWrite),
  );
}

/// Tiêu đề nhóm + số lượng (tổng thật) + các dòng; báo số mục bị cắt.
class _Bucket extends StatelessWidget {
  const _Bucket({
    super.key,
    required this.title,
    required this.bucket,
    required this.rows,
  });
  final String title;
  final TeacherTodoBucket<Object> bucket;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final hidden = bucket.count - bucket.items.length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text.rich(
            TextSpan(
              text: title,
              style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              children: [
                TextSpan(
                  text: '  ${bucket.count}',
                  style: tt.labelLarge?.copyWith(
                    color: cs.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          ...teacherDivided(context, rows),
          if (hidden > 0)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text(
                l10n.teacherTodoMore(hidden),
                style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              ),
            ),
        ],
      ),
    );
  }
}

/// Sheet duyệt / từ chối gia hạn; pop (true = duyệt / false = từ chối, ghi chú).
class _ExtensionSheet extends StatefulWidget {
  const _ExtensionSheet({required this.request});
  final TeacherTodoExtension request;

  @override
  State<_ExtensionSheet> createState() => _ExtensionSheetState();
}

class _ExtensionSheetState extends State<_ExtensionSheet> {
  // Controller sống theo sheet: không dispose khi sheet còn chạy hiệu ứng đóng
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final request = widget.request;
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.teacherTodoExtSheetTitle,
              style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.teacherTodoExtSheetMessage(
                request.studentName,
                request.assignmentTitle,
                _day(request.requestedUntil),
              ),
              style: tt.bodyMedium,
            ),
            if (request.reason.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                l10n.teacherTodoExtReason(request.reason),
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              key: const Key('teacher_todo_ext_note'),
              controller: _note,
              maxLength: 1000,
              minLines: 2,
              maxLines: 3,
              decoration: InputDecoration(labelText: l10n.teacherTodoExtNote),
            ),
            const SizedBox(height: 8),
            FilledButton(
              key: const Key('teacher_todo_ext_approve'),
              onPressed: () => Navigator.pop(context, (true, _note.text)),
              child: Text(l10n.teacherTodoExtApprove),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              key: const Key('teacher_todo_ext_reject'),
              style: OutlinedButton.styleFrom(foregroundColor: cs.error),
              onPressed: () => Navigator.pop(context, (false, _note.text)),
              child: Text(l10n.teacherTodoExtReject),
            ),
          ],
        ),
      ),
    );
  }
}

/// Sheet chốt điểm: chọn chế độ → xem trước (dry_run) → xác nhận.
/// Pop (kết quả xem trước, chế độ) khi bấm chốt.
class _FinalizeSheet extends StatefulWidget {
  const _FinalizeSheet({required this.api, required this.assignment});
  final TeacherApi api;
  final TeacherTodoAssignment assignment;

  @override
  State<_FinalizeSheet> createState() => _FinalizeSheetState();
}

class _FinalizeSheetState extends State<_FinalizeSheet> {
  // Mặc định accepted như BE/web: không lỡ chốt điểm thấp của bài chưa đạt
  TeacherFinalizeMode _mode = TeacherFinalizeMode.accepted;
  late Future<TeacherFinalizeResult> _preview = _load();

  Future<TeacherFinalizeResult> _load() => teacherFinalizeGrades(
    widget.api,
    widget.assignment.id,
    mode: _mode,
    dryRun: true,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.teacherTodoFinalizeTitle,
              style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w900),
            ),
            Text(
              widget.assignment.title,
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            SegmentedButton<TeacherFinalizeMode>(
              key: const Key('teacher_todo_finalize_mode'),
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: TeacherFinalizeMode.accepted,
                  label: Text(l10n.teacherTodoFinalizeModeAccepted),
                ),
                ButtonSegment(
                  value: TeacherFinalizeMode.autoGraded,
                  label: Text(l10n.teacherTodoFinalizeModeAuto),
                ),
              ],
              selected: {_mode},
              onSelectionChanged: (s) => setState(() {
                _mode = s.first;
                _preview = _load();
              }),
            ),
            const SizedBox(height: 12),
            FutureBuilder<TeacherFinalizeResult>(
              future: _preview,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const Padding(
                    padding: EdgeInsets.all(AppSpacing.md),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (snap.hasError) {
                  return TeacherErrorView(
                    error: snap.error!,
                    onRetry: () => setState(() => _preview = _load()),
                  );
                }
                final r = snap.data!;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (r.items.isEmpty)
                      Text(
                        l10n.teacherTodoFinalizeNone,
                        key: const Key('teacher_todo_finalize_none'),
                      )
                    else ...[
                      Text(
                        l10n.teacherTodoFinalizePreview(r.items.length),
                        key: const Key('teacher_todo_finalize_preview'),
                        style: tt.titleSmall,
                      ),
                      if (r.keptManual > 0)
                        Text(l10n.teacherTodoFinalizeKept(r.keptManual)),
                    ],
                    if (r.skipped > 0)
                      Text(
                        l10n.teacherTodoFinalizeSkipped(r.skipped),
                        style: tt.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    const SizedBox(height: 16),
                    FilledButton(
                      key: const Key('teacher_todo_finalize_confirm'),
                      onPressed: r.items.isEmpty
                          ? null
                          : () => Navigator.pop(context, (r, _mode)),
                      child: Text(l10n.teacherTodoFinalizeConfirm),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.cancel),
            ),
          ],
        ),
      ),
    );
  }
}
