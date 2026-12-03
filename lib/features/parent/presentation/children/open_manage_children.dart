import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/parent/bloc/home/parent_home_bloc.dart';
import 'package:study/features/parent/bloc/home/parent_home_event.dart';
import 'package:study/features/parent/bloc/home/parent_home_state.dart';
import 'package:study/features/parent/bloc/learning/parent_learning_bloc.dart';
import 'package:study/features/parent/bloc/learning/parent_learning_event.dart';
import 'package:study/features/parent/bloc/learning/parent_learning_state.dart';
import 'package:study/features/parent/bloc/schedule/parent_schedule_bloc.dart';
import 'package:study/features/parent/bloc/schedule/parent_schedule_event.dart';
import 'package:study/features/parent/bloc/schedule/parent_schedule_state.dart';
import 'package:study/features/parent/presentation/children/manage_children_screen.dart';

/// Mở [ManageChildrenScreen]; tab nào giữ danh sách con cũ thì sync lại.
///
/// Trả true khi có thay đổi để màn tự quản state (vd. học phí) reload riêng.
Future<bool> openManageChildren(
  BuildContext context, {
  VoidCallback? onOpenLearning,
}) async {
  final result = await ManageChildrenScreen.push(
    context,
    onOpenLearning: onOpenLearning,
  );
  if (!context.mounted) return result.changed;
  return syncParentChildrenTabs(
    context,
    changed: result.changed,
    latestChildIds: result.latestChildIds,
  );
}

/// Báo tab shell reload list con khi [changed] hoặc list đã khác.
bool syncParentChildrenTabs(
  BuildContext context, {
  required bool changed,
  Set<String>? latestChildIds,
}) {
  final latest = latestChildIds;
  // So với list shell đang giữ: bắt cả con mới accept trên web
  bool isStale(Iterable<String>? held) =>
      changed ||
      (latest != null && held != null && !setEquals(held.toSet(), latest));

  var synced = false;
  // Nullable read vì màn có thể được mở ngoài ParentShell
  final home = context.read<ParentHomeBloc?>();
  final homeState = home?.state;
  if (home != null &&
      isStale(
        homeState is ParentHomeSuccess
            ? homeState.children.map((c) => c.id)
            : null,
      )) {
    home.add(const ParentHomeChildrenChanged());
    synced = true;
  }

  final schedule = context.read<ParentScheduleBloc?>();
  final scheduleState = schedule?.state;
  if (schedule != null &&
      isStale(
        scheduleState?.status == ParentScheduleStatus.success
            ? scheduleState!.children.map((c) => c.id)
            : null,
      )) {
    schedule.add(const ParentScheduleChildrenChanged());
    synced = true;
  }

  final learning = context.read<ParentLearningBloc?>();
  final learningState = learning?.state;
  if (learning != null &&
      isStale(
        learningState?.status == ParentLearningStatus.success
            ? learningState!.children.map((c) => c.id)
            : null,
      )) {
    learning.add(const ParentLearningChildrenChanged());
    synced = true;
  }

  return changed || synced;
}
