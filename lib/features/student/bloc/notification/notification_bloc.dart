import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/notification/notification_event.dart';
import 'package:study/features/student/bloc/notification/notification_state.dart';
import 'package:study/features/student/data/models/notification_model.dart';
import 'package:study/features/student/repository/student_repository.dart';

class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  NotificationBloc(this._repository) : super(const NotificationInitial()) {
    on<NotificationStarted>(_onStarted);
    on<NotificationMarkedRead>(_onMarkedRead);
    on<NotificationMarkedAllRead>(_onMarkedAllRead);
    on<NotificationLoadMore>(_onLoadMore);
    on<NotificationDeleted>(_onDeleted);
  }

  final StudentRepository _repository;

  // Tăng khi list bị thay toàn bộ → bỏ kết quả load more theo offset cũ
  int _listGeneration = 0;

  // Tăng khi server xác nhận mutation → snapshot list fetch trước đó đã cũ
  int _mutationRevision = 0;
  static const _maxStaleRefetch = 3;

  Future<void> _onStarted(
    NotificationStarted event,
    Emitter<NotificationState> emit,
  ) async {
    _listGeneration++;
    emit(const NotificationInProgress());

    final fresh = await _fetchFresh(() async {
      final result = await _repository.getNotifications();
      final data = result.valueOrNull;
      return (result, data == null ? null : await _resolveUnreadCount(data));
    });
    // Không có snapshot ổn định → báo lỗi để user tải lại, không show data cũ
    if (fresh == null) {
      emit(const NotificationFailure(UnknownFailure()));
      return;
    }
    final (result, unreadCount) = fresh;

    switch (result) {
      case Success(value: final data):
        emit(
          NotificationSuccess(
            notifications: data.items,
            unreadCount: unreadCount ?? 0,
            hasMore: data.hasMore,
            currentPage: 1,
          ),
        );
      case FailureResult(error: final failure):
        emit(NotificationFailure(failure));
    }
  }

  // Mutation xác nhận lúc chờ → refetch; hết lượt vẫn stale → null
  Future<T?> _fetchFresh<T>(Future<T> Function() fetch) async {
    for (var attempt = 1; attempt <= _maxStaleRefetch; attempt++) {
      final revision = _mutationRevision;
      final result = await fetch();
      if (revision == _mutationRevision) return result;
    }
    return null;
  }

  // Ưu tiên unread_count trong list response, fallback endpoint đếm rồi mới đếm local
  Future<int> _resolveUnreadCount(NotificationPage data) async {
    final fromList = data.unreadCount;
    if (fromList != null) return fromList < 0 ? 0 : fromList;
    final countResult = await _repository.getUnreadNotificationCount();
    final count =
        countResult.valueOrNull ?? data.items.where((n) => !n.isRead).length;
    return count < 0 ? 0 : count;
  }

  Future<void> _onLoadMore(
    NotificationLoadMore event,
    Emitter<NotificationState> emit,
  ) async {
    final current = state;
    if (current is! NotificationSuccess) return;
    if (current.isLoadingMore || !current.hasMore) return; // Prevent duplicate

    final generation = _listGeneration;
    emit(current.copyWith(isLoadingMore: true));

    final nextPage = current.currentPage + 1;
    final result = await _fetchFresh(
      () => _repository.getNotifications(page: nextPage),
    );

    final latestState = state;
    if (latestState is! NotificationSuccess) return;
    // List đã reload sau khi xóa → offset trang này không còn đúng
    if (generation != _listGeneration) return;

    // Vẫn stale sau max refetch → giữ state, mở lại load more để thử sau
    if (result == null) {
      emit(latestState.copyWith(isLoadingMore: false));
      return;
    }

    result.when(
      success: (data) {
        // Bỏ item trùng id khi list server dịch trang (có thông báo mới)
        final existing = latestState.notifications.map((n) => n.id).toSet();
        emit(
          latestState.copyWith(
            notifications: [
              ...latestState.notifications,
              ...data.items.where((n) => !existing.contains(n.id)),
            ],
            unreadCount: data.unreadCount,
            hasMore: data.hasMore,
            isLoadingMore: false,
            currentPage: nextPage,
          ),
        );
      },
      failure: (_) {
        emit(latestState.copyWith(isLoadingMore: false));
      },
    );
  }

  Future<void> _onMarkedRead(
    NotificationMarkedRead event,
    Emitter<NotificationState> emit,
  ) async {
    final current = state;
    if (current is! NotificationSuccess) return;
    if (current.pendingIds.contains(event.id)) return; // Đang xử lý

    emit(
      current.copyWith(
        pendingIds: {...current.pendingIds, event.id},
        clearActionError: true,
      ),
    );

    // Wait for server confirmation
    final result = await _repository.markNotificationRead(event.id);

    if (result.isSuccess) {
      _mutationRevision++;
      // Refresh unread count từ server
      final countResult = await _repository.getUnreadNotificationCount();
      final latestState = state;
      if (latestState is! NotificationSuccess) return;

      final wasUnread = latestState.notifications.any(
        (n) => n.id == event.id && !n.isRead,
      );
      final newCount =
          countResult.valueOrNull ??
          (wasUnread ? latestState.unreadCount - 1 : latestState.unreadCount);
      final updated = latestState.notifications.map((n) {
        if (n.id == event.id) return n.copyWith(isRead: true);
        return n;
      }).toList();

      emit(
        latestState.copyWith(
          notifications: updated,
          unreadCount: newCount < 0 ? 0 : newCount,
          pendingIds: {...latestState.pendingIds}..remove(event.id),
        ),
      );
    } else {
      final latestState = state;
      if (latestState is! NotificationSuccess) return;
      emit(
        latestState.copyWith(
          pendingIds: {...latestState.pendingIds}..remove(event.id),
          actionError: NotificationActionError(
            NotificationAction.markRead,
            result.errorOrNull ?? const UnknownFailure(),
          ),
        ),
      );
    }
  }

  Future<void> _onMarkedAllRead(
    NotificationMarkedAllRead event,
    Emitter<NotificationState> emit,
  ) async {
    final current = state;
    if (current is! NotificationSuccess) return;
    if (current.isMarkAllPending) return; // Đang xử lý
    if (current.pendingIds.isNotEmpty) return; // Block nếu có item đang pending

    emit(current.copyWith(isMarkAllPending: true, clearActionError: true));

    // Wait for server confirmation
    final result = await _repository.markAllNotificationsRead();

    if (result.isFailure) {
      final latestState = state;
      if (latestState is! NotificationSuccess) return;
      emit(
        latestState.copyWith(
          isMarkAllPending: false,
          actionError: NotificationActionError(
            NotificationAction.markAllRead,
            result.errorOrNull ?? const UnknownFailure(),
          ),
        ),
      );
      return;
    }

    _mutationRevision++;
    // Server có thể vừa nhận thông báo mới → lấy lại count thay vì gán 0
    final countResult = await _repository.getUnreadNotificationCount();
    final latestState = state;
    if (latestState is! NotificationSuccess) return;

    final newCount = countResult.valueOrNull ?? 0;
    emit(
      latestState.copyWith(
        notifications: latestState.notifications
            .map((n) => n.copyWith(isRead: true))
            .toList(),
        unreadCount: newCount < 0 ? 0 : newCount,
        isMarkAllPending: false,
      ),
    );
  }

  // Chỉ bỏ item khỏi list sau khi server xác nhận xóa
  Future<void> _onDeleted(
    NotificationDeleted event,
    Emitter<NotificationState> emit,
  ) async {
    final current = state;
    if (current is! NotificationSuccess) return;
    if (current.pendingIds.contains(event.id)) return; // Prevent duplicate

    emit(
      current.copyWith(
        pendingIds: {...current.pendingIds, event.id},
        clearActionError: true,
      ),
    );

    final result = await _repository.deleteNotification(event.id);

    var latestState = state;
    if (latestState is! NotificationSuccess) return;

    if (result.isFailure) {
      emit(
        latestState.copyWith(
          pendingIds: {...latestState.pendingIds}..remove(event.id),
          actionError: NotificationActionError(
            NotificationAction.delete,
            result.errorOrNull ?? const UnknownFailure(),
          ),
        ),
      );
      return;
    }

    _mutationRevision++;
    // Backend phân trang offset → xóa làm dịch trang; reload phần đã nạp
    final generation = ++_listGeneration;
    final pages = latestState.currentPage < 1 ? 1 : latestState.currentPage;
    emit(
      latestState.copyWith(
        notifications: latestState.notifications
            .where((n) => n.id != event.id)
            .toList(),
        // Chặn load more trong lúc reload
        isLoadingMore: true,
      ),
    );

    final fresh = await _fetchFresh(() async {
      final reloaded = await _reloadPages(pages);
      final data = reloaded.valueOrNull;
      return (reloaded, data == null ? null : await _resolveUnreadCount(data));
    });

    latestState = state;
    if (latestState is! NotificationSuccess) return;
    // Có reload/refresh mới hơn → để nó quyết định list
    if (generation != _listGeneration) {
      emit(
        latestState.copyWith(
          pendingIds: {...latestState.pendingIds}..remove(event.id),
        ),
      );
      return;
    }

    switch (fresh) {
      case (Success(value: final data), final reloadedCount):
        emit(
          latestState.copyWith(
            notifications: data.items,
            unreadCount: reloadedCount,
            hasMore: data.hasMore,
            currentPage: pages,
            isLoadingMore: false,
            pendingIds: {...latestState.pendingIds}..remove(event.id),
          ),
        );
      case (FailureResult(), _) || null:
        // Reload lỗi/vẫn stale: giữ list local, lấy count server, lùi 1 trang để load more nạp lại (dedupe theo id)
        final countResult = await _repository.getUnreadNotificationCount();
        final afterCount = state;
        if (afterCount is! NotificationSuccess) return;
        final count = countResult.valueOrNull ?? afterCount.unreadCount;
        emit(
          afterCount.copyWith(
            unreadCount: count < 0 ? 0 : count,
            currentPage: pages - 1,
            hasMore: true,
            isLoadingMore: false,
            pendingIds: {...afterCount.pendingIds}..remove(event.id),
          ),
        );
    }
  }

  // Fetch lại page 1..pages; unreadCount lấy từ response mới nhất
  Future<ApiResult<NotificationPage>> _reloadPages(int pages) async {
    final items = <NotificationModel>[];
    final seen = <String>{};
    var hasMore = false;
    int? unreadCount;
    for (var page = 1; page <= pages; page++) {
      final result = await _repository.getNotifications(page: page);
      final data = result.valueOrNull;
      if (data == null) {
        return Result.failure(result.errorOrNull ?? const UnknownFailure());
      }
      items.addAll(data.items.where((n) => seen.add(n.id)));
      hasMore = data.hasMore;
      unreadCount = data.unreadCount ?? unreadCount;
      if (!hasMore) break;
    }
    return Result.success((
      items: items,
      hasMore: hasMore,
      unreadCount: unreadCount,
    ));
  }
}
