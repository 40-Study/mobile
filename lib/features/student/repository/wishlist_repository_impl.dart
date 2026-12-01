import 'dart:async';

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/data/bookmark_storage.dart';
import 'package:study/features/student/data/models/wishlist_item_model.dart';
import 'package:study/features/student/data/wishlist_api_client.dart';
import 'package:study/features/student/repository/wishlist_repository.dart';

class WishlistRepositoryImpl implements WishlistRepository {
  WishlistRepositoryImpl({
    required WishlistApiClient apiClient,
    required BookmarkStorage legacyStorage,
  }) : _api = apiClient,
       _legacyStorage = legacyStorage;

  final WishlistApiClient _api;
  final BookmarkStorage _legacyStorage;
  final _changes = StreamController<WishlistChange>.broadcast();
  bool _legacyPurged = false;

  @override
  Stream<WishlistChange> get changes => _changes.stream;

  @override
  Future<List<WishlistItemModel>> getWishlist() async {
    await _purgeLegacy();
    final response = await _guard(_api.getWishlist);
    final items = _data(response)?['items'];
    if (items is! List) return [];
    return items
        .whereType<Map<String, dynamic>>()
        .map(WishlistItemModel.fromJson)
        .where((i) => i.courseId.isNotEmpty)
        .toList();
  }

  @override
  Future<Set<String>> getWishlistIds() async {
    await _purgeLegacy();
    final response = await _guard(_api.getWishlistIds);
    final ids = _data(response)?['course_ids'];
    if (ids is! List) return {};
    return ids.map((e) => e.toString()).toSet();
  }

  @override
  Future<void> add(String courseId) async {
    await _guard(() => _api.addToWishlist({'course_id': courseId}));
    _changes.add(WishlistChange(courseId, saved: true));
  }

  @override
  Future<void> remove(String courseId) async {
    await _guard(() => _api.removeFromWishlist(courseId));
    _changes.add(WishlistChange(courseId, saved: false));
  }

  // Bookmark local cũ không có owner id → không upload, chỉ xóa một lần
  Future<void> _purgeLegacy() async {
    if (_legacyPurged) return;
    _legacyPurged = true;
    try {
      await _legacyStorage.clear();
    } catch (_) {
      // Xóa lỗi không chặn wishlist server
    }
  }

  Map<String, dynamic>? _data(HttpResponse<dynamic> response) {
    final body = response.data;
    if (body is! Map<String, dynamic>) return null;
    final data = body['data'];
    return data is Map<String, dynamic> ? data : null;
  }

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      throw WishlistException(_mapError(e));
    }
  }

  WishlistErrorType _mapError(DioException e) {
    final failure = e.error;
    final status =
        e.response?.statusCode ??
        (failure is ServerFailure ? failure.statusCode : null);
    if (status == 401 || failure is UnauthorizedFailure) {
      return WishlistErrorType.unauthorized;
    }
    if (status == 404) return WishlistErrorType.notFound;
    if (failure is NetworkFailure) return WishlistErrorType.network;
    return switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError => WishlistErrorType.network,
      _ => WishlistErrorType.unknown,
    };
  }
}
