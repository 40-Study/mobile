import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/features/teacher/data/class_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_elements.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/app_list_row.dart';

/// Một lượt nộp bài code bài học (ExerciseSubmissionResponseDTO).
class TeacherExerciseSubmission {
  TeacherExerciseSubmission(Map<String, dynamic> raw)
    : id = '${raw['id'] ?? ''}',
      studentName = '${teacherMap(raw['student'])['full_name'] ?? ''}'.trim(),
      language = '${raw['language'] ?? ''}',
      code = '${raw['code'] ?? ''}',
      verdict = '${raw['verdict'] ?? ''}'.toLowerCase(),
      passed = (raw['test_cases_passed'] as num?)?.toInt() ?? 0,
      total = (raw['total_test_cases'] as num?)?.toInt() ?? 0,
      timeMs = (raw['execution_time_ms'] as num?)?.toInt(),
      memoryKb = (raw['memory_used_kb'] as num?)?.toInt(),
      error = (raw['error_message'] as String?)?.trim(),
      createdAt = DateTime.tryParse('${raw['created_at'] ?? ''}')?.toLocal();
  final String id, studentName, language, code, verdict;
  final int passed, total;
  final int? timeMs, memoryKb;
  final String? error;
  final DateTime? createdAt;

  String name(AppLocalizations l10n) =>
      studentName.isEmpty ? l10n.teacherStudentFallbackName : studentName;
}

/// Nhãn + tone cho verdict bài code (BE lưu chữ thường: wrong_answer…).
(String, TeacherTone) teacherExerciseVerdict(
  AppLocalizations l10n,
  String verdict,
) => switch (verdict) {
  'accepted' => (
    l10n.teacherExerciseManageVerdictAccepted,
    TeacherTone.success,
  ),
  'wrong_answer' => (
    l10n.teacherExerciseManageVerdictWrong,
    TeacherTone.danger,
  ),
  'time_limit_exceeded' ||
  'time_limit' => (l10n.teacherExerciseManageVerdictTime, TeacherTone.warning),
  'memory_limit_exceeded' || 'memory_limit' => (
    l10n.teacherExerciseManageVerdictMemory,
    TeacherTone.warning,
  ),
  'compilation_error' => (
    l10n.teacherExerciseManageVerdictCompile,
    TeacherTone.danger,
  ),
  'runtime_error' => (
    l10n.teacherExerciseManageVerdictRuntime,
    TeacherTone.danger,
  ),
  'pending' ||
  'judging' => (l10n.teacherExerciseManageVerdictPending, TeacherTone.primary),
  'system_error' => (
    l10n.teacherExerciseManageVerdictSystem,
    TeacherTone.neutral,
  ),
  _ => (l10n.teacherExerciseManageVerdictOther, TeacherTone.neutral),
};

String _when(DateTime? at) =>
    at == null ? '–' : DateFormat('dd/MM HH:mm').format(at);

/// Tab "Bài nộp": GET /exercises/:id/submissions (mọi học viên, mới nhất trước),
/// 20 lượt/trang, cuộn gần cuối thì tải trang sau.
class TeacherExerciseSubmissionsTab extends StatefulWidget {
  const TeacherExerciseSubmissionsTab({
    super.key,
    required this.api,
    required this.exerciseId,
  });
  final TeacherApi api;
  final String exerciseId;
  static const pageSize = 20;
  @override
  State<TeacherExerciseSubmissionsTab> createState() =>
      _TeacherExerciseSubmissionsTabState();
}

