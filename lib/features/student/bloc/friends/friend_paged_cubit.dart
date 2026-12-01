import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/data/friends/friend_errors.dart';
import 'package:study/features/student/data/friends/friend_models.dart';

enum FriendPagedStatus { initial, loading, success, failure }

/// Thao tác vừa thành công, để màn hình đồng bộ list/tóm tắt khác.
enum FriendAction { accept, decline, cancel, unfriend, block, unblock }

/// State list phân trang dùng chung cho bạn bè / lời mời / đã chặn.
@immutable
class FriendPagedState<T> extends Equatable {
  const FriendPagedState({
    this.status = FriendPagedStatus.initial,
    this.items = const [],
    this.total = 0,
    this.page = 0,
    this.keyword = '',
    this.failure,
    this.isLoadingMore = false,
    this.loadMoreFailure,
    this.busyIds = const {},
    this.actionFailure,
    this.actionSeq = 0,
    this.lastAction,
    this.lastActionItem,
    this.changeSeq = 0,
  });

  final FriendPagedStatus status;
  final List<T> items;
  final int total;

  /// Trang cuối đã tải (0 = chưa tải).
  final int page;

  /// Lọc trong danh sách bạn (rỗng = tất cả).
  final String keyword;
  final Failure? failure;
  final bool isLoadingMore;
  final Failure? loadMoreFailure;

  /// Item đang chạy action → khoá nút, chống bấm lặp.
  final Set<String> busyIds;

  /// Lỗi action gần nhất; [actionSeq] tăng mỗi lần để listener luôn bắt.
  final Failure? actionFailure;
  final int actionSeq;

  /// Action thành công gần nhất; [changeSeq] tăng mỗi lần.
  final FriendAction? lastAction;

  /// Item vừa xử lý (để đồng bộ kết quả tìm kiếm theo user).
  final T? lastActionItem;
  final int changeSeq;

  bool get hasMore => items.length < total && page < friendMaxPages;

  bool isBusy(String id) => busyIds.contains(id);

  FriendPagedState<T> copyWith({
    FriendPagedStatus? status,
    List<T>? items,
    int? total,
    int? page,
    String? keyword,
    Failure? Function()? failure,
    bool? isLoadingMore,
    Failure? Function()? loadMoreFailure,
    Set<String>? busyIds,
    Failure? Function()? actionFailure,
    int? actionSeq,
    FriendAction? lastAction,
    T? lastActionItem,
    int? changeSeq,
  }) => FriendPagedState<T>(
    status: status ?? this.status,
    items: items != null ? List.unmodifiable(items) : this.items,
    total: total ?? this.total,
    page: page ?? this.page,
    keyword: keyword ?? this.keyword,
    failure: failure != null ? failure() : this.failure,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    loadMoreFailure: loadMoreFailure != null
        ? loadMoreFailure()
        : this.loadMoreFailure,
    busyIds: busyIds != null ? Set.unmodifiable(busyIds) : this.busyIds,
    actionFailure: actionFailure != null ? actionFailure() : this.actionFailure,
    actionSeq: actionSeq ?? this.actionSeq,
    lastAction: lastAction ?? this.lastAction,
    lastActionItem: lastActionItem ?? this.lastActionItem,
    changeSeq: changeSeq ?? this.changeSeq,
  );

  @override
  List<Object?> get props => [
    status,
    List.of(items),
    total,
    page,
    keyword,
    failure,
    isLoadingMore,
    loadMoreFailure,
    Set.of(busyIds),
    actionFailure,
    actionSeq,
    lastAction,
    lastActionItem,
    changeSeq,
  ];
}

/// Base cubit: tải trang, load more, action theo item (chống lặp).
abstract class FriendPagedCubit<T> extends Cubit<FriendPagedState<T>> {
  FriendPagedCubit() : super(FriendPagedState<T>());

  // Tăng mỗi lần tải lại → bỏ response cũ về muộn
  int _request = 0;
  int _bgRequest = 0;

  // Id đã xoá sau khi load bắt đầu → lọc khỏi response về muộn
  final _removedIds = <String>{};

  @protected
  Future<ApiResult<FriendPage<T>>> fetch(int page, String keyword);

  /// Id dùng cho busy/dedupe/xoá item.
  String idOf(T item);

  Future<void> load() => _loadFirst(keepItems: false);

  /// Pull-to-refresh / đồng bộ sau action ở tab khác: giữ list cũ.
  Future<void> refresh() => _loadFirst(keepItems: true);

