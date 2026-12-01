import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/models/wishlist_item_model.dart';

@immutable
sealed class BookmarkState extends Equatable {
  const BookmarkState();

  @override
  List<Object?> get props => [];
}

final class BookmarkInitial extends BookmarkState {
  const BookmarkInitial();
}

final class BookmarkInProgress extends BookmarkState {
  const BookmarkInProgress();
}

final class BookmarkSuccess extends BookmarkState {
  const BookmarkSuccess({
    required this.items,
    this.pendingCourseIds = const {},
    this.failure,
  });

  final List<WishlistItemModel> items;

  /// Khóa đang chờ server xác nhận bỏ lưu, chặn bấm lặp
  final Set<String> pendingCourseIds;

  /// One-shot: lỗi khi bỏ lưu (đã rollback)
  final Failure? failure;

  /// `failure` là one-shot: không truyền thì reset về null
  BookmarkSuccess copyWith({
    List<WishlistItemModel>? items,
    Set<String>? pendingCourseIds,
    Failure? failure,
  }) {
    return BookmarkSuccess(
      items: List.of(items ?? this.items),
      pendingCourseIds: Set.of(pendingCourseIds ?? this.pendingCourseIds),
      failure: failure,
    );
  }

  @override
  List<Object?> get props => [items, pendingCourseIds, failure];
}

final class BookmarkFailure extends BookmarkState {
  const BookmarkFailure(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
