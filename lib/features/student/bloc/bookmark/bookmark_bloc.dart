import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/bloc/bookmark/bookmark_event.dart';
import 'package:study/features/student/bloc/bookmark/bookmark_state.dart';
import 'package:study/features/student/repository/wishlist_repository.dart';

/// Danh sách khóa đã lưu, nguồn duy nhất là `GET /api/wishlist`.
class BookmarkBloc extends Bloc<BookmarkEvent, BookmarkState> {
  BookmarkBloc(this._repository) : super(const BookmarkInitial()) {
    on<BookmarkStarted>(_onStarted);
    on<BookmarkRemoved>(_onRemoved);
    on<BookmarkWishlistSynced>(_onWishlistChanged);
    // Sync khi màn khác (course detail, explore) lưu/bỏ lưu
    _changesSub = _repository.changes.listen(
      (change) => add(BookmarkWishlistSynced(change)),
    );
  }

  final WishlistRepository _repository;
  int _snapshotVersion = 0;
  int _loadVersion = 0;
  bool _reloadAfterMutation = false;
  late final StreamSubscription<WishlistChange> _changesSub;

  Future<void> _onStarted(
    BookmarkStarted event,
    Emitter<BookmarkState> emit,
  ) async {
    if (state is! BookmarkSuccess) emit(const BookmarkInProgress());
    await _load(emit);
  }

  Future<void> _load(Emitter<BookmarkState> emit) async {
    final current = state;
    if (current is BookmarkSuccess && current.pendingCourseIds.isNotEmpty) {
      _reloadAfterMutation = true;
      return;
    }
    final loadVersion = ++_loadVersion;
    final version = _snapshotVersion;
    bool stale() {
      if (loadVersion != _loadVersion || isClosed) return true;
      if (version == _snapshotVersion) return false;
      add(const BookmarkStarted());
      return true;
    }

    try {
      final items = await _repository.getWishlist();
      if (stale()) return;
      final latest = state;
      final pending = latest is BookmarkSuccess
          ? latest.pendingCourseIds
          : const <String>{};
      emit(
        BookmarkSuccess(
          items: items
              .where((item) => !pending.contains(item.courseId))
              .toList(),
          pendingCourseIds: pending,
        ),
      );
    } catch (e) {
      if (stale()) return;
      final failure = e is WishlistException
          ? e.failure
          : const UnknownFailure();
      final latest = state;
      // Reload lỗi thì giữ list đang hiển thị
      emit(
        latest is BookmarkSuccess
            ? latest.copyWith(failure: failure)
            : BookmarkFailure(failure),
      );
    }
  }

  Future<void> _onRemoved(
    BookmarkRemoved event,
    Emitter<BookmarkState> emit,
  ) async {
    final current = state;
    if (current is! BookmarkSuccess) return;
    // Prevent duplicate request
    if (current.pendingCourseIds.contains(event.courseId)) return;
    final index = current.items.indexWhere((i) => i.courseId == event.courseId);
    if (index < 0) return;
    final removed = current.items[index];

    ++_snapshotVersion;
    // Optimistic update
    emit(
      current.copyWith(
        items: current.items
            .where((i) => i.courseId != event.courseId)
            .toList(),
        pendingCourseIds: {...current.pendingCourseIds, event.courseId},
      ),
    );

    try {
      await _repository.remove(event.courseId);
      ++_snapshotVersion;
      final latest = state;
      if (latest is! BookmarkSuccess) return;
      emit(
        latest.copyWith(
          pendingCourseIds: {...latest.pendingCourseIds}
            ..remove(event.courseId),
        ),
      );
    } catch (e) {
      ++_snapshotVersion;
      final latest = state;
      if (latest is! BookmarkSuccess) return;
      // Rollback đúng vị trí cũ
      final items = List.of(latest.items);
      if (!items.any((i) => i.courseId == event.courseId)) {
        items.insert(index.clamp(0, items.length), removed);
      }
      emit(
        latest.copyWith(
          items: items,
          pendingCourseIds: {...latest.pendingCourseIds}
            ..remove(event.courseId),
          failure: e is WishlistException ? e.failure : const UnknownFailure(),
        ),
      );
    } finally {
      final latest = state;
      if (_reloadAfterMutation &&
          latest is BookmarkSuccess &&
          latest.pendingCourseIds.isEmpty) {
        _reloadAfterMutation = false;
        if (!isClosed) add(const BookmarkStarted());
      }
    }
  }

  Future<void> _onWishlistChanged(
    BookmarkWishlistSynced event,
    Emitter<BookmarkState> emit,
  ) async {
    final current = state;
    if (current is! BookmarkSuccess) {
      await _load(emit);
      return;
    }
    final change = event.change;
    if (current.pendingCourseIds.contains(change.courseId)) return;
    ++_snapshotVersion;
    final has = current.items.any((i) => i.courseId == change.courseId);
    if (change.saved && !has) {
      // Cần thông tin khóa từ server
      await _load(emit);
    } else if (!change.saved && has) {
      emit(
        current.copyWith(
          items: current.items
              .where((i) => i.courseId != change.courseId)
              .toList(),
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    await _changesSub.cancel();
    return super.close();
  }
}
