import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/data/groups/group_errors.dart';
import 'package:study/features/student/data/groups/group_models.dart';

enum GroupPagedStatus { initial, loading, success, failure }

/// Thao tác item vừa thành công, để màn hình đồng bộ phần khác.
enum GroupItemAction { approve, reject, remove, ban, role, unban }

/// State list phân trang dùng chung: nhóm / thành viên / yêu cầu.
@immutable
class GroupPagedState<T> extends Equatable {
  const GroupPagedState({
    this.status = GroupPagedStatus.initial,
    this.items = const [],
    this.total = 0,
    this.page = 0,
    this.keyword = '',
    this.privacy,
    this.failure,
    this.isLoadingMore = false,
    this.loadMoreFailure,
    this.busyIds = const {},
    this.actionFailure,
    this.actionSeq = 0,
    this.lastAction,
    this.changeSeq = 0,
  });

  final GroupPagedStatus status;
  final List<T> items;
  final int total;

  /// Trang cuối đã tải (0 = chưa tải).
  final int page;

  /// Bộ lọc khám phá (rỗng/null = tất cả).
  final String keyword;
  final GroupPrivacy? privacy;
  final Failure? failure;
  final bool isLoadingMore;
  final Failure? loadMoreFailure;

  /// Item đang chạy action → khoá nút, chống bấm lặp.
  final Set<String> busyIds;

  /// Lỗi action gần nhất; [actionSeq] tăng mỗi lần để listener luôn bắt.
  final Failure? actionFailure;
  final int actionSeq;

  /// Action thành công gần nhất; [changeSeq] tăng mỗi lần.
  final GroupItemAction? lastAction;
  final int changeSeq;

  bool get hasMore => items.length < total && page < groupMaxPages;

  bool get isFiltered => keyword.isNotEmpty || privacy != null;

  bool isBusy(String id) => busyIds.contains(id);

  GroupPagedState<T> copyWith({
    GroupPagedStatus? status,
    List<T>? items,
    int? total,
    int? page,
    String? keyword,
    GroupPrivacy? Function()? privacy,
    Failure? Function()? failure,
    bool? isLoadingMore,
    Failure? Function()? loadMoreFailure,
    Set<String>? busyIds,
    Failure? Function()? actionFailure,
    int? actionSeq,
    GroupItemAction? lastAction,
    int? changeSeq,
  }) => GroupPagedState<T>(
    status: status ?? this.status,
    items: items != null ? List.unmodifiable(items) : this.items,
    total: total ?? this.total,
    page: page ?? this.page,
    keyword: keyword ?? this.keyword,
    privacy: privacy != null ? privacy() : this.privacy,
    failure: failure != null ? failure() : this.failure,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    loadMoreFailure: loadMoreFailure != null
        ? loadMoreFailure()
        : this.loadMoreFailure,
    busyIds: busyIds != null ? Set.unmodifiable(busyIds) : this.busyIds,
    actionFailure: actionFailure != null ? actionFailure() : this.actionFailure,
    actionSeq: actionSeq ?? this.actionSeq,
    lastAction: lastAction ?? this.lastAction,
    changeSeq: changeSeq ?? this.changeSeq,
  );

  @override
  List<Object?> get props => [
    status,
    List.of(items),
    total,
    page,
    keyword,
    privacy,
    failure,
    isLoadingMore,
    loadMoreFailure,
    Set.of(busyIds),
    actionFailure,
    actionSeq,
    lastAction,
    changeSeq,
  ];
}

/// Base cubit: tải trang, load more, action theo item (chống lặp).
abstract class GroupPagedCubit<T> extends Cubit<GroupPagedState<T>> {
  GroupPagedCubit() : super(GroupPagedState<T>());

  // Tăng mỗi lần tải lại → bỏ response cũ về muộn
  int _request = 0;

  @protected
  Future<ApiResult<GroupPage<T>>> fetch(
    int page,
    String keyword,
    GroupPrivacy? privacy,
  );

  /// Id dùng cho busy/dedupe/xoá item.
  String idOf(T item);

  Future<void> load() => _loadFirst(keepItems: false);

