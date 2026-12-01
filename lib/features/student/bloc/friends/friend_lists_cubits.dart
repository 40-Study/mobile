import 'dart:async';

import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/friends/friend_paged_cubit.dart';
import 'package:study/features/student/data/friends/friend_models.dart';
import 'package:study/features/student/data/friends/friends_repository.dart';

const friendKeywordDebounce = Duration(milliseconds: 400);

/// B1 + B5: danh sách bạn, lọc theo tên, huỷ kết bạn / chặn.
class FriendListCubit extends FriendPagedCubit<FriendItem> {
  FriendListCubit(this._repository, {this.debounce = friendKeywordDebounce});

  final FriendsRepository _repository;
  final Duration debounce;
  Timer? _debounce;

  @override
  Future<ApiResult<FriendPage<FriendItem>>> fetch(int page, String keyword) =>
      _repository.listFriends(page: page, keyword: keyword);

  @override
  String idOf(FriendItem item) => item.user.id;

  /// Gõ ô lọc: debounce rồi tải lại trang 1.
  void keywordChanged(String keyword) {
    final kw = keyword.trim();
    _debounce?.cancel();
    if (kw == state.keyword) return;
    _debounce = Timer(debounce, () {
      if (!isClosed) loadWithKeyword(kw);
    });
  }

  Future<void> unfriend(String userId) => runItemAction(
    userId,
    FriendAction.unfriend,
    () => _repository.unfriend(userId),
  );

  Future<void> block(String userId) => runItemAction(
    userId,
    FriendAction.block,
    () => _repository.block(userId),
  );

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}

/// B2: lời mời nhận (chấp nhận/từ chối) hoặc đã gửi (huỷ).
class FriendRequestsCubit extends FriendPagedCubit<FriendRequest> {
  FriendRequestsCubit(this._repository, this.direction);

  final FriendsRepository _repository;
  final FriendRequestDirection direction;

  @override
  Future<ApiResult<FriendPage<FriendRequest>>> fetch(int page, String _) =>
      _repository.listRequests(direction, page: page);

  @override
  String idOf(FriendRequest item) => item.id;

  Future<void> accept(String requestId) async {
    if (direction != FriendRequestDirection.incoming) return;
    await runItemAction(
      requestId,
      FriendAction.accept,
      () => _repository.acceptRequest(requestId),
    );
  }

  Future<void> decline(String requestId) async {
    if (direction != FriendRequestDirection.incoming) return;
    await runItemAction(
      requestId,
      FriendAction.decline,
      () => _repository.declineRequest(requestId),
    );
  }

  Future<void> cancel(String requestId) async {
    if (direction != FriendRequestDirection.outgoing) return;
    await runItemAction(
      requestId,
      FriendAction.cancel,
      () => _repository.cancelRequest(requestId),
    );
  }
}

/// B5: danh sách đã chặn + bỏ chặn.
class BlockedUsersCubit extends FriendPagedCubit<FriendBlock> {
  BlockedUsersCubit(this._repository);

  final FriendsRepository _repository;

  @override
  Future<ApiResult<FriendPage<FriendBlock>>> fetch(int page, String _) =>
      _repository.listBlocks(page: page);

  @override
  String idOf(FriendBlock item) => item.user.id;

  Future<void> unblock(String userId) => runItemAction(
    userId,
    FriendAction.unblock,
    () => _repository.unblock(userId),
  );
}