  /// Đồng bộ nền (tab khác / realtime / poll): tải lại trang 1 rồi merge
  /// theo id, giữ các trang đã tải; không spinner, lỗi thì im lặng.
  /// Bỏ qua khi tab chưa tải, đang tải hoặc đang load more.
  Future<void> refreshIfLoaded() async {
    if (isClosed ||
        state.status != FriendPagedStatus.success ||
        state.isLoadingMore) {
      return;
    }
    // Không tăng _request → không huỷ load/loadMore của người dùng
    final request = _request;
    final bg = ++_bgRequest;
    final result = await fetch(1, state.keyword);
    if (isClosed ||
        request != _request ||
        bg != _bgRequest ||
        state.status != FriendPagedStatus.success) {
      return;
    }
    final page = result.valueOrNull;
    if (page == null) return;
    final fresh = _withoutRemoved(page.items);
    final freshIds = fresh.map(idOf).toSet();
    // Trang 1 cũ được thay bằng trang 1 mới; các trang sau giữ nguyên
    final tail = state.items
        .skip(friendPageSize)
        .where((i) => !freshIds.contains(idOf(i)));
    emit(
      state.copyWith(
        items: [...fresh, ...tail],
        total: page.total - _countRemoved(page.items),
      ),
    );
  }

  @protected
  Future<void> loadWithKeyword(String keyword) =>
      _loadFirst(keepItems: false, keyword: keyword);

  Future<void> _loadFirst({required bool keepItems, String? keyword}) async {
    final request = ++_request;
    _removedIds.clear();
    final kw = keyword ?? state.keyword;
    emit(
      state.copyWith(
        status: FriendPagedStatus.loading,
        items: keepItems ? state.items : const [],
        total: keepItems ? state.total : 0,
        page: keepItems ? state.page : 0,
        keyword: kw,
        failure: () => null,
        isLoadingMore: false,
        loadMoreFailure: () => null,
      ),
    );
    final result = await fetch(1, kw);
    if (isClosed || request != _request) return;
    result.when(
      success: (page) => emit(
        state.copyWith(
          status: FriendPagedStatus.success,
          items: _withoutRemoved(page.items),
          total: page.total - _countRemoved(page.items),
          page: 1,
        ),
      ),
      failure: (failure) => emit(
        state.copyWith(
          status: FriendPagedStatus.failure,
          failure: () => failure,
        ),
      ),
    );
  }

  Future<void> loadMore() async {
    if (state.status != FriendPagedStatus.success ||
        state.isLoadingMore ||
        !state.hasMore) {
      return;
    }
    final request = _request;
    final nextPage = state.page + 1;
    emit(state.copyWith(isLoadingMore: true, loadMoreFailure: () => null));
    final result = await fetch(nextPage, state.keyword);
    if (isClosed || request != _request) return;
    result.when(
      success: (page) {
        // Dedupe theo id: item bị xoá/thêm làm lệch offset
        final seen = state.items.map(idOf).toSet();
        emit(
          state.copyWith(
            items: [
              ...state.items,
              ..._withoutRemoved(page.items).where((i) => seen.add(idOf(i))),
            ],
            total: page.total - _countRemoved(page.items),
            // Trang rỗng → dừng để không gọi vô hạn
            page: page.items.isEmpty ? friendMaxPages : nextPage,
            isLoadingMore: false,
          ),
        );
      },
      failure: (failure) => emit(
        state.copyWith(isLoadingMore: false, loadMoreFailure: () => failure),
      ),
    );
  }

  /// Action trên item [id]; thành công/item đã cũ → bỏ khỏi list.
  @protected
  Future<void> runItemAction(
    String id,
    FriendAction action,
    Future<ApiResult<void>> Function() call,
  ) async {
    // Cubit có thể đóng trong lúc chờ dialog xác nhận
    if (isClosed) return;
    // Prevent duplicate request
    if (state.isBusy(id) || !state.items.any((i) => idOf(i) == id)) return;
    emit(state.copyWith(busyIds: {...state.busyIds, id}));
    final result = await call();
    if (isClosed) return;
    final busy = {...state.busyIds}..remove(id);
    final item = state.items.where((i) => idOf(i) == id).firstOrNull;
    result.when(
      success: (_) => emit(
        _removed(id).copyWith(
          busyIds: busy,
          lastAction: action,
          lastActionItem: item,
          changeSeq: state.changeSeq + 1,
        ),
      ),
      failure: (failure) {
        final base = failure.isFriendStale ? _removed(id) : state;
        emit(
          base.copyWith(
            busyIds: busy,
            actionFailure: () => failure,
            actionSeq: state.actionSeq + 1,
          ),
        );
      },
    );
  }

  List<T> _withoutRemoved(List<T> items) =>
      items.where((i) => !_removedIds.contains(idOf(i))).toList();

  int _countRemoved(List<T> items) =>
      items.where((i) => _removedIds.contains(idOf(i))).length;

  FriendPagedState<T> _removed(String id) {
    _removedIds.add(id);
    final before = state.items.length;
    final items = state.items.where((i) => idOf(i) != id).toList();
    final removed = before - items.length;
    return state.copyWith(
      items: items,
      total: (state.total - removed).clamp(0, 1 << 31),
    );
  }
}
