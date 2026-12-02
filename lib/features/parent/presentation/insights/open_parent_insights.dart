import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_cubit.dart';
import 'package:study/features/parent/presentation/insights/parent_insights_screen.dart';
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
  return Navigator.of(context).push<void>(
    parentScopedRoute(
      context,
      (_) => ParentInsightsScreen(
        initialTab: initialTab,
        childId: childId,
        childName: childName,
      ),
    ),
  );
}
