import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/features/teacher/data/class_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/presentation/classes/tools/assignment_format.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_assignment_editor.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_assignment_records.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_assignment_screen.dart'
    show teacherAssignmentState;
import 'package:study/features/teacher/presentation/classes/tools/teacher_submission_detail.dart';
import 'package:study/features/teacher/presentation/classes/tools/tool_form.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_elements.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

class _Detail {
  _Detail(this.a, this.submissions, this.error, this.roster);
  final Map<String, dynamic> a;

  /// null = không tải được bài nộp (xem [error]).
  final List<TeacherSubmission>? submissions;
  final Object? error;

  /// Sĩ số lớp; null = bài không gắn lớp hoặc tải lỗi.
  final List<Map<String, dynamic>>? roster;
  List<TeacherStudentSubmissions> get groups =>
      teacherGroupSubmissions(submissions ?? const []);
}

/// Chi tiết bài tập: nhãn–giá trị, đề bài, 3 bài nộp gần nhất; sửa/thu hồi trong ⋯.
class TeacherAssignmentDetail extends StatefulWidget {
  const TeacherAssignmentDetail({
    super.key,
    required this.api,
    required this.id,
    required this.canWrite,
  });
  final TeacherApi api;
  final String id;

  /// Quyền mặc định (vd. can_manage của lớp) khi BE chưa trả `can_write`.
  final bool canWrite;
  @override
  State<TeacherAssignmentDetail> createState() =>
      _TeacherAssignmentDetailState();
}

class _TeacherAssignmentDetailState extends State<TeacherAssignmentDetail> {
  int revision = 0;
  bool busy = false;
  _Detail? _data;

  /// GET /assignments/:id trả `can_write` phẳng; vắng field → theo
  /// `canWrite` truyền vào.
  bool get _canWrite => switch (_data?.a['can_write']) {
    final bool value => value,
    _ => widget.canWrite,
  };

