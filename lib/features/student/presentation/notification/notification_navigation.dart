import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/result.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_cubit.dart';
import 'package:study/features/parent/bloc/schedule/parent_schedule_bloc.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/presentation/absence/child_absence_screen.dart';
import 'package:study/features/parent/presentation/attendance/child_attendance_screen.dart';
import 'package:study/features/parent/presentation/evaluation/parent_session_evaluation_detail_screen.dart';
import 'package:study/features/parent/presentation/insights/open_parent_insights.dart';
import 'package:study/features/parent/presentation/learning/homework/parent_homework_detail_screen.dart';
import 'package:study/features/parent/presentation/learning/progress/parent_progress_screen.dart';
import 'package:study/features/parent/presentation/payment/order_detail/parent_order_detail_screen.dart';
import 'package:study/features/parent/presentation/schedule/parent_schedule_screen.dart';
import 'package:study/features/parent/presentation/widgets/parent_api_error_message.dart';
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';
import 'package:study/features/personal_event/data/personal_event_repository.dart';
import 'package:study/features/student/bloc/assignments/student_assignments_cubit.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_bloc.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_event.dart';
import 'package:study/features/student/bloc/grades/student_grades_cubit.dart';
import 'package:study/features/student/bloc/schedule/schedule_bloc.dart';
import 'package:study/features/student/data/models/notification_destination.dart';
import 'package:study/features/student/data/models/notification_model.dart';
import 'package:study/features/student/presentation/absence/student_absence_requests_screen.dart';
import 'package:study/features/student/presentation/assignments/student_assignment_detail_screen.dart';
import 'package:study/features/student/presentation/assignments/student_assignments_screen.dart';
import 'package:study/features/student/presentation/evaluations/open_session_evaluations.dart';
import 'package:study/features/student/presentation/family/family_link_screen.dart';
import 'package:study/features/student/presentation/friends/open_friends.dart';
import 'package:study/features/student/presentation/grades/student_grades_screen.dart';
import 'package:study/features/student/presentation/groups/open_groups.dart';
import 'package:study/features/student/presentation/learning/course_detail/course_detail_screen.dart';
import 'package:study/features/student/presentation/live/open_live.dart';
import 'package:study/features/student/presentation/messages/open_messages.dart';
import 'package:study/features/student/presentation/schedule/schedule_screen.dart';
import 'package:study/features/student/presentation/streak/streak_sheet.dart';
import 'package:study/features/student/repository/student_records_repository.dart';
import 'package:study/features/student/repository/student_repository.dart';
import 'package:study/features/teacher/data/schedule_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_live_sessions_screen.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_assignment_detail.dart';
import 'package:study/features/teacher/presentation/courses/course_detail_screen.dart';
import 'package:study/features/teacher/presentation/earnings/teacher_earnings_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_leave_requests_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_schedule_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_session_screen.dart';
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
  if (destination
      case NotificationParentGradesDestination(:final childId) ||
          NotificationParentFocusDestination(:final childId)) {
    final scope = context.read<ParentChildScopeCubit?>();
    if (scope != null && scope.state.childById(childId) == null) return null;
  }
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
  // Học viên: màn có sẵn tự push kèm deps riêng
  switch (destination) {
    case NotificationParentGradesDestination(:final childId):
      final scope = context.read<ParentChildScopeCubit?>();
      if (scope != null && scope.state.childById(childId) == null) {
        return Future.value();
      }
      return openParentInsights(
        context,
        childId: childId,
        initialTab: ParentInsightsTab.scores,
      );
    case NotificationParentFocusDestination(:final childId):
      final scope = context.read<ParentChildScopeCubit?>();
      if (scope != null && scope.state.childById(childId) == null) {
        return Future.value();
      }
      return openParentInsights(
        context,
        childId: childId,
        initialTab: ParentInsightsTab.time,
      );
    case NotificationConversationDestination(:final conversationId):
      return openConversation(context, conversationId);
    case NotificationStudentEvaluationDestination(:final evaluationId):
      return openSessionEvaluationDetail(context, evaluationId);
    case NotificationFriendsDestination(:final requests):
      return openFriends(
        context,
        initialTab: requests ? FriendsTab.requests : FriendsTab.friends,
      );
    case NotificationGroupsDestination():
      return openGroups(context);
    case NotificationStreakDestination():
      return openStreakSheet(context);
    case NotificationStudentAbsenceDestination(:final requestId):
      return openStudentAbsenceRequests(context, initialRequestId: requestId);
    default:
      break;
  }
  final page = switch (destination) {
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
    NotificationTeacherScheduleDestination() => _teacherSchedulePage(
      context,
      organizationId: null,
      workplaceLabel: AppLocalizations.of(context)!.teacherWorkplacePersonal,
    ),
    NotificationPersonalEventDestination(
      :final eventId,
      :final notifiedAt,
      :final teacher,
    ) =>
      _PersonalEventReminderPage(
        eventId: eventId,
        notifiedAt: notifiedAt,
        teacher: teacher,
      ),
    NotificationTeacherSessionDestination(:final referenceId) =>
      _TeacherReminderPage(api: TeacherApi(), referenceId: referenceId),
    NotificationTeacherWalletDestination() => TeacherEarningsScreen(
      api: TeacherApi(),
    ),
    NotificationParentScheduleDestination(:final childId) =>
      _parentSchedulePage(context, childId),
    NotificationParentFamilyScheduleDestination() => BlocProvider(
      create: (_) => diContainer<ParentScheduleBloc>(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(AppLocalizations.of(context)!.parentNavSchedule),
        ),
        body: const ParentScheduleScreen(allChildren: true),
      ),
    ),
    NotificationParentOrderDestination(:final childId, :final orderId) =>
      _parentOrderPage(context, childId, orderId),
    NotificationParentHomeworkDestination(
      :final childId,
      :final assignmentId,
    ) =>
      _parentHomeworkPage(context, childId, assignmentId),
    NotificationTeacherLeaveDestination() => TeacherLeaveRequestsScreen(
      api: TeacherApi(),
    ),
    NotificationTeacherExtensionDestination(:final assignmentId) =>
      TeacherAssignmentDetail(
        api: TeacherApi(),
        id: assignmentId,
        canWrite: false,
        initialTab: 2,
      ),
    NotificationStudentGradesDestination(:final classId) =>
      RepositoryProvider.value(
        value: diContainer<StudentRecordsRepository>(),
        child: BlocProvider(
          create: (_) => StudentGradesCubit(
            diContainer<StudentRecordsRepository>(),
            classId: classId,
          )..load(),
          child: StudentGradesScreen(classId: classId),
        ),
      ),
    NotificationStudentAssignmentsDestination(:final assignmentId) =>
      BlocProvider(
        create: (_) =>
            StudentAssignmentsCubit(diContainer<StudentRepository>())..load(),
        child: StudentAssignmentsScreen(
          initialAssignmentId: assignmentId,
          onOpenAssignment: (ctx, a) async {
            await Navigator.push(
              ctx,
              MaterialPageRoute<void>(
                builder: (_) => StudentAssignmentDetailScreen(assignment: a),
              ),
            );
            if (ctx.mounted) await ctx.read<StudentAssignmentsCubit>().load();
          },
        ),
      ),
    NotificationParentGradesDestination() ||
    NotificationParentFocusDestination() ||
    NotificationStudentLiveDestination() ||
    NotificationConversationDestination() ||
    NotificationStudentEvaluationDestination() ||
    NotificationFriendsDestination() ||
    NotificationGroupsDestination() ||
    NotificationStreakDestination() ||
    NotificationStudentAbsenceDestination() => const SizedBox.shrink(),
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

