import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';

enum CourseWishlistStatus { initial, loading, success, failure }

/// Trạng thái nút tim trên card khóa học (theo `GET /api/wishlist/ids`).
@immutable
class CourseWishlistState extends Equatable {
  const CourseWishlistState({
    this.status = CourseWishlistStatus.initial,
    this.savedIds = const {},
    this.pendingIds = const {},
    this.failure,
  });

  final CourseWishlistStatus status;
  final Set<String> savedIds;

  /// Khóa đang chờ server, chặn bấm lặp
  final Set<String> pendingIds;

  /// One-shot: lỗi toggle (đã rollback)
  final Failure? failure;

  bool isSaved(String courseId) => savedIds.contains(courseId);

  /// `failure` là one-shot: không truyền thì reset về null
  CourseWishlistState copyWith({
    CourseWishlistStatus? status,
    Set<String>? savedIds,
    Set<String>? pendingIds,
    Failure? failure,
  }) {
    return CourseWishlistState(
      status: status ?? this.status,
      savedIds: Set.of(savedIds ?? this.savedIds),
      pendingIds: Set.of(pendingIds ?? this.pendingIds),
      failure: failure,
    );
  }

  @override
  List<Object?> get props => [status, savedIds, pendingIds, failure];
}