  Future<_Detail> _load() async {
    final a = toolPayload(await widget.api.get('/assignments/${widget.id}'));
    List<TeacherSubmission>? subs;
    Object? error;
    List<Map<String, dynamic>>? roster;
    final classId = a['class_id']?.toString();
    // Lỗi tải bài nộp phải hiện ra, không giả làm "chưa có bài nộp"
    try {
      subs = (await toolPages(
        widget.api,
        '/submissions/assignment/${widget.id}',
        keys: const ['submissions'],
      )).map(TeacherSubmission.new).toList();
    } catch (e) {
      error = e;
    }
    if (classId != null && classId.isNotEmpty) {
      try {
        roster = await teacherAllPages(
          widget.api,
          '/classes/$classId/students',
          'students',
        );
      } catch (_) {}
    }
    final data = _Detail(a, subs, error, roster);
    if (mounted) setState(() => _data = data);
    return data;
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
    if (!ok || !mounted || busy) return;
    setState(() => busy = true);
    try {
      await widget.api.post('/assignments/${widget.id}/$action');
      if (mounted) {
        if (publish) {
          teacherClassSnack(context, l10n.teacherAssignmentPublishedToast);
        }
        setState(() => revision++);
      }
    } catch (e) {
      if (mounted)
        teacherClassSnack(context, teacherErrorMessage(e, l10n: l10n));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _push(Widget screen) async {
    await teacherPush<Object?>(context, screen);
    if (mounted) setState(() => revision++);
  }

  void _records({required bool tests}) => _push(
    TeacherAssignmentRecords(
      api: widget.api,
      id: widget.id,
      tests: tests,
      canWrite: tests && _canWrite,
      classId: _data?.a['class_id']?.toString(),
      assignmentTitle: '${_data?.a['title'] ?? ''}',
    ),
  );

  void _openSubmission(Map<String, dynamic> a, TeacherStudentSubmissions g) {
    final attempts = teacherSubmissionAttempts(g.attempts);
    _push(
      TeacherSubmissionDetail(
        api: widget.api,
        submissionId: g.latest.id,
        assignmentTitle: '${a['title'] ?? ''}',
        attempt: attempts[g.latest.id],
        studentName: g.studentName,
      ),
    );
  }

  void _menu(String action) => switch (action) {
    'edit' => _push(
      TeacherAssignmentEditor(api: widget.api, initial: _data?.a),
    ),
    'tests' => _records(tests: true),
    _ => mutate('unpublish'),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final data = _data;
    final published = data?.a['is_published'] == true;
    final subs = data?.submissions;
    // Chỉ cho thu hồi khi chưa ai nộp (tránh ẩn bài đã làm)
    final canUnpublish = _canWrite && published && subs != null && subs.isEmpty;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.teacherAssignmentDetailTitle),
        actions: [
          if (data != null)
            PopupMenuButton<String>(
              tooltip: l10n.teacherClassMoreActions,
              enabled: !busy,
              icon: const Icon(Icons.more_horiz_rounded),
              onSelected: _menu,
              itemBuilder: (context) => [
                if (_canWrite)
                  PopupMenuItem(
                    value: 'edit',
                    child: Text(l10n.teacherAssignmentEdit),
                  ),
                PopupMenuItem(
                  value: 'tests',
                  child: Text(l10n.teacherAssignmentTestcases),
                ),
                if (canUnpublish)
                  PopupMenuItem(
                    value: 'unpublish',
                    child: Text(
                      l10n.teacherAssignmentUnpublishAction,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
      body: TeacherAsyncView<_Detail>(
        refreshToken: revision,
        load: _load,
        builder: (context, d) => _body(context, d),
      ),
      bottomNavigationBar: data == null
          ? null
          : !published
          ? (_canWrite
                ? _bottom(
                    FilledButton(
                      onPressed: busy ? null : () => mutate('publish'),
                      child: Text(l10n.teacherAssignmentPublish),
                    ),
                  )
                : null)
          : subs == null
          ? null
          : _bottom(
              FilledButton(
                onPressed: () => _records(tests: false),
                child: Text(
                  l10n.teacherAssignmentViewSubmissions(data.groups.length),
                ),
              ),
            ),
    );
  }

  Widget _bottom(Widget child) => SafeArea(
    top: false,
    child: Padding(padding: const EdgeInsets.all(AppSpacing.lg), child: child),
  );

  Widget _body(BuildContext context, _Detail d) {
    final l10n = AppLocalizations.of(context)!;
    final a = d.a;
    final (label, tone) = teacherAssignmentState(l10n, a);
    final end = DateTime.tryParse('${a['end_time']}');
    final subs = d.submissions;
    final groups = d.groups;
    // Điểm TB theo lần nộp mới nhất của mỗi học sinh
    final graded = groups
        .map((g) => g.latest)
        .where((s) => !s.pending)
        .toList();
    final avg = graded.isEmpty
        ? null
        : graded.map((s) => s.score).reduce((x, y) => x + y) / graded.length;
    final missing = d.roster == null
        ? null
        : teacherStudentsWithoutSubmission(d.roster!, groups);
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      children: [
        TeacherDetailHeader(
          title: '${a['title'] ?? ''}',
          status: TeacherStatus(label, tone: tone),
        ),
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
        if (a['is_published'] == true && subs == null)
          TeacherSection(
            title: l10n.teacherAssignmentSubmissions,
            children: [
              TeacherErrorView(
                error: d.error!,
                onRetry: () => setState(() => revision++),
              ),
            ],
          ),
        if (a['is_published'] == true && subs != null)
          TeacherSection(
            title: l10n.teacherAssignmentSubmissions,
            actionLabel: subs.isEmpty && (missing ?? const []).isEmpty
                ? null
                : l10n.all,
            onAction: () => _records(tests: false),
            children: [
              TeacherInlineStats(
                items: [
                  (
                    d.roster == null
                        ? '${groups.length}'
                        : '${groups.length}/${d.roster!.length}',
                    l10n.teacherAssignmentSubmitted,
                  ),
                  if (missing != null)
                    ('${missing.length}', l10n.teacherAssignmentNotSubmitted),
                  if (avg != null)
                    ('${avg.round()}', l10n.teacherAssignmentAvgScore),
                ],
              ),
              for (final g in groups.take(3))
                TeacherSubmissionRow(
                  submission: g.latest,
                  attempt: g.count,
                  attemptCount: g.count,
                  bestScore: g.best,
                  onTap: () => _openSubmission(a, g),
                ),
            ],
          ),
      ],
    );
  }
}
