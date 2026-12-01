import 'package:equatable/equatable.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/bloc/parent_load_error.dart';
import 'package:study/features/parent/data/models/models.dart';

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
  ];
}

/// Lỗi toàn màn hình (chỉ xảy ra khi không thể tải danh sách con ban đầu)
class ParentHomeFailure extends ParentHomeState {
  const ParentHomeFailure(this.error);

  final ParentLoadError error;

  @override
  List<Object?> get props => [error];
}
