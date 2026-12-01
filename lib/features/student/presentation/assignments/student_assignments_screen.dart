import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/bloc/assignments/student_assignments_cubit.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/features/student/presentation/assignments/assignment_text.dart';
import 'package:study/features/student/presentation/home/widgets/assignment_item.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/utils/network_failure_text.dart';

/// Toàn bộ bài tập lớp theo trạng thái: cần làm / quá hạn / đã nộp / đã chấm.
class StudentAssignmentsScreen extends StatelessWidget {
  const StudentAssignmentsScreen({super.key, this.onOpenAssignment});

  /// Mở chi tiết; null = không làm gì (test).
  final void Function(BuildContext, StudentAssignment)? onOpenAssignment;

  static const tabs = [
    StudentAssignmentStatus.todo,
    StudentAssignmentStatus.overdue,
    StudentAssignmentStatus.submitted,
    StudentAssignmentStatus.graded,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<StudentAssignmentsCubit, StudentAssignmentsState>(
      builder: (context, state) {
        final cubit = context.read<StudentAssignmentsCubit>();
        final now = cubit.now;
        return DefaultTabController(
          length: tabs.length,
          child: Scaffold(
            appBar: AppBar(
              title: Text(l10n.studentAssignmentsTitle),
              bottom: TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: [
                  for (final s in tabs)
                    Tab(
                      key: Key('assignments_tab_${s.name}'),
                      text: state.status == StudentAssignmentsStatus.success
                          ? l10n.studentAssignmentsTabLabel(
                              l10n.assignmentStatus(s),
                              state.byStatus(s, now).length,
                            )
                          : l10n.assignmentStatus(s),
                    ),
                ],
              ),
            ),
            body: switch (state.status) {
              StudentAssignmentsStatus.initial ||
              StudentAssignmentsStatus.loading => const Center(
                child: CircularProgressIndicator(),
              ),
              StudentAssignmentsStatus.failure => _ErrorView(
                failure: state.failure,
                onRetry: cubit.load,
              ),
              StudentAssignmentsStatus.success => TabBarView(
                children: [
                  for (final s in tabs)
                    _AssignmentTab(
                      items: state.byStatus(s, now),
                      now: now,
                      refreshFailure: state.failure,
                      onRefresh: cubit.load,
                      onTap: (a) => onOpenAssignment?.call(context, a),
                    ),
                ],
              ),
            },
          ),
        );
      },
    );
  }
}

class _AssignmentTab extends StatelessWidget {
  const _AssignmentTab({
    required this.items,
    required this.now,
    required this.refreshFailure,
    required this.onRefresh,
    required this.onTap,
  });

  final List<StudentAssignment> items;
  final DateTime now;
  final Failure? refreshFailure;
  final Future<void> Function() onRefresh;
  final void Function(StudentAssignment) onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        // Luôn kéo được để làm mới kể cả khi rỗng
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        children: [
          if (refreshFailure != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Text(
                key: const Key('assignments_refresh_error'),
                '${l10n.studentAssignmentsLoadFailed}: '
                '${failureText(l10n, refreshFailure!)}',
                style: TextStyle(color: cs.error),
              ),
            ),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xxl),
              child: Center(
                child: Text(
                  l10n.studentAssignmentsEmptyTab,
                  style: TextStyle(color: cs.onSurfaceVariant),
                ),
              ),
            )
          else
            for (final a in items) ...[
              AssignmentItem(assignment: a, now: now, onTap: () => onTap(a)),
              const Divider(height: 1),
            ],
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.failure, required this.onRetry});

  final Failure? failure;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final f = failure;
    return Center(
      child: Padding(
        padding: AppSpacing.paddingScreenAll,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            AppSpacing.vGap12,
            Text(
              l10n.studentAssignmentsLoadFailed,
              textAlign: TextAlign.center,
            ),
            if (f != null) ...[
              AppSpacing.vGap8,
              Text(failureText(l10n, f), textAlign: TextAlign.center),
            ],
            AppSpacing.vGap16,
            FilledButton(
              key: const Key('assignments_retry'),
              onPressed: onRetry,
              child: Text(l10n.tryAgainButton),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lỗi mạng/phiên → câu l10n; lỗi khác → câu chung, không show message server.
String failureText(AppLocalizations l10n, Failure failure) => switch (failure) {
  NetworkFailure() => networkFailureText(l10n, failure),
  UnauthorizedFailure() => l10n.studentSessionExpired,
  _ => l10n.errorUnknown,
};
