import 'package:equatable/equatable.dart';
import 'package:study/features/student/repository/wishlist_repository.dart';

sealed class BookmarkEvent extends Equatable {
  const BookmarkEvent();

  @override
  List<Object?> get props => [];
}

/// Load (hoặc reload) wishlist từ server
final class BookmarkStarted extends BookmarkEvent {
  const BookmarkStarted();
}

/// Bỏ lưu khóa [courseId], optimistic rồi rollback nếu server lỗi
final class BookmarkRemoved extends BookmarkEvent {
  const BookmarkRemoved(this.courseId);

  final String courseId;

  @override
  List<Object?> get props => [courseId];
}

/// Internal: repository báo server đã đổi wishlist (từ màn khác)
final class BookmarkWishlistSynced extends BookmarkEvent {
  const BookmarkWishlistSynced(this.change);

  final WishlistChange change;

  @override
  List<Object?> get props => [change];
}