Widget _parentHomeworkPage(
  BuildContext context,
  String childId,
  String assignmentId,
) {
  _selectChild(context, childId);
  return ParentHomeworkDetailScreen(homeworkId: assignmentId, childId: childId);
}

// Lịch con của thông báo: chọn con trước để màn lịch tải đúng con
Widget _parentSchedulePage(BuildContext context, String childId) {
  _selectChild(context, childId);
  return BlocProvider(
    create: (_) => diContainer<ParentScheduleBloc>(),
    child: Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.parentNavSchedule),
      ),
      body: const ParentScheduleScreen(),
    ),
  );
}

Widget _parentOrderPage(BuildContext context, String childId, String orderId) {
  final scope = _selectChild(context, childId);
  return _ParentOrderLoader(
    childId: childId,
    orderId: orderId,
    childName: scope?.state.childById(childId)?.name,
    repository: diContainer<ParentPaymentRepository>(),
  );
}

/// Tải đơn theo id từ thông báo rồi mở màn chi tiết đơn có sẵn.
class _ParentOrderLoader extends StatefulWidget {
  const _ParentOrderLoader({
    required this.childId,
    required this.orderId,
    required this.childName,
    required this.repository,
  });

  final String childId;
  final String orderId;
  final String? childName;
  final ParentPaymentRepository repository;

