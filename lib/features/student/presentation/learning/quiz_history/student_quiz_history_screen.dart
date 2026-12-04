import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/presentation/attendance/child_records_common.dart';
import 'package:study/features/student/bloc/quiz_history/quiz_history_cubit.dart';
import 'package:study/features/student/data/models/quiz_progress.dart';
import 'package:study/features/student/data/quiz_history/quiz_history_repository.dart';
import 'package:study/features/student/presentation/learning/quiz_result_screen.dart';
import 'package:study/features/student/presentation/learning/quiz_screen.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Mở lịch sử làm quiz (Tài khoản → Học tập).
Future<void> openStudentQuizHistory(BuildContext context) =>
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const StudentQuizHistoryScreen()),
    );

/// "Lịch sử làm quiz": nhóm theo tháng, lọc Tất cả/Chính thức/Luyện tập,
/// "Xem thêm" theo trang, kéo xuống tải lại. Lượt đã nộp → màn kết quả,
/// lượt đang làm → mở lại quiz để làm tiếp.
class StudentQuizHistoryScreen extends StatelessWidget {
  const StudentQuizHistoryScreen({super.key, this.repository, this.clock});

  /// Inject cho test; mặc định dựng từ Dio trong DI.
  final QuizHistoryRepository? repository;

  /// Giờ hiện tại để hiện "hôm nay" và bỏ năm của năm nay (test cố định).
  final DateTime Function()? clock;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => QuizHistoryCubit(
        repository ?? QuizHistoryRepository(diContainer<Dio>()),
      )..load(),
      child: _HistoryView(clock: clock ?? DateTime.now),
    );
  }
}

class _HistoryView extends StatelessWidget {
  const _HistoryView({required this.clock});

  final DateTime Function() clock;

  Future<void> _open(BuildContext context, QuizHistoryItem item) async {
    final cubit = context.read<QuizHistoryCubit>();
    // Màn kết quả tự tải chi tiết lượt (tôn trọng answers_hidden) nên chỉ
    // cần điểm % để vẽ trước; số câu đúng/tổng lấy lại từ chi tiết.
    final screen = item.isInProgress
        ? QuizScreen(quizId: item.quizId, title: item.quizTitle)
        : QuizResultScreen(
            title: item.quizTitle,
            correct: 0,
            total: 0,
            score: item.percentage ?? 0,
            quizId: item.quizId,
            attemptId: item.id,
            timeSpentSeconds: item.timeSpentSeconds ?? 0,
          );
    await Navigator.of(
      context,
    ).push<void>(MaterialPageRoute<void>(builder: (_) => screen));
    // Có thể vừa nộp/làm lại → tải lại để hiện lượt mới
    if (!cubit.isClosed) await cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: Text(l10n.studentQuizHistoryTitle),
        centerTitle: false,
        backgroundColor: cs.surface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
      ),
      body: BlocBuilder<QuizHistoryCubit, QuizHistoryState>(
        builder: (context, state) {
          final cubit = context.read<QuizHistoryCubit>();
          return RefreshIndicator(
            onRefresh: cubit.load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: AppSpacing.xl),
              children: _content(context, state, cubit, l10n),
            ),
          );
        },
      ),
    );
  }

  List<Widget> _content(
    BuildContext context,
    QuizHistoryState state,
    QuizHistoryCubit cubit,
    AppLocalizations l10n,
  ) {
    if (state.isLoading && state.items.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    if (state.status == QuizHistoryStatus.failure && state.items.isEmpty) {
      return [
        AppStateView(
          key: const Key('student_quiz_history_error'),
          icon: Icons.info_outline_rounded,
          isError: true,
          title: l10n.studentQuizHistoryErrorTitle,
          message: l10n.studentQuizHistoryErrorBody,
          actionLabel: l10n.studentQuizHistoryRetry,
          onAction: cubit.load,
        ),
      ];
    }
    if (state.items.isEmpty) {
      return [
        AppStateView(
          key: const Key('student_quiz_history_empty'),
          icon: Icons.task_alt_rounded,
          title: l10n.studentQuizHistoryEmptyTitle,
          message: l10n.studentQuizHistoryEmptyBody,
        ),
      ];
    }
    final visible = state.visibleItems;
    final now = clock();
    return [
      _FilterBar(selected: state.filter, onSelected: cubit.changeFilter),
      if (state.failure != null && !state.failedOnLoadMore)
        ChildRecordsStaleBanner(onRetry: cubit.load),
      if (visible.isEmpty)
        ChildRecordsEmpty(
          key: const Key('student_quiz_history_empty_filtered'),
          message: l10n.studentQuizHistoryEmptyFiltered,
          icon: Icons.filter_alt_off_outlined,
        )
      else
        for (final group in _groupByMonth(visible)) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              0,
            ),
            child: AppSectionTitle(_monthLabel(l10n, group.first.shownAt, now)),
          ),
          AppRowGroup(
            surface: false,
            children: [
              for (final item in group)
                _AttemptRow(
                  key: Key('student_quiz_history_${item.id}'),
                  item: item,
                  now: now,
                  onTap: () => _open(context, item),
                ),
            ],
          ),
        ],
      if (state.failure != null && state.failedOnLoadMore)
        Center(
          child: TextButton(
            key: const Key('student_quiz_history_load_more_retry'),
            onPressed: cubit.loadMore,
            child: Text(l10n.studentQuizHistoryLoadMoreFailed),
          ),
        )
      else if (state.hasMore)
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          child: OutlinedButton(
            key: const Key('student_quiz_history_load_more'),
            onPressed: state.loadingMore ? null : cubit.loadMore,
            child: state.loadingMore
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.studentQuizHistoryLoadMore),
          ),
        ),
    ];
  }

  // Danh sách đã mới nhất trước → gom các lượt liền nhau cùng tháng
  static List<List<QuizHistoryItem>> _groupByMonth(
    List<QuizHistoryItem> items,
  ) {
    final groups = <List<QuizHistoryItem>>[];
    for (final item in items) {
      final at = item.shownAt;
      final last = groups.isEmpty ? null : groups.last.first.shownAt;
      if (last != null && last.year == at.year && last.month == at.month) {
        groups.last.add(item);
      } else {
        groups.add([item]);
      }
    }
    return groups;
  }

  static String _monthLabel(AppLocalizations l10n, DateTime at, DateTime now) {
    final pattern = at.year == now.year ? 'MMMM' : 'MMMM, yyyy';
    final text = DateFormat(pattern, l10n.localeName).format(at);
    return text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
  }
}

