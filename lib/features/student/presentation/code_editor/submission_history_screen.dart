import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/data/submissions/code_languages.dart';
import 'package:study/features/student/data/submissions/code_submission_locator.dart';
import 'package:study/features/student/data/submissions/code_submission_models.dart';
import 'package:study/features/student/data/submissions/code_submission_repository.dart';
import 'package:study/features/student/presentation/code_editor/cubit/submission_history_cubit.dart';
import 'package:study/features/student/presentation/code_editor/lesson_submission_detail_screen.dart';
import 'package:study/features/student/presentation/code_editor/open_code_editor.dart';
import 'package:study/features/student/presentation/code_editor/widgets/code_text.dart';
import 'package:study/features/student/presentation/code_editor/widgets/code_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Lịch sử nộp bài tập lớp hoặc bài tập trong bài học (theo [target]).
/// Pop trả về lần nộp chọn "Mở trong editor".
class SubmissionHistoryScreen extends StatefulWidget {
  const SubmissionHistoryScreen({
    super.key,
    this.assignmentId,
    this.target,
    this.exerciseTitle,
    this.passPercentage,
    this.repository,
  }) : assert(assignmentId != null || target != null);

  /// Cách gọi cũ cho bài tập lớp; tương đương [AssignmentCodeTarget].
  final String? assignmentId;
  final CodeTarget? target;

  /// Bài học: tên bài + ngưỡng đạt hiện ở dòng đầu danh sách.
  final String? exerciseTitle;
  final int? passPercentage;
  final CodeSubmissionRepository? repository;

  @override
  State<SubmissionHistoryScreen> createState() =>
      _SubmissionHistoryScreenState();
}

class _SubmissionHistoryScreenState extends State<SubmissionHistoryScreen> {
  late final CodeTarget _target =
      widget.target ?? AssignmentCodeTarget(widget.assignmentId!);
  late final CodeSubmissionRepository _repo =
      widget.repository ?? codeSubmissionRepository();
  late final SubmissionHistoryCubit _cubit = SubmissionHistoryCubit(
    _repo,
    _target,
    passPercentage: widget.passPercentage,
  )..load();

  bool get _isLesson => _target is LessonCodeTarget;

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _open(CodeJudgeResult r) async {
    final picked = _isLesson
        ? await Navigator.of(context).push<CodeJudgeResult>(
            MaterialPageRoute(
              builder: (_) => LessonSubmissionDetailScreen(result: r),
            ),
          )
        : await openSubmissionCode(
            context,
            result: r,
            repository: _repo,
            assignmentId: switch (_target) {
              AssignmentCodeTarget(:final assignmentId) => assignmentId,
              _ => null,
            },
          );
    if (picked != null && mounted) Navigator.of(context).pop(picked);
  }