  @override
  State<_ParentOrderLoader> createState() => _ParentOrderLoaderState();
}

class _ParentOrderLoaderState extends State<_ParentOrderLoader> {
  late Future<ApiResult<ParentChildOrder>> _future = _load();

  Future<ApiResult<ParentChildOrder>> _load() =>
      widget.repository.getChildOrder(
        widget.childId,
        widget.orderId,
        childName: widget.childName,
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FutureBuilder<ApiResult<ParentChildOrder>>(
      future: _future,
      builder: (context, snap) {
        final order = snap.data?.valueOrNull;
        if (order != null) {
          return ParentOrderDetailScreen(
            order: order,
            repository: widget.repository,
          );
        }
        final failure = snap.data?.errorOrNull;
        return Scaffold(
          appBar: AppBar(title: Text(l10n.parentP4OrderDetail)),
          body: Center(
            child: snap.connectionState != ConnectionState.done
                ? const CircularProgressIndicator()
                : Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          failure == null
                              ? l10n.parentApiLoadFailed
                              : parentApiErrorMessage(l10n, failure),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: () => setState(() => _future = _load()),
                          child: Text(l10n.parentP5Retry),
                        ),
                      ],
                    ),
                  ),
          ),
        );
      },
    );
  }
}

Widget _teacherSchedulePage(
  BuildContext context, {
  required String? organizationId,
  required String workplaceLabel,
}) => Scaffold(
  appBar: AppBar(title: Text(AppLocalizations.of(context)!.teacherNavSchedule)),
  body: TeacherScheduleScreen(
    api: TeacherApi(),
    organizationId: organizationId,
    workplaceLabel: workplaceLabel,
  ),
);

/// Buổi khớp reference_id của lesson_reminder (ref teacher_schedule) trong
/// lịch quanh hôm nay: id buổi (class_session) → buổi thật; id lịch lặp
/// (class_schedule) → buổi dự kiến gần hôm nay; id lớp (thông báo huỷ buổi)
/// → chỉ dùng để biết nơi làm việc. Null = không khớp.
@visibleForTesting
({TeacherOccurrence? session, TeacherOccurrence? classRow})
matchTeacherReminder(
  List<TeacherOccurrence> rows,
  String referenceId,
  DateTime today,
) {
  int distance(TeacherOccurrence o) => o.date.difference(today).inDays.abs();
  final bySession = rows.where((o) => o.sessionId == referenceId);
  final bySchedule =
      rows
          .where(
            (o) =>
                o.projected && o.json['schedule_id']?.toString() == referenceId,
          )
          .toList()
        ..sort((a, b) => distance(a).compareTo(distance(b)));
  return (
    session: bySession.firstOrNull ?? bySchedule.firstOrNull,
    classRow: rows.where((o) => o.classId == referenceId).firstOrNull,
  );
}