class _TeacherExerciseSubmissionsTabState
    extends State<TeacherExerciseSubmissionsTab>
    with AutomaticKeepAliveClientMixin {
  final _items = <TeacherExerciseSubmission>[];
  int _page = 0;
  int? _total;
  bool _loading = false;
  Object? _error;

  bool get _hasMore => _total == null || _items.length < _total!;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _next();
  }

  Future<void> _next() async {
    if (_loading || !_hasMore) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final raw = await widget.api.get(
        '/exercises/${widget.exerciseId}/submissions',
        query: {
          'page': _page + 1,
          'page_size': TeacherExerciseSubmissionsTab.pageSize,
        },
      );
      // Envelope lồng: {message, data: {data: [...], total, page, page_size}}
      final body = teacherMap(raw);
      final rows = teacherList(body['data']);
      if (!mounted) return;
      setState(() {
        _page++;
        _items.addAll(rows.map(TeacherExerciseSubmission.new));
        _total = (body['total'] as num?)?.toInt() ?? _items.length;
        // Trang rỗng mà total còn lớn hơn → dừng, tránh gọi lặp.
        if (rows.isEmpty) _total = _items.length;
      });
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    if (_items.isEmpty) {
      if (_error != null) {
        return TeacherErrorView(error: _error!, onRetry: _next);
      }
      if (_loading || _total == null) {
        return const Center(child: CircularProgressIndicator());
      }
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l10n.teacherExerciseManageNoSubmissions,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.metrics.extentAfter < 300) _next();
        return false;
      },
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        itemCount: _items.length + 2,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                0,
              ),
              child: Text(
                l10n.teacherExerciseManageSubmissionCount(_total ?? 0),
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              ),
            );
          }
          if (index == _items.length + 1) {
            if (_error != null) {
              return TextButton(
                onPressed: _next,
                child: Text(l10n.tryAgainButton),
              );
            }
            return _loading
                ? const Padding(
                    padding: EdgeInsets.all(AppSpacing.lg),
                    child: Center(child: CircularProgressIndicator()),
                  )
                : const SizedBox.shrink();
          }
          final s = _items[index - 1];
          final (label, tone) = teacherExerciseVerdict(l10n, s.verdict);
          return Column(
            children: [
              if (index > 1) const Divider(height: 1),
              AppListRow(
                key: Key('teacher_exercise_submission_${s.id}'),
                leading: TeacherClassAvatar(s.name(l10n)),
                title: s.name(l10n),
                subtitle: [
                  _when(s.createdAt),
                  if (s.language.isNotEmpty) teacherLanguageLabel(s.language),
                  l10n.teacherExerciseManageTests(s.passed, s.total),
                ].join(' · '),
                trailing: TeacherStatus(label, tone: tone),
                onTap: () => teacherPush<void>(
                  context,
                  TeacherExerciseSubmissionDetail(submission: s),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Chi tiết một lượt nộp bài code: kết quả, thời gian chạy, code chỉ đọc.
class TeacherExerciseSubmissionDetail extends StatelessWidget {
  const TeacherExerciseSubmissionDetail({super.key, required this.submission});
  final TeacherExerciseSubmission submission;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final s = submission;
    final (label, _) = teacherExerciseVerdict(l10n, s.verdict);
    final run = [
      if (s.timeMs != null) '${s.timeMs} ms',
      if (s.memoryKb != null)
        s.memoryKb! >= 1024
            ? '${(s.memoryKb! / 1024).toStringAsFixed(1)} MB'
            : '${s.memoryKb} KB',
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.teacherExerciseManageSubmissionTitle(s.name(l10n))),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Column(
              children: [
                TeacherKeyValue(
                  l10n.teacherExerciseManageStudent,
                  s.name(l10n),
                ),
                TeacherKeyValue(
                  l10n.teacherExerciseManageResult,
                  [
                    label,
                    l10n.teacherExerciseManageTests(s.passed, s.total),
                  ].join(' · '),
                ),
                if (run.isNotEmpty)
                  TeacherKeyValue(
                    l10n.teacherExerciseManageRun,
                    run.join(' · '),
                  ),
                if (s.language.isNotEmpty)
                  TeacherKeyValue(
                    l10n.teacherExerciseManageLanguage,
                    teacherLanguageLabel(s.language),
                  ),
                TeacherKeyValue(
                  l10n.teacherExerciseManageSubmittedAt,
                  _when(s.createdAt),
                ),
              ],
            ),
          ),
          if ((s.error ?? '').isNotEmpty)
            TeacherSection(
              title: l10n.teacherExerciseManageErrorOutput,
              children: [_Code(s.error!)],
            ),
          TeacherSection(
            title: l10n.teacherSubmissionCode,
            children: [_Code(s.code)],
          ),
        ],
      ),
    );
  }
}

class _Code extends StatelessWidget {
  const _Code(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    // 'monospace' không có trên iOS → fallback font mono của hệ thống
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(
      fontFamily: 'monospace',
      fontFamilyFallback: const ['Menlo', 'Roboto Mono', 'Courier New'],
      height: 1.5,
    );
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: AppSpacing.xs),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: AppRadius.borderMd,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SelectableText(text, style: style),
      ),
    );
  }
}
