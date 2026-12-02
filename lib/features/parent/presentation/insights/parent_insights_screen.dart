import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/bloc/ai_report/child_ai_report_cubit.dart';
import 'package:study/features/parent/bloc/analytics/child_focus_cubit.dart';
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_cubit.dart';
import 'package:study/features/parent/bloc/insights_inbox/family_insights_inbox_bloc.dart';
import 'package:study/features/parent/bloc/insights_inbox/family_insights_inbox_event.dart';
import 'package:study/features/parent/presentation/insights/open_parent_insights.dart';
import 'package:study/features/parent/presentation/insights/tabs/insights_report_tab.dart';
import 'package:study/features/parent/presentation/insights/tabs/insights_scores_tab.dart';
import 'package:study/features/parent/presentation/insights/tabs/insights_time_tab.dart';
import 'package:study/features/parent/presentation/insights/tabs/insights_weekly_tab.dart';
import 'package:study/features/parent/presentation/insights/widgets/insights_ui.dart';
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';
import 'package:study/features/parent/repository/family_insights_repository.dart';
import 'package:study/features/parent/repository/family_insights_repository_impl.dart';
import 'package:study/features/parent/repository/parent_home_repository.dart';
import 'package:study/l10n/app_localizations.dart';

/// Phân tích & nhận xét: 4 tab (Nhận xét / Theo tuần / Điểm số / Thời gian)
/// cho con đang chọn; đổi con ở [ParentChildBar] thì tải lại.
class ParentInsightsScreen extends StatelessWidget {
  const ParentInsightsScreen({
    super.key,
    this.initialTab = ParentInsightsTab.report,
    this.childId,
    this.childName,
  });

  final ParentInsightsTab initialTab;

  /// Dùng khi mở ngoài shell (không có [ParentChildScopeCubit]).
  final String? childId;
  final String? childName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scope = context.read<ParentChildScopeCubit?>();
    if (scope == null) return _build(context, l10n, childId, false);
    return BlocBuilder<ParentChildScopeCubit, ParentChildScopeState>(
      bloc: scope,
      buildWhen: (a, b) =>
          a.singleChildId != b.singleChildId || a.hasChildren != b.hasChildren,
      builder: (context, s) =>
          _build(context, l10n, s.singleChildId ?? childId, s.hasChildren),
    );
  }

  Widget _build(
    BuildContext context,
    AppLocalizations l10n,
    String? id,
    bool showChildBar,
  ) {
    const childBar = ParentChildBar();
    // Scrollable: tab chia đều làm "Theo tuần" bị cắt chữ
    final tabBar = TabBar(
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      labelPadding: const EdgeInsets.symmetric(horizontal: 12),
      tabs: [
        Tab(text: l10n.parentInsightsTabReport),
        Tab(text: l10n.parentInsightsTabWeekly),
        Tab(text: l10n.parentInsightsTabScores),
        Tab(text: l10n.parentInsightsTabTime),
      ],
    );
    final barHeight =
        tabBar.preferredSize.height +
        (showChildBar ? childBar.preferredSize.height : 0);
    final cs = Theme.of(context).colorScheme;
    return DefaultTabController(
      length: ParentInsightsTab.values.length,
      initialIndex: initialTab.index,
      child: Scaffold(
        backgroundColor: cs.surface,
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.parentDrawerInsights),
              if (!showChildBar && (childName?.isNotEmpty ?? false))
                Text(
                  childName!,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
            ],
          ),
          bottom: PreferredSize(
            preferredSize: Size.fromHeight(barHeight),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [if (showChildBar) childBar, tabBar],
            ),
          ),
        ),
        body: id == null
            ? InsightTabScroll(
                onRefresh: () async {},
                children: [
                  InsightStateBox.empty(
                    icon: Icons.insights_outlined,
                    title: l10n.parentP3NoData,
                  ),
                ],
              )
            : TabBarView(
                children: [
                  _KeepAlive(
                    child: BlocProvider(
                      key: ValueKey('report-$id'),
                      create: (_) =>
                          diContainer<ChildAiReportCubit>(param1: id)..load(),
                      child: const InsightsReportTab(),
                    ),
                  ),
                  _KeepAlive(
                    child: BlocProvider(
                      key: ValueKey('weekly-$id'),
                      create: (_) => FamilyInsightsInboxBloc(
                        insightsRepository:
                            diContainer.isRegistered<FamilyInsightsRepository>()
                            ? diContainer<FamilyInsightsRepository>()
                            : FamilyInsightsRepositoryImpl(),
                        homeRepository: diContainer<ParentHomeRepository>(),
                      )..add(FamilyInsightsInboxStarted(initialChildId: id)),
                      child: const InsightsWeeklyTab(),
                    ),
                  ),
                  _KeepAlive(
                    child: InsightsScoresTab(
                      key: ValueKey('scores-$id'),
                      childId: id,
                    ),
                  ),
                  _KeepAlive(
                    child: BlocProvider(
                      key: ValueKey('time-$id'),
                      create: (_) =>
                          diContainer<ChildFocusCubit>(param1: id)..load(),
                      child: const InsightsTimeTab(),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Giữ tab đã tải khi vuốt qua tab khác.
class _KeepAlive extends StatefulWidget {
  const _KeepAlive({required this.child});

  final Widget child;

  @override
  State<_KeepAlive> createState() => _KeepAliveState();
}

class _KeepAliveState extends State<_KeepAlive>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