/// Mở thẳng chi tiết buổi của nhắc giờ dạy; không tìm thấy → lịch dạy đúng
/// nơi làm việc của lớp (không ép phạm vi cá nhân).
/// Nhắc lịch riêng: tìm ngày của sự kiện quanh lúc nhắc rồi mở lịch học
/// (học viên) / lịch dạy (giáo viên) đúng ngày; không thấy (đã xoá) → hôm nay.
class _PersonalEventReminderPage extends StatefulWidget {
  const _PersonalEventReminderPage({
    required this.eventId,
    required this.notifiedAt,
    required this.teacher,
  });

  final String eventId;
  final DateTime notifiedAt;
  final bool teacher;

  @override
  State<_PersonalEventReminderPage> createState() =>
      _PersonalEventReminderPageState();
}

class _PersonalEventReminderPageState
    extends State<_PersonalEventReminderPage> {
  late final Future<DateTime?> _future = _findDay();

  // BE nhắc trước 0 phút–7 ngày → sự kiện bắt đầu trong ~8 ngày sau lúc nhắc
  Future<DateTime?> _findDay() async {
    final at = widget.notifiedAt.toLocal();
    final result = await PersonalEventRepository(diContainer<Dio>()).list(
      at.subtract(const Duration(days: 1)),
      at.add(const Duration(days: 8)),
    );
    final event = result.valueOrNull
        ?.where((e) => e.id == widget.eventId)
        .firstOrNull;
    return event?.start;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title = widget.teacher
        ? l10n.teacherNavSchedule
        : l10n.studentNavSchedule;
    return FutureBuilder<DateTime?>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return Scaffold(
            appBar: AppBar(title: Text(title)),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        final day = snap.data;
        if (widget.teacher) {
          return Scaffold(
            appBar: AppBar(title: Text(title)),
            body: TeacherScheduleScreen(
              api: TeacherApi(),
              organizationId: null,
              workplaceLabel: l10n.teacherWorkplacePersonal,
              initialDate: day,
            ),
          );
        }
        return BlocProvider(
          create: (_) => diContainer<ScheduleBloc>(),
          child: Scaffold(
            appBar: AppBar(title: Text(title)),
            body: ScheduleScreen(initialDate: day),
          ),
        );
      },
    );
  }
}

class _TeacherReminderPage extends StatefulWidget {
  const _TeacherReminderPage({required this.api, required this.referenceId});

  final TeacherApi api;
  final String referenceId;

  @override
  State<_TeacherReminderPage> createState() => _TeacherReminderPageState();
}

class _TeacherReminderPageState extends State<_TeacherReminderPage> {
  late final Future<List<TeacherOccurrence>> _future = _load();

  // Nhắc gửi trong ±15 phút quanh giờ học → hôm qua..ngày mai là đủ
  Future<List<TeacherOccurrence>> _load() async {
    final today = teacherVnToday();
    final (_, rows) = await teacherScheduleLoad(
      widget.api,
      null,
      today.subtract(const Duration(days: 1)),
      today.add(const Duration(days: 1)),
      anyScope: true,
    );
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FutureBuilder<List<TeacherOccurrence>>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.teacherNavSchedule)),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        final match = matchTeacherReminder(
          snap.data ?? const [],
          widget.referenceId,
          teacherVnToday(),
        );
        final row = match.session ?? match.classRow;
        final orgId = row?.json['organization_id']?.toString();
        final orgName = row?.json['organization_name']?.toString();
        final label = orgId == null
            ? l10n.teacherWorkplacePersonal
            : (orgName ?? l10n.teacherWorkplaceTitle);
        final session = match.session;
        if (session != null) {
          return TeacherSessionScreen(
            api: widget.api,
            classId: session.classId,
            sessionId: session.sessionId,
            workplaceLabel: label,
            occurrence: session,
          );
        }
        return _teacherSchedulePage(
          context,
          organizationId: orgId,
          workplaceLabel: label,
        );
      },
    );
  }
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
          // minWidth: chữ ngắn không làm sheet co lại giữa màn hình
          constraints: BoxConstraints(
            minWidth: double.infinity,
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
