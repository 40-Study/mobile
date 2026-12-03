import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_cubit.dart';
import 'package:study/features/parent/presentation/absence/child_absence_screen.dart';
import 'package:study/features/parent/presentation/attendance/child_attendance_screen.dart';
import 'package:study/features/parent/presentation/evaluation/parent_session_evaluation_detail_screen.dart';
import 'package:study/features/parent/presentation/learning/progress/parent_progress_screen.dart';
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_bloc.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_event.dart';
import 'package:study/features/student/bloc/schedule/schedule_bloc.dart';
import 'package:study/features/student/data/models/notification_destination.dart';
import 'package:study/features/student/data/models/notification_model.dart';
import 'package:study/features/student/presentation/family/family_link_screen.dart';
import 'package:study/features/student/presentation/learning/course_detail/course_detail_screen.dart';
import 'package:study/features/student/presentation/live/open_live.dart';
import 'package:study/features/student/presentation/schedule/schedule_screen.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_live_sessions_screen.dart';
import 'package:study/features/teacher/presentation/courses/course_detail_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_schedule_screen.dart';
import 'package:study/features/teacher/presentation/students/teacher_absence_requests_screen.dart';
import 'package:study/l10n/app_localizations.dart';

// Role đang dùng; null khi chưa login hoặc không có AuthBloc (preview/test)
String? currentNotificationRole(BuildContext context) {
  final state = context.read<AuthBloc?>()?.state;
  return state is AuthAuthenticated ? state.roleName : null;
}

NotificationDestination? notificationDestinationOf(
  BuildContext context,
  NotificationModel notification,
) {
  final destination = resolveNotificationDestination(
    notification,
    role: currentNotificationRole(context),
  );
  // Đơn xin phép không rõ con cần con đang xem; không có → chỉ đọc nội dung
  if (destination is NotificationParentAbsenceDestination &&
      destination.childId == null &&
      parentSingleChildOf(context) == null) {
    return null;
  }
  return destination;
}

// Push màn mobile thật theo destination đã resolve
Future<void> openNotificationDestination(
  BuildContext context,
  NotificationDestination destination,
) {
  // Phòng live học sinh tự push route riêng (scope LiveKit)
  if (destination case NotificationStudentLiveDestination(:final sessionId)) {
    return openStudentLiveRoom(context, sessionId: sessionId);
  }
  final Widget page = switch (destination) {
    NotificationCourseDestination(:final courseId) => BlocProvider(
      create: (_) =>
          diContainer<CourseDetailBloc>()
            ..add(CourseDetailStarted(courseId, isEnrollment: false)),
      child: const CourseDetailScreen(),
    ),
    NotificationScheduleDestination() => BlocProvider(
      create: (_) => diContainer<ScheduleBloc>(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(AppLocalizations.of(context)!.studentNavSchedule),
        ),
        body: const ScheduleScreen(),
      ),
    ),
    NotificationFamilyLinkDestination() => const FamilyLinkScreen(),
    NotificationParentAttendanceDestination(:final childId) =>
      _parentAttendancePage(context, childId),
    NotificationParentAbsenceDestination(:final childId) => _parentAbsencePage(
      context,
      childId,
    ),
    NotificationParentProgressDestination(:final childId) =>
      _parentProgressPage(context, childId),
    NotificationParentEvaluationDestination(
      :final childId,
      :final evaluationId,
    ) =>
      _parentEvaluationPage(context, childId, evaluationId),
    NotificationTeacherAbsenceDestination() =>
      const TeacherAbsenceRequestsScreen(),
    NotificationTeacherCourseDestination(:final courseId) =>
      TeacherCourseDetailScreen(api: TeacherApi(), courseId: courseId),
    NotificationTeacherLiveDestination(:final sessionId) =>
      TeacherLiveSessionScreen(api: TeacherApi(), sessionId: sessionId),
    NotificationTeacherScheduleDestination() => Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.teacherNavSchedule),
      ),
      // Thông báo không kèm tổ chức → mở lịch phạm vi cá nhân
      body: TeacherScheduleScreen(
        api: TeacherApi(),
        organizationId: null,
        workplaceLabel: AppLocalizations.of(context)!.teacherWorkplacePersonal,
      ),
    ),
    NotificationStudentLiveDestination() => const SizedBox.shrink(),
  };
  // Mang scope con đang xem theo route (nếu mở từ shell phụ huynh)
  return Navigator.of(
    context,
  ).push(parentScopedRoute<void>(context, (_) => page));
}

// Thông báo về con khác → đổi con đang xem (bỏ qua nếu không thuộc list) rồi
// mở màn của con đó; màn đọc scope nên phải chọn con TRƯỚC khi push.
ParentChildScopeCubit? _selectChild(BuildContext context, String childId) =>
    context.read<ParentChildScopeCubit?>()?..childSelected(childId);

Widget _parentAttendancePage(BuildContext context, String childId) {
  final scope = _selectChild(context, childId);
  return ChildAttendanceScreen(
    childId: childId,
    childName: scope?.state.childById(childId)?.name,
  );
}

Widget _parentAbsencePage(BuildContext context, String? childId) {
  if (childId == null) {
    final child = parentSingleChildOf(context)!;
    return ChildAbsenceScreen(childId: child.id, childName: child.name);
  }
  final scope = _selectChild(context, childId);
  return ChildAbsenceScreen(
    childId: childId,
    childName: scope?.state.childById(childId)?.name,
  );
}

Widget _parentProgressPage(BuildContext context, String childId) {
  _selectChild(context, childId);
  return ParentProgressScreen(initialChildId: childId);
}

Widget _parentEvaluationPage(
  BuildContext context,
  String childId,
  String evaluationId,
) {
  _selectChild(context, childId);
  return ParentSessionEvaluationDetailScreen(
    childId: childId,
    evaluationId: evaluationId,
  );
}

// Thông báo không có đích: mở sheet đọc đủ nội dung
Future<void> showNotificationContent(
  BuildContext context,
  NotificationModel notification,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) {
      final tt = Theme.of(sheetContext).textTheme;
      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.7,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  notification.title,
                  style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                Text(notification.body, style: tt.bodyMedium),
              ],
            ),
          ),
        ),
      );
    },
  );
}
