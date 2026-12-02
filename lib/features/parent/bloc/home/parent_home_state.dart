import 'package:equatable/equatable.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/bloc/parent_load_error.dart';
import 'package:study/features/parent/data/attendance/child_attendance_models.dart';
import 'package:study/features/parent/data/models/models.dart';

/// Buổi vắng chưa có đơn xin phép còn hiệu lực.
class ParentHomeAbsenceTodo extends Equatable {
  const ParentHomeAbsenceTodo({required this.childId, required this.record});

  final String childId;
  final ChildAttendanceRecord record;

  @override
  List<Object?> get props => [childId, record];
}

/// Lớp đang học của một con (mục "Lớp đang học" ở Trang chủ).
class ParentHomeClass extends Equatable {
  const ParentHomeClass({
    required this.childId,
    required this.childName,
    required this.summary,
  });

  final String childId;
  final String childName;
  final ParentChildClassSummary summary;

  @override
  List<Object?> get props => [childId, childName, summary];
}

/// Chuyên cần tuần này: có mặt + trễ / số buổi đã điểm danh.
typedef ParentWeekAttendance = ({int attended, int total});

/// Trạng thái của từng phân vùng dữ liệu trên Parent Home Screen
enum HomeSectionStatus { initial, loading, success, failure }

/// Base state cho Parent Home BLoC.
sealed class ParentHomeState extends Equatable {
  const ParentHomeState();

  @override
  List<Object?> get props => [];
}

class ParentHomeInitial extends ParentHomeState {
  const ParentHomeInitial();
}

/// Loading toàn màn hình khi mới khởi tạo ứng dụng và chưa có danh sách con
class ParentHomeLoading extends ParentHomeState {
  const ParentHomeLoading();
}

/// Trạng thái thành công hiển thị Dashboard với cơ chế Partial Failure &
/// Skeleton per-section.
class ParentHomeSuccess extends ParentHomeState {
  const ParentHomeSuccess({
    required this.children,
    required this.selectedChildId,
    this.alerts = const [],
    this.alertsStatus = HomeSectionStatus.initial,
    this.alertsErrorMessage,
    this.schedules = const [],
    this.schedulesStatus = HomeSectionStatus.initial,
    this.schedulesErrorMessage,
    this.analytics,
    this.analyticsList = const [],
    this.analyticsStatus = HomeSectionStatus.initial,
    this.analyticsErrorMessage,
    this.childrenSyncFailure,
    this.absenceTodos = const [],
    this.pendingOrders = const [],
    this.weekAttendance,
    this.attendanceRate,
    this.weekRecords,
    this.classes,
  });

  final List<FamilyScopeChild> children;
  final String? selectedChildId;

  // Khối 1: Cần xử lý (Alerts - 4 Tiers)
  final List<ParentAlertItem> alerts;
  final HomeSectionStatus alertsStatus;
  final ParentLoadError? alertsErrorMessage;

  // Khối 2: Hôm nay / Tiếp theo (Schedules)
  final List<ParentScheduleItem> schedules;
  final HomeSectionStatus schedulesStatus;
  final ParentLoadError? schedulesErrorMessage;

  // Khối 3: Phân tích học tập (Analytics)
  final ParentAnalyticsData? analytics;
  final List<ParentAnalyticsData> analyticsList;
  final HomeSectionStatus analyticsStatus;
  final ParentLoadError? analyticsErrorMessage;

  // Lỗi sync list con khi refresh; list cũ vẫn giữ để hiển thị
  final Failure? childrenSyncFailure;

  // Bổ sung Cần xử lý: lỗi từng nguồn → rỗng, không chặn màn
  final List<ParentHomeAbsenceTodo> absenceTodos;
  final List<ParentChildOrder> pendingOrders;

  // Tuần này (một con); null = chưa có buổi điểm danh trong tuần
  final ParentWeekAttendance? weekAttendance;

  // Tỉ lệ chuyên cần 0–100 (một con); null = chưa có buổi điểm danh
  final double? attendanceRate;

