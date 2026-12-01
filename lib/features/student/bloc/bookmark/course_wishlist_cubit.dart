import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/bloc/bookmark/course_wishlist_state.dart';
import 'package:study/features/student/repository/wishlist_repository.dart';

/// Nút tim trên list/card khóa học, optimistic + rollback theo server.
class CourseWishlistCubit extends Cubit<CourseWishlistState> {
  CourseWishlistCubit(this._repository) : super(const CourseWishlistState()) {
    // Sync khi course detail lưu/bỏ lưu
    _changesSub = _repository.changes.listen(_onChanged);
  }

  final WishlistRepository _repository;
  int _lookupVersion = 0;
  int _membershipRevision = 0;
  late final StreamSubscription<WishlistChange> _changesSub;

  Future<void> load() async {
    final version = ++_lookupVersion;
    final revision = _membershipRevision;
    emit(state.copyWith(status: CourseWishlistStatus.loading));
    try {
      final ids = await _repository.getWishlistIds();
      if (isClosed || version != _lookupVersion) return;
      if (revision != _membershipRevision) {
        await load();
        return;
      }
      final merged = Set.of(ids);
      for (final id in state.pendingIds) {
        state.isSaved(id) ? merged.add(id) : merged.remove(id);
      }
      emit(
        state.copyWith(status: CourseWishlistStatus.success, savedIds: merged),
      );
    } catch (error) {
      if (isClosed || version != _lookupVersion) return;
      emit(
        state.copyWith(
          status: CourseWishlistStatus.failure,
          failure: _failureOf(error),
        ),
      );
    }
  }

  Future<void> toggle(String courseId) async {
    // Prevent duplicate request
    if (state.status != CourseWishlistStatus.success ||
        courseId.isEmpty ||
        state.pendingIds.contains(courseId)) {
      return;
    }
    final target = !state.isSaved(courseId);

    // Optimistic update
    emit(
      state.copyWith(
        savedIds: _apply(state.savedIds, courseId, saved: target),
        pendingIds: {...state.pendingIds, courseId},
      ),
    );

    Failure? failure;
    try {
      if (target) {
        await _repository.add(courseId);
      } else {
        await _repository.remove(courseId);
      }
    } catch (error) {
      failure = _failureOf(error);
    }
    if (isClosed) return;
    ++_membershipRevision;

    emit(
      state.copyWith(
        // Rollback khi server lỗi
        savedIds: _apply(
          state.savedIds,
          courseId,
          saved: failure == null ? target : !target,
        ),
        pendingIds: {...state.pendingIds}..remove(courseId),
        failure: failure,
      ),
    );
  }

  void _onChanged(WishlistChange change) {
    if (isClosed || state.pendingIds.contains(change.courseId)) return;
    ++_membershipRevision;
    emit(
      state.copyWith(
        savedIds: _apply(state.savedIds, change.courseId, saved: change.saved),
      ),
    );
  }

  Failure _failureOf(Object error) =>
      error is WishlistException ? error.failure : const UnknownFailure();

  Set<String> _apply(Set<String> ids, String courseId, {required bool saved}) {
    final next = Set.of(ids);
    saved ? next.add(courseId) : next.remove(courseId);
    return next;
  }

  @override
  Future<void> close() async {
    await _changesSub.cancel();
    return super.close();
  }
}