/// Lọc theo mode: một dòng chip cuộn ngang.
class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.selected, required this.onSelected});

  final QuizHistoryFilter selected;
  final ValueChanged<QuizHistoryFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          for (final filter in QuizHistoryFilter.values) ...[
            ChoiceChip(
              key: Key('student_quiz_history_filter_${filter.name}'),
              label: Text(switch (filter) {
                QuizHistoryFilter.all => l10n.studentQuizHistoryFilterAll,
                QuizHistoryFilter.official =>
                  l10n.studentQuizHistoryFilterOfficial,
                QuizHistoryFilter.practice =>
                  l10n.studentQuizHistoryFilterPractice,
              }),
              selected: filter == selected,
              onSelected: (_) => onSelected(filter),
            ),
            AppSpacing.hGap8,
          ],
        ],
      ),
    );
  }
}

/// Dòng phẳng: vạch màu trạng thái · tên quiz + khoá · bài · giờ · thời
/// gian làm · bên phải % và trạng thái.
class _AttemptRow extends StatelessWidget {
  const _AttemptRow({
    super.key,
    required this.item,
    required this.now,
    required this.onTap,
  });

  final QuizHistoryItem item;
  final DateTime now;
  final VoidCallback onTap;

  (String, ChildRecordsTone)? _status(AppLocalizations l10n) {
    if (item.isInProgress) {
      return (l10n.studentQuizHistoryInProgress, ChildRecordsTone.warning);
    }
    if (item.mode == QuizAttemptMode.practice) {
      return (l10n.studentQuizHistoryFilterPractice, ChildRecordsTone.neutral);
    }
    return switch (item.isPassed) {
      true => (l10n.studentQuizHistoryPassed, ChildRecordsTone.success),
      false => (l10n.studentQuizHistoryFailed, ChildRecordsTone.danger),
      null => null,
    };
  }

  String _subtitle(AppLocalizations l10n) {
    final at = item.shownAt;
    final hm = DateFormat('HH:mm', l10n.localeName).format(at);
    final today =
        at.year == now.year && at.month == now.month && at.day == now.day;
    final spent = item.isInProgress ? null : item.timeSpentSeconds;
    return [
      item.courseTitle ?? l10n.studentQuizHistoryStandalone,
      ?item.lessonTitle,
      today
          ? l10n.studentQuizHistoryToday(hm)
          : '${DateFormat('dd/MM', l10n.localeName).format(at)} $hm',
      if (spent != null && spent > 0)
        spent < 60
            ? l10n.studentQuizHistorySeconds(spent)
            : l10n.studentQuizHistoryMinutes((spent / 60).round()),
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final status = _status(l10n);
    final percent = item.percentage;
    final score = item.isInProgress || percent == null
        ? '—'
        : '${percent.round()}%';
    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 3,
                  decoration: BoxDecoration(
                    color: status == null
                        ? cs.outlineVariant
                        : childRecordsToneDotColor(context, status.$2),
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                ),
                AppSpacing.hGap12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        item.quizTitle.isEmpty
                            ? l10n.studentQuizHistoryTitle
                            : item.quizTitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: tt.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        _subtitle(l10n),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: tt.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                AppSpacing.hGap8,
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      score,
                      style: tt.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (status != null)
                      ChildRecordsStatus(
                        label: status.$1,
                        tone: status.$2,
                        trailing: true,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
