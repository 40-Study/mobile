import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/bloc/ai_report/child_ai_report_cubit.dart';
import 'package:study/features/parent/bloc/analytics/child_focus_cubit.dart';
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_cubit.dart';
import 'package:study/features/parent/presentation/ai_report/child_ai_report_screen.dart';
import 'package:study/features/parent/presentation/analytics/child_analytics_screen.dart';
import 'package:study/features/parent/presentation/insights_inbox/family_insights_inbox_screen.dart';
import 'package:study/features/parent/presentation/learning/insights/parent_learning_insights_screen.dart';
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';

/// Tab của màn Phân tích & nhận xét.
enum ParentInsightsTab { report, weekly, scores, time }

/// Lối vào duy nhất cho Phân tích của phụ huynh.
///
/// [childId] chọn trước con (khi gọi từ màn đã biết con); mặc định dùng con
/// đang chọn trong [ParentChildScopeCubit].
Future<void> openParentInsights(
  BuildContext context, {
  ParentInsightsTab initialTab = ParentInsightsTab.report,
  String? childId,
  String? childName,
}) {
  final scope = context.read<ParentChildScopeCubit?>();
  if (childId != null && scope?.state.childById(childId) != null) {
    scope!.childSelected(childId);
  }
  final child = parentSingleChildOf(context);
  final id = childId ?? child?.id;
  final name = childName ?? child?.name;
  // Tạm mở màn cũ tương ứng tới khi có ParentInsightsScreen
  Widget builder(BuildContext _) => switch (initialTab) {
    ParentInsightsTab.report => BlocProvider(
      create: (_) => diContainer<ChildAiReportCubit>(param1: id)..load(),
      child: ChildAiReportScreen(childName: name),
    ),
    ParentInsightsTab.weekly => FamilyInsightsInboxScreen(initialChildId: id),
    ParentInsightsTab.scores => ParentLearningInsightsScreen(
      childId: id ?? '',
      childName: name ?? '',
    ),
    ParentInsightsTab.time => BlocProvider(
      create: (_) => diContainer<ChildFocusCubit>(param1: id)..load(),
      child: ChildAnalyticsScreen(childName: name),
    ),
  };
  if (id == null && initialTab != ParentInsightsTab.weekly) {
    return Future<void>.value();
  }
  return Navigator.of(context).push<void>(parentScopedRoute(context, builder));
}
