import 'package:equatable/equatable.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/models/wishlist_item_model.dart';

enum WishlistErrorType { unauthorized, network, notFound, unknown }

/// Lỗi wishlist đã map theo HTTP status/Failure; UI map [failure] sang l10n.
class WishlistException extends Equatable implements Exception {
  const WishlistException(this.type);

  final WishlistErrorType type;

  // Không mang chuỗi UI, presentation map theo loại Failure
  Failure get failure => switch (type) {
    WishlistErrorType.unauthorized => const UnauthorizedFailure(),
    WishlistErrorType.network => const NetworkFailure(),
    WishlistErrorType.notFound => const ServerFailure(statusCode: 404),
    WishlistErrorType.unknown => const UnknownFailure(),
  };

  @override
  List<Object?> get props => [type];

  @override
  String toString() => 'WishlistException($type)';
}

/// Server đã xác nhận khóa [courseId] được lưu/bỏ lưu.
class WishlistChange extends Equatable {
  const WishlistChange(this.courseId, {required this.saved});

  final String courseId;
  final bool saved;

  @override
  List<Object?> get props => [courseId, saved];
}

/// Wishlist khóa học trên server, không cache để đổi tài khoản không lẫn dữ liệu.
abstract class WishlistRepository {
  /// Thay đổi đã được server xác nhận, để các màn khác sync nút tim
  Stream<WishlistChange> get changes;

  Future<List<WishlistItemModel>> getWishlist();

  Future<Set<String>> getWishlistIds();

  Future<void> add(String courseId);

  Future<void> remove(String courseId);
}
