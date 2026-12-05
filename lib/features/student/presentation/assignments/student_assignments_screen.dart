import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/bloc/assignments/student_assignments_cubit.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/features/student/presentation/assignments/assignment_text.dart';
import 'package:study/features/student/presentation/home/widgets/assignment_item.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';
import 'package:study/utils/network_failure_text.dart';

/// Toàn bộ bài tập lớp theo trạng thái: cần làm / quá hạn / đã nộp / đã chấm.
class StudentAssignmentsScreen extends StatefulWidget {
  const StudentAssignmentsScreen({
    super.key,
    this.onOpenAssignment,
    this.initialAssignmentId,
  });

  final String? initialAssignmentId;

  /// Mở chi tiết; null = không làm gì (test).
  final void Function(BuildContext, StudentAssignment)? onOpenAssignment;

  @override
  State<StudentAssignmentsScreen> createState() =>
      _StudentAssignmentsScreenState();

  static const tabs = [
    StudentAssignmentStatus.todo,
    StudentAssignmentStatus.overdue,
    StudentAssignmentStatus.submitted,
    StudentAssignmentStatus.graded,
  ];
}

class _StudentAssignmentsScreenState extends State<StudentAssignmentsScreen> {
  bool _openedInitial = false;
  static const tabs = StudentAssignmentsScreen.tabs;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Response có thể về trước khi BlocListener được gắn vào màn mới.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _openInitial(context, context.read<StudentAssignmentsCubit>().state);
      }
    });
  }

  void _openInitial(BuildContext context, StudentAssignmentsState state) {
    if (_openedInitial || state.status != StudentAssignmentsStatus.success) {
      return;
    }
    _openedInitial = true;
    final id = widget.initialAssignmentId;
    if (id == null) return;
    for (final assignment in state.items) {
      if (assignment.id == id) {
        widget.onOpenAssignment?.call(context, assignment);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<StudentAssignmentsCubit, StudentAssignmentsState>(
      listener: _openInitial,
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
              StudentAssignmentsStatus.loading => const _LoadingView(),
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
                      onTap: (a) => widget.onOpenAssignment?.call(context, a),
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
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        // Luôn kéo được để làm mới kể cả khi rỗng
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(
          top: AppSpacing.sm,
          bottom: AppSpacing.xl + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          if (refreshFailure != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.wifi_off_rounded,
                    size: AppIconSize.sm,
                    color: cs.error,
                  ),
                  AppSpacing.hGap8,
                  Expanded(
                    child: Text(
                      key: const Key('assignments_refresh_error'),
                      '${l10n.studentAssignmentsLoadFailed}: '
                      '${failureText(l10n, refreshFailure!)}',
                      style: tt.bodySmall?.copyWith(color: cs.error),
                    ),
                  ),
                ],
              ),
            ),
          if (items.isEmpty)
            AppStateView(
              icon: Icons.assignment_outlined,
              title: l10n.studentAssignmentsEmptyTab,
            )
          else
            AppRowGroup(
              surface: false,
              children: [
                for (final a in items)
                  AssignmentItem(
                    assignment: a,
                    now: now,
                    onTap: () => onTap(a),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.md,
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Khung xương khi đang tải danh sách.
class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: AppSpacing.paddingLg,
      children: [
        for (var i = 0; i < 6; i++) ...[
          const Row(
            children: [
              AppSkeleton(
                width: AppIconSize.avatar,
                height: AppIconSize.avatar,
                radius: AppRadius.md,
              ),
              AppSpacing.hGap12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppSkeleton(height: AppSpacing.md),
                    AppSpacing.vGap8,
                    AppSkeleton(width: AppSpacing.section * 2, height: 10),
                  ],
                ),
              ),
            ],
          ),
          AppSpacing.vGap24,
        ],
      ],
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
    return SingleChildScrollView(
      padding: AppSpacing.paddingXl,
      child: Column(
        children: [
          AppStateView(
            icon: Icons.cloud_off_rounded,
            isError: true,
            title: l10n.studentAssignmentsLoadFailed,
            message: f == null ? null : failureText(l10n, f),
          ),
          AppButton(
            key: const Key('assignments_retry'),
            label: l10n.tryAgainButton,
            expand: false,
            variant: AppButtonVariant.secondary,
            onPressed: onRetry,
          ),
        ],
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