  // Điểm danh từ thứ Hai tới hôm nay (một con); null = chưa tải được
  final List<ChildAttendanceRecord>? weekRecords;

  // Lớp đang học theo phạm vi con; null = chưa tải/lỗi → ẩn mục
  final List<ParentHomeClass>? classes;

  ParentHomeData get toLegacyData => ParentHomeData(
    children: children,
    selectedChildId: selectedChildId,
    alerts: alerts,
    schedules: schedules,
    analytics: analytics,
  );

  ParentHomeSuccess copyWith({
    List<FamilyScopeChild>? children,
    String? selectedChildId,
    bool clearSelectedChild = false,
    List<ParentAlertItem>? alerts,
    HomeSectionStatus? alertsStatus,
    ParentLoadError? alertsErrorMessage,
    List<ParentScheduleItem>? schedules,
    HomeSectionStatus? schedulesStatus,
    ParentLoadError? schedulesErrorMessage,
    ParentAnalyticsData? analytics,
    List<ParentAnalyticsData>? analyticsList,
    HomeSectionStatus? analyticsStatus,
    ParentLoadError? analyticsErrorMessage,
    Failure? childrenSyncFailure,
    bool clearChildrenSyncFailure = false,
    List<ParentHomeAbsenceTodo>? absenceTodos,
    List<ParentChildOrder>? pendingOrders,
    ParentWeekAttendance? Function()? weekAttendance,
    double? Function()? attendanceRate,
    List<ChildAttendanceRecord>? Function()? weekRecords,
    List<ParentHomeClass>? Function()? classes,
  }) {
    return ParentHomeSuccess(
      children: children ?? this.children,
      selectedChildId: clearSelectedChild
          ? null
          : (selectedChildId ?? this.selectedChildId),
      alerts: alerts ?? this.alerts,
      alertsStatus: alertsStatus ?? this.alertsStatus,
      alertsErrorMessage: alertsErrorMessage ?? this.alertsErrorMessage,
      schedules: schedules ?? this.schedules,
      schedulesStatus: schedulesStatus ?? this.schedulesStatus,
      schedulesErrorMessage:
          schedulesErrorMessage ?? this.schedulesErrorMessage,
      analytics: analytics ?? this.analytics,
      analyticsList: analyticsList ?? this.analyticsList,
      analyticsStatus: analyticsStatus ?? this.analyticsStatus,
      analyticsErrorMessage:
          analyticsErrorMessage ?? this.analyticsErrorMessage,
      childrenSyncFailure: clearChildrenSyncFailure
          ? null
          : (childrenSyncFailure ?? this.childrenSyncFailure),
      absenceTodos: absenceTodos == null
          ? this.absenceTodos
          : List.unmodifiable(absenceTodos),
      pendingOrders: pendingOrders == null
          ? this.pendingOrders
          : List.unmodifiable(pendingOrders),
      weekAttendance: weekAttendance == null
          ? this.weekAttendance
          : weekAttendance(),
      attendanceRate: attendanceRate == null
          ? this.attendanceRate
          : attendanceRate(),
      weekRecords: weekRecords == null ? this.weekRecords : weekRecords(),
      classes: classes == null ? this.classes : classes(),
    );
  }

  @override
  List<Object?> get props => [
    children,
    selectedChildId,
    alerts,
    alertsStatus,
    alertsErrorMessage,
    schedules,
    schedulesStatus,
    schedulesErrorMessage,
    analytics,
    analyticsList,
    analyticsStatus,
    analyticsErrorMessage,
    childrenSyncFailure,
    absenceTodos,
    pendingOrders,
    weekAttendance,
    attendanceRate,
    weekRecords,
    classes,
  ];
}

/// Lỗi toàn màn hình (chỉ xảy ra khi không thể tải danh sách con ban đầu)
class ParentHomeFailure extends ParentHomeState {
  const ParentHomeFailure(this.error);

  final ParentLoadError error;

  @override
  List<Object?> get props => [error];
}
