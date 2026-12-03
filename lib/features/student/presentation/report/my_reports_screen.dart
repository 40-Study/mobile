import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/bloc/reports/my_reports_cubit.dart';
import 'package:study/features/student/data/reports/report_models.dart';
import 'package:study/features/student/data/reports/reports_repository.dart';
import 'package:study/features/student/presentation/report/report_labels.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';
import 'package:study/utils/network_failure_text.dart';

/// Ngày ngắn: cùng năm → dd/MM, khác năm → dd/MM/yyyy.
String reportShortDate(DateTime? date, {DateTime? now}) {
  if (date == null) return '';
  final today = now ?? DateTime.now();
  return DateFormat(
    date.year == today.year ? 'dd/MM' : 'dd/MM/yyyy',
  ).format(date);
}

String _failureText(AppLocalizations l10n, Failure? failure) =>
    switch (failure) {
      final NetworkFailure f => networkFailureText(l10n, f),
      _ => l10n.studentMyReportsLoadFailed,
    };

/// Cài đặt → Báo cáo của tôi (GET /reports/my).
class MyReportsScreen extends StatelessWidget {
  const MyReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MyReportsCubit(diContainer<ReportsRepository>())..load(),
      child: const _MyReportsView(),
    );
  }
}

class _MyReportsView extends StatelessWidget {
  const _MyReportsView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(title: Text(l10n.studentMyReportsTitle)),
      body: BlocBuilder<MyReportsCubit, MyReportsState>(
        builder: (context, state) {
          final cubit = context.read<MyReportsCubit>();
          if (state.items.isEmpty) {
            return switch (state.status) {
              MyReportsStatus.initial || MyReportsStatus.loading =>
                const Center(child: CircularProgressIndicator(strokeWidth: 2)),
              MyReportsStatus.failure => _Scrollable(
                child: AppStateView(
                  icon: Icons.cloud_off_rounded,
                  title: _failureText(l10n, state.failure),
                  actionLabel: l10n.tryAgainButton,
                  onAction: cubit.load,
                  isError: true,
                ),
              ),
              MyReportsStatus.success => RefreshIndicator(
                onRefresh: cubit.load,
                child: _Scrollable(
                  child: AppStateView(
                    icon: Icons.flag_outlined,
                    title: l10n.studentMyReportsEmpty,
                  ),
                ),
              ),
            };
          }
          final count = state.items.length + (state.hasMore ? 1 : 0);
          return RefreshIndicator(
            onRefresh: cubit.load,
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: AppSpacing.xl),
              itemCount: count,
              separatorBuilder: (_, _) =>
                  const Divider(height: 1, indent: AppSpacing.lg),
              itemBuilder: (context, index) {
                if (index >= state.items.length) {
                  if (state.moreFailed) {
                    return Center(
                      child: TextButton(
                        onPressed: cubit.loadMore,
                        child: Text(l10n.tryAgainButton),
                      ),
                    );
                  }
                  // Fetch next page sau frame, tránh emit trong build
                  WidgetsBinding.instance.addPostFrameCallback(
                    (_) => cubit.loadMore(),
                  );
                  return const Padding(
                    padding: EdgeInsets.all(AppSpacing.lg),
                    child: Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  );
                }
                return _ReportRow(report: state.items[index]);
              },
            ),
          );
        },
      ),
    );
  }
}

class _ReportRow extends StatelessWidget {
  const _ReportRow({required this.report});

  final StudentReport report;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final reason = report.reason;
    final sub = [
      if (reason != null) reportReasonLabel(l10n, reason),
      reportShortDate(report.createdAt),
    ].where((s) => s.isNotEmpty).join(' · ');
    return AppListRow(
      key: ValueKey('my-report-${report.id}'),
      title: reportTypeLabel(l10n, report.type),
      subtitle: sub,
      showChevron: false,
      trailing: Text(
        reportStatusLabel(l10n, report.status),
        style: tt.labelMedium?.copyWith(
          color: reportStatusColor(context, report.status),
          fontWeight: FontWeight.w700,
        ),
      ),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ReportDetailScreen(report: report),
        ),
      ),
    );
  }
}

/// Chi tiết báo cáo (GET /reports/:id) + phản hồi của quản trị nếu có.
class ReportDetailScreen extends StatelessWidget {
  const ReportDetailScreen({super.key, required this.report});

  final StudentReport report;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ReportDetailCubit(diContainer<ReportsRepository>(), initial: report)
            ..load(report.id),
      child: const _ReportDetailView(),
    );
  }
}

class _ReportDetailView extends StatelessWidget {
  const _ReportDetailView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(title: Text(l10n.studentReportDetailTitle)),
      body: BlocBuilder<ReportDetailCubit, ReportDetailState>(
        builder: (context, state) {
          final report = state.report;
          if (report == null) {
            return state.status == ReportDetailStatus.failure
                ? _Scrollable(
                    child: AppStateView(
                      icon: Icons.cloud_off_rounded,
                      title: _failureText(l10n, state.failure),
                      isError: true,
                    ),
                  )
                : const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  );
          }
          final reason = report.reason;
          final description = report.description;
          final notes = report.adminNotes;
          final date = report.createdAt;
          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.xl,
            ),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      l10n.studentReportSentOn(
                        reportTypeLabel(l10n, report.type),
                        date == null
                            ? ''
                            : DateFormat('dd/MM/yyyy').format(date),
                      ),
                      style: tt.titleMedium,
                    ),
                  ),
                  AppSpacing.hGap8,
                  Text(
                    reportStatusLabel(l10n, report.status),
                    style: tt.labelLarge?.copyWith(
                      color: reportStatusColor(context, report.status),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              AppSpacing.vGap12,
              const Divider(height: 1),
              _KeyValue(
                label: l10n.studentReportReasonLabel,
                value: reason == null
                    ? l10n.studentReportTypeUnknown
                    : reportReasonLabel(l10n, reason),
              ),
              if (description != null) ...[
                const Divider(height: 1),
                _KeyValue(
                  label: l10n.studentReportDescriptionShort,
                  value: description,
                ),
              ],
              if (notes != null) ...[
                AppSpacing.vGap16,
                AppSectionTitle(l10n.studentReportAdminReply),
                AppSpacing.vGap8,
                Text(notes, style: tt.bodyMedium),
                if (report.resolvedAt case final at?) ...[
                  AppSpacing.vGap4,
                  Text(
                    l10n.studentReportHandledOn(
                      DateFormat('dd/MM/yyyy').format(at),
                    ),
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
              ],
            ],
          );
        },
      ),
    );
  }
}

class _KeyValue extends StatelessWidget {
  const _KeyValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
          AppSpacing.hGap12,
          Expanded(flex: 3, child: Text(value, style: tt.bodyMedium)),
        ],
      ),
    );
  }
}

/// Trạng thái trống/lỗi vẫn kéo-làm-mới và cuộn được khi chữ to.
class _Scrollable extends StatelessWidget {
  const _Scrollable({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight),
        child: Center(child: child),
      ),
    ),
  );
}
