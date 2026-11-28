import 'package:equatable/equatable.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/models/models.dart';

enum NotificationAction { markRead, markAllRead, delete }

// Lỗi mutation có kiểu; UI map sang message theo action + Failure
final class NotificationActionError extends Equatable {
  const NotificationActionError(this.action, this.failure);

  final NotificationAction action;
  final Failure failure;

  @override
  List<Object?> get props => [action, failure];
}

sealed class NotificationState extends Equatable {
  const NotificationState();

  @override
  List<Object?> get props => [];
}

final class NotificationInitial extends NotificationState {
  const NotificationInitial();
}

final class NotificationInProgress extends NotificationState {
  const NotificationInProgress();
}

final class NotificationSuccess extends NotificationState {
  const NotificationSuccess({
    required this.notifications,
    required this.unreadCount,
    this.pendingIds = const {},
    this.isMarkAllPending = false,
    this.hasMore = true,
    this.isLoadingMore = false,
    this.currentPage = 1,
    this.actionError,
  });

  final List<NotificationModel> notifications;
  final int unreadCount;
  final Set<String> pendingIds; // IDs đang xử lý
  final bool isMarkAllPending;
  final bool hasMore;
  final bool isLoadingMore;
  final int currentPage;
  // Lỗi read/delete để UI show SnackBar, giữ list hiện tại
  final NotificationActionError? actionError;

  // Group by day
  List<NotificationModel> get todayList =>
      notifications.where((n) => _isToday(n.createdAt)).toList();

  List<NotificationModel> get yesterdayList =>
      notifications.where((n) => _isYesterday(n.createdAt)).toList();

  List<NotificationModel> get olderList => notifications
      .where((n) => !_isToday(n.createdAt) && !_isYesterday(n.createdAt))
      .toList();

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  bool _isYesterday(DateTime date) {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return date.year == yesterday.year &&
        date.month == yesterday.month &&
        date.day == yesterday.day;
  }

  // Giữ hasMore/currentPage khi update để load more không fetch lại trang cũ
  NotificationSuccess copyWith({
    List<NotificationModel>? notifications,
    int? unreadCount,
    Set<String>? pendingIds,
    bool? isMarkAllPending,
    bool? hasMore,
    bool? isLoadingMore,
    int? currentPage,
    NotificationActionError? actionError,
    bool clearActionError = false,
  }) {
    return NotificationSuccess(
      notifications: List.of(notifications ?? this.notifications),
      unreadCount: unreadCount ?? this.unreadCount,
      pendingIds: Set.of(pendingIds ?? this.pendingIds),
      isMarkAllPending: isMarkAllPending ?? this.isMarkAllPending,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      currentPage: currentPage ?? this.currentPage,
      actionError: clearActionError ? null : (actionError ?? this.actionError),
    );
  }

  @override
  List<Object?> get props => [
    notifications,
    unreadCount,
    pendingIds,
    isMarkAllPending,
    hasMore,
    isLoadingMore,
    currentPage,
    actionError,
  ];
}

final class NotificationFailure extends NotificationState {
  const NotificationFailure(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
