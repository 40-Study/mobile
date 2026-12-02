import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/bloc/home/parent_home_bloc.dart';
import 'package:study/features/parent/bloc/home/parent_home_event.dart';
import 'package:study/features/parent/bloc/home/parent_home_state.dart';
import 'package:study/features/parent/bloc/parent_load_error.dart';
import 'package:study/features/parent/data/models/models.dart';
import 'package:study/features/parent/presentation/absence/child_absence_form_screen.dart';
import 'package:study/features/parent/presentation/attendance/child_records_common.dart';
import 'package:study/features/parent/presentation/children/open_manage_children.dart';
import 'package:study/features/parent/presentation/home/widgets/widgets.dart';
import 'package:study/features/parent/presentation/insights/open_parent_insights.dart';
import 'package:study/features/parent/presentation/learning/homework/parent_homework_detail_screen.dart';
import 'package:study/features/parent/presentation/learning/homework/parent_homework_screen.dart';
import 'package:study/features/parent/presentation/payment/order_detail/parent_order_detail_screen.dart';
import 'package:study/features/parent/presentation/widgets/parent_api_error_message.dart';
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Trang chủ phụ huynh: Cần xử lý · Hôm nay · Tuần này.
///
/// Header (lời chào + chọn con) do ParentTopBar của shell vẽ.
class ParentHomeScreen extends StatefulWidget {
  const ParentHomeScreen({super.key, this.onNavigateToSchedule});

  /// Chuyển sang tab Lịch học của shell.
  final VoidCallback? onNavigateToSchedule;

  @override
  State<ParentHomeScreen> createState() => _ParentHomeScreenState();
}