  // Cuộn gần cuối → tải trang kế (bài học)
  bool _onScroll(ScrollNotification n) {
    if (n.metrics.extentAfter < 200) _cubit.loadMore();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: context.surfaceBg,
      appBar: AppBar(title: Text(l10n.studentCodeHistoryTitle)),
      body: BlocBuilder<SubmissionHistoryCubit, SubmissionHistoryState>(
        bloc: _cubit,
        builder: (context, state) {
          if (state.status == SubmissionHistoryStatus.loading &&
              state.items.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == SubmissionHistoryStatus.failure &&
              state.items.isEmpty) {
            return AppStateView(
              icon: Icons.cloud_off_rounded,
              title: l10n.codeError(state.failure!),
              actionLabel: l10n.tryAgainButton,
              onAction: _cubit.load,
              isError: true,
            );
          }
          if (state.items.isEmpty) {
            if (_isLesson) {
              return AppStateView(
                key: const Key('lesson_history_empty'),
                icon: Icons.code_rounded,
                title: l10n.studentCodeHistoryEmpty,
                message: l10n.lessonCodeHistoryEmptyText,
              );
            }
            return AppStateView(
              icon: Icons.code_rounded,
              title: l10n.studentCodeHistoryEmpty,
              actionLabel: l10n.studentCodeStartWork,
              onAction: () => Navigator.of(context).maybePop(),
            );
          }
          if (_isLesson) return _lessonList(context, state);
          final best = state.bestScore;
          return RefreshIndicator(
            onRefresh: _cubit.load,
            child: ListView.separated(
              key: const Key('submission_history'),
              padding: const EdgeInsets.only(bottom: AppSpacing.xl),
              itemCount: state.items.length + 1,
              separatorBuilder: (_, i) => i == 0
                  ? const SizedBox.shrink()
                  : const Divider(height: 1, indent: AppSpacing.lg),
              itemBuilder: (context, i) {
                if (i == 0) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.lg,
                      AppSpacing.lg,
                      AppSpacing.md,
                    ),
                    child: Wrap(
                      spacing: AppSpacing.xxl,
                      runSpacing: AppSpacing.md,
                      children: [
                        CodeInlineStat(
                          value: best == null ? '—' : '$best',
                          label: l10n.studentCodeHistoryBest,
                          big: true,
                        ),
                        CodeInlineStat(
                          value: '${state.items.length}',
                          label: l10n.studentCodeHistoryCount,
                          big: true,
                        ),
                      ],
                    ),
                  );
                }
                final r = state.items[i - 1];
                return _HistoryRow(result: r, onTap: () => _open(r));
              },
            ),
          );
        },
      ),
    );
  }

  Widget _lessonList(BuildContext context, SubmissionHistoryState state) {
    final l10n = AppLocalizations.of(context)!;
    final title = widget.exerciseTitle;
    final pct = widget.passPercentage;
    final header = [
      if (title != null && title.isNotEmpty) title,
      if (pct != null) l10n.lessonCodeHistoryPassRule(pct),
    ].join(' · ');
    final hasHeader = header.isNotEmpty;
    // Dòng cuối: đang tải trang kế / lỗi tải trang kế (bấm thử lại)
    final hasFooter = state.loadingMore || state.moreFailure != null;
    final offset = hasHeader ? 1 : 0;
    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: RefreshIndicator(
        onRefresh: _cubit.load,
        child: ListView.separated(
          key: const Key('lesson_submission_history'),
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: AppSpacing.xl),
          itemCount: offset + state.items.length + (hasFooter ? 1 : 0),
          separatorBuilder: (_, i) => i < offset
              ? const SizedBox.shrink()
              : const Divider(height: 1, indent: AppSpacing.lg),
          itemBuilder: (context, i) {
            if (i < offset) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.sm,
                ),
                child: Text(
                  header,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              );
            }
            final k = i - offset;
            if (k == state.items.length) {
              if (state.loadingMore) {
                return const Padding(
                  padding: EdgeInsets.all(AppSpacing.lg),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              return TextButton(
                key: const Key('lesson_history_retry_more'),
                onPressed: _cubit.loadMore,
                child: Text(l10n.tryAgainButton),
              );
            }
            final r = state.items[k];
            return _LessonHistoryRow(result: r, onTap: () => _open(r));
          },
        ),
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.result, required this.onTap});

  final CodeJudgeResult result;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final r = result;
    final at = r.createdAt;
    final graded = r.verdict.isFinal && r.total > 0;
    final sub = [
      codeLanguageLabel(r.language),
      if (graded) l10n.studentCodeHistoryTests(r.passed, r.total),
      if (r.isLate && r.latePenaltyPercent > 0)
        l10n.studentCodeHistoryLate(r.latePenaltyPercent),
    ].join(' · ');
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              if (at != null)
                SizedBox(
                  width: 52,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        formatCodeClock(at),
                        style: tt.labelLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${at.day.toString().padLeft(2, '0')}/'
                        '${at.month.toString().padLeft(2, '0')}',
                        style: tt.labelSmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              AppSpacing.hGap12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.codeVerdict(r.verdict),
                      style: tt.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: codeVerdictColor(context, r.verdict),
                      ),
                    ),
                    Text(
                      sub,
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Text(
                graded ? '${r.score}' : '—',
                style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w900),
              ),
              Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dòng lịch sử bài học: verdict, giờ · ngôn ngữ · số test đúng, % bên phải.
class _LessonHistoryRow extends StatelessWidget {
  const _LessonHistoryRow({required this.result, required this.onTap});

  final CodeJudgeResult result;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final r = result;
    final at = r.createdAt;
    final graded = r.verdict.isFinal && r.total > 0;
    final sub = [
      if (at != null) formatCodeDateTime(at),
      codeLanguageLabel(r.language),
      if (graded) l10n.studentCodeHistoryTests(r.passed, r.total),
    ].join(' · ');
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.codeVerdict(r.verdict),
                      style: tt.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: codeVerdictColor(context, r.verdict),
                      ),
                    ),
                    Text(
                      sub,
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              AppSpacing.hGap8,
              Text(
                graded ? '${r.score}%' : '—',
                style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w900),
              ),
              Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