  /// Pull-to-refresh / đồng bộ sau action: giữ list cũ tới khi có data,
  /// rồi thay bằng trang 1 (các trang sau tải lại qua "Xem thêm").
  Future<void> refresh() => _loadFirst(keepItems: true);

  /// List chưa mở thì để lần mở đầu tự tải.
  Future<void> refreshIfLoaded() async {
    if (state.status == GroupPagedStatus.initial) return;
    await refresh();
  }

  @protected
  Future<void> loadWithFilter(String keyword, GroupPrivacy? privacy) =>
      _loadFirst(keepItems: false, keyword: keyword, privacy: () => privacy);

  Future<void> _loadFirst({
    required bool keepItems,
    String? keyword,
    GroupPrivacy? Function()? privacy,
  }) async {
    final request = ++_request;
    final kw = keyword ?? state.keyword;
    final pv = privacy != null ? privacy() : state.privacy;
    emit(
      state.copyWith(
        status: GroupPagedStatus.loading,
        items: keepItems ? state.items : const [],
        total: keepItems ? state.total : 0,
        page: keepItems ? state.page : 0,
        keyword: kw,
        privacy: () => pv,
        failure: () => null,
        isLoadingMore: false,
        loadMoreFailure: () => null,
      ),
    );
    final result = await fetch(1, kw, pv);
    if (isClosed || request != _request) return;
    result.when(
      success: (page) => emit(
        state.copyWith(
          status: GroupPagedStatus.success,
          items: page.items,
          total: page.total,
          page: 1,
        ),
      ),
      failure: (failure) => emit(
        state.copyWith(
          status: GroupPagedStatus.failure,
          failure: () => failure,
        ),
      ),
    );
  }

  Future<void> loadMore() async {
    if (state.status != GroupPagedStatus.success ||
        state.isLoadingMore ||
        !state.hasMore) {
      return;
    }
    final request = _request;
    final nextPage = state.page + 1;
    emit(state.copyWith(isLoadingMore: true, loadMoreFailure: () => null));
    final result = await fetch(nextPage, state.keyword, state.privacy);
    if (isClosed || request != _request) return;
    result.when(
      success: (page) {
        // Dedupe theo id: item bị xoá/thêm làm lệch offset
        final seen = state.items.map(idOf).toSet();
        emit(
          state.copyWith(
            items: [
              ...state.items,
              ...page.items.where((i) => seen.add(idOf(i))),
            ],
            total: page.total,
            // Trang rỗng → dừng để không gọi vô hạn
            page: page.items.isEmpty ? groupMaxPages : nextPage,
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
    GroupItemAction action,
    Future<ApiResult<void>> Function() call, {
    T Function(T item)? update,
  }) async {
    // Prevent duplicate request
    if (state.isBusy(id) || !state.items.any((i) => idOf(i) == id)) return;
    emit(state.copyWith(busyIds: {...state.busyIds, id}));
    final result = await call();
    if (isClosed) return;
    final busy = {...state.busyIds}..remove(id);
    result.when(
      success: (_) => emit(
        // [update] != null → sửa item tại chỗ thay vì bỏ khỏi list
        (update == null ? _removed(id) : _updated(id, update)).copyWith(
          busyIds: busy,
          lastAction: action,
          changeSeq: state.changeSeq + 1,
        ),
      ),
      failure: (failure) {
        final base = failure.isGroupItemGone ? _removed(id) : state;
        emit(
          base.copyWith(
            busyIds: busy,
            actionFailure: () => failure,
            actionSeq: state.actionSeq + 1,
          ),
        );
      },
    );
    // Mất quyền / không còn là thành viên → tải lại để list theo server
    final failure = result.errorOrNull;
    if (failure != null &&
        (failure.groupError == GroupErrorKind.notMember ||
            failure.groupError == GroupErrorKind.forbidden)) {
      await refresh();
    }
  }

  GroupPagedState<T> _updated(String id, T Function(T item) update) =>
      state.copyWith(
        items: [for (final i in state.items) idOf(i) == id ? update(i) : i],
      );

  GroupPagedState<T> _removed(String id) {
    final before = state.items.length;
    final items = state.items.where((i) => idOf(i) != id).toList();
    final removed = before - items.length;
    return state.copyWith(
      items: items,
      total: (state.total - removed).clamp(0, 1 << 31),
    );
  }
}