class _ParentHomeScreenState extends State<ParentHomeScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ParentHomeBloc>().add(const ParentHomeStarted());
  }

  Future<void> _refresh() async {
    final bloc = context.read<ParentHomeBloc>()
      ..add(const ParentHomeRefreshed());
    await bloc.stream.firstWhere(
      (s) => s is ParentHomeSuccess || s is ParentHomeFailure,
    );
  }

  void _retry(ParentHomeSection section) =>
      context.read<ParentHomeBloc>().add(ParentHomeSectionRetried(section));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<ParentHomeBloc, ParentHomeState>(
          builder: (context, state) => switch (state) {
            ParentHomeInitial() || ParentHomeLoading() => const _HomeLoading(),
            ParentHomeFailure(:final error) => AppStateView(
              icon: Icons.cloud_off_rounded,
              title: AppLocalizations.of(context)!.parentHomeLoadFailedTitle,
              message: _loadErrorText(context, error),
              actionLabel: AppLocalizations.of(context)!.tryAgainButton,
              isError: true,
              onAction: () => context.read<ParentHomeBloc>().add(
                const ParentHomeRefreshed(),
              ),
            ),
            final ParentHomeSuccess s => RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
                children: _successChildren(context, s),
              ),
            ),
          },
        ),
      ),
    );
  }

  List<Widget> _successChildren(BuildContext context, ParentHomeSuccess s) {
    final l10n = AppLocalizations.of(context)!;
    final syncError = s.childrenSyncFailure == null
        ? null
        : HomeInlineError(
            message: l10n.parentHomeChildrenSyncFailed,
            onRetry: () =>
                context.read<ParentHomeBloc>().add(const ParentHomeRefreshed()),
          );

    if (s.children.isEmpty) {
      return [
        ?syncError,
        ParentNoChildView(onLinkChild: () => openManageChildren(context)),
      ];
    }

    final allChildren = s.selectedChildId == null;
    return [
      ?syncError,
      HomeTodoSection(
        alerts: s.alerts,
        status: s.alertsStatus,
        errorMessage: _sectionErrorText(context, s.alertsErrorMessage),
        showChildName: allChildren,
        childNameOf: (a) => _childName(l10n, s, a),
        onRetry: () => _retry(ParentHomeSection.alerts),
        onAlertTap: (a) => _alertAction(context, s, a),
        extras: _extras(context, s, allChildren),
      ),
      HomeTodaySection(
        schedules: s.schedules,
        children: s.children,
        status: s.schedulesStatus,
        errorMessage: _sectionErrorText(context, s.schedulesErrorMessage),
        showChildName: allChildren,
        onRetry: () => _retry(ParentHomeSection.schedules),
        onViewSchedule: widget.onNavigateToSchedule,
      ),
      // "Cả nhà" không có Tuần này
      if (!allChildren)
        HomeWeekSection(
          analytics: s.analytics,
          status: s.analyticsStatus,
          errorMessage: _sectionErrorText(context, s.analyticsErrorMessage),
          attendance: s.weekAttendance,
          onRetry: () => _retry(ParentHomeSection.analytics),
          onViewInsights: () =>
              openParentInsights(context, initialTab: ParentInsightsTab.scores),
        ),
    ];
  }

  // Buổi vắng chưa xin phép → form điền sẵn; đơn chờ trả → chi tiết đơn
  List<HomeTodoExtra> _extras(
    BuildContext context,
    ParentHomeSuccess s,
    bool allChildren,
  ) {
    final l10n = AppLocalizations.of(context)!;
    String? nameOf(String childId) => allChildren
        ? s.children.where((c) => c.id == childId).firstOrNull?.name
        : null;
    return [
      for (final a in s.absenceTodos)
        HomeTodoExtra(
          key: Key('home_absence_${a.record.id}'),
          title: [
            l10n.parentP2AttendanceAbsent,
            a.record.className ?? l10n.parentP2UnknownClass,
            if (a.record.date != null) formatChildShortDay(a.record.date!),
          ].join(' · '),
          status: l10n.parentAttendanceNotExcused,
          tier: ParentAlertTier.emergency,
          childName: nameOf(a.childId),
          onTap: () => openChildAbsenceForm(
            context,
            childId: a.childId,
            initialClassId: a.record.classId,
            initialDate: a.record.date,
          ),
        ),
      for (final o in s.pendingOrders)
        HomeTodoExtra(
          key: Key('home_order_${o.id}'),
          title: o.courseTitle ?? o.orderNumber,
          status: l10n.parentPaySectionPending,
          tier: ParentAlertTier.dueToday,
          childName: nameOf(o.childId),
          onTap: () => Navigator.of(context).push<void>(
            parentScopedRoute(
              context,
              (_) => ParentOrderDetailScreen(
                order: o,
                repository: diContainer<ParentPaymentRepository>(),
              ),
            ),
          ),
        ),
    ];
  }

  String _childName(
    AppLocalizations l10n,
    ParentHomeSuccess s,
    ParentAlertItem alert,
  ) {
    final id = alert.childId;
    final byId = id == null
        ? null
        : s.children.where((c) => c.id == id).firstOrNull?.name;
    if (byId != null && byId.isNotEmpty) return byId;
    if (alert.childName.isNotEmpty) return alert.childName;
    return l10n.parentChildDefaultName;
  }

  /// Màn đích theo loại việc; null = chưa có màn phù hợp.
  VoidCallback? _alertAction(
    BuildContext context,
    ParentHomeSuccess s,
    ParentAlertItem alert,
  ) {
    final childId = alert.childId ?? s.selectedChildId;
    void push(WidgetBuilder builder) =>
        Navigator.of(context).push<void>(parentScopedRoute(context, builder));
    // Chưa preset bộ lọc: API filter của màn Bài tập đang đổi
    void openOverdueList() =>
        push((_) => ParentHomeworkScreen(initialChildId: childId));

    // List chưa tải đủ → mở danh sách bài quá hạn
    if (alert.partialNotice != null) return openOverdueList;
    switch (alert.type) {
      case ParentAlertType.overdue:
        final id = alert.targetId;
        if (id == null || id.isEmpty) return openOverdueList;
        return () => push(
          (_) => ParentHomeworkDetailScreen(homeworkId: id, childId: childId),
        );
      case ParentAlertType.scheduleChange:
      case ParentAlertType.dueToday:
      case ParentAlertType.upcomingExam:
        return widget.onNavigateToSchedule;
      case ParentAlertType.announcement:
        return null;
    }
  }
}

// Map lỗi bloc sang câu l10n cho Trang chủ
String _loadErrorText(BuildContext context, ParentLoadError error) {
  final l10n = AppLocalizations.of(context)!;
  return parentLoadErrorMessage(
    l10n,
    error,
    unknown: l10n.parentLoadErrorHomeUnknown,
  );
}

String? _sectionErrorText(BuildContext context, ParentLoadError? error) =>
    error == null ? null : _loadErrorText(context, error);

class _HomeLoading extends StatelessWidget {
  const _HomeLoading();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.only(top: AppSpacing.md),
      children: const [
        HomeSkeletonRow(),
        HomeSkeletonRow(),
        HomeSkeletonRow(),
        HomeSkeletonRow(),
        HomeSkeletonRow(),
        HomeSkeletonRow(),
      ],
    );
  }
}
