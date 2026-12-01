import 'package:dio/dio.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/features/student/data/friends/friend_errors.dart';
import 'package:study/features/student/data/friends/friend_models.dart';
import 'package:study/features/student/data/friends/friends_api_client.dart';

/// Bạn bè học sinh; không cache để quan hệ luôn theo server.
abstract class FriendsRepository {
  Future<ApiResult<FriendPage<FriendItem>>> listFriends({
    int page = 1,
    String? keyword,
  });

  Future<ApiResult<FriendSummary>> summary();

  Future<ApiResult<FriendPage<FriendRequest>>> listRequests(
    FriendRequestDirection direction, {
    int page = 1,
  });

  Future<ApiResult<FriendSendResult>> sendRequest(String userId);

  Future<ApiResult<void>> acceptRequest(String requestId);

  Future<ApiResult<void>> declineRequest(String requestId);

  Future<ApiResult<void>> cancelRequest(String requestId);

  /// Query đã trim, ≥ [friendSearchMinChars] ký tự.
  Future<ApiResult<List<FriendSearchUser>>> search(String query);

  Future<ApiResult<FriendRelationship>> relationship(String userId);

  Future<ApiResult<FriendPage<FriendBlock>>> listBlocks({int page = 1});

  Future<ApiResult<void>> block(String userId);

  Future<ApiResult<void>> unblock(String userId);

  Future<ApiResult<void>> unfriend(String userId);
}

class FriendsRepositoryImpl implements FriendsRepository {
  FriendsRepositoryImpl(this._api);

  final FriendsApiClient _api;

  static const _notFound = ServerFailure(statusCode: 404);
  static const _tooShort = ServerFailure(
    statusCode: 400,
    code: friendQueryTooShortCode,
  );

  @override
  Future<ApiResult<FriendPage<FriendItem>>> listFriends({
    int page = 1,
    String? keyword,
  }) => _guard(() async {
    final kw = keyword?.trim();
    final res = await _api.listFriends(
      page: page,
      limit: friendPageSize,
      keyword: kw == null || kw.isEmpty ? null : kw,
    );
    return _parse(
      res.data,
      (d) => FriendPage.tryParse(d, 'friends', FriendItem.tryParse),
    );
  });

  @override
  Future<ApiResult<FriendSummary>> summary() => _guard(() async {
    final res = await _api.summary();
    return _parse(res.data, FriendSummary.tryParse);
  });

  @override
  Future<ApiResult<FriendPage<FriendRequest>>> listRequests(
    FriendRequestDirection direction, {
    int page = 1,
  }) => _guard(() async {
    final res = await _api.listRequests(
      direction: direction.apiValue,
      page: page,
      limit: friendPageSize,
    );
    return _parse(
      res.data,
      (d) => FriendPage.tryParse(d, 'requests', FriendRequest.tryParse),
    );
  });

  @override
  Future<ApiResult<FriendSendResult>> sendRequest(String userId) async {
    final id = userId.trim();
    if (id.isEmpty) return const Result.failure(_notFound);
    return _guard(() async {
      final res = await _api.sendRequest({'user_id': id});
      return _parse(res.data, FriendSendResult.tryParse);
    });
  }

  @override
  Future<ApiResult<void>> acceptRequest(String requestId) =>
      _guardVoid(requestId, _api.acceptRequest);

  @override
  Future<ApiResult<void>> declineRequest(String requestId) =>
      _guardVoid(requestId, _api.declineRequest);

  @override
  Future<ApiResult<void>> cancelRequest(String requestId) =>
      _guardVoid(requestId, _api.cancelRequest);

  @override
  Future<ApiResult<List<FriendSearchUser>>> search(String query) async {
    final q = query.trim();
    // Chặn sớm để không tốn quota 30/phút
    if (q.runes.length < friendSearchMinChars) {
      return const Result.failure(_tooShort);
    }
    final result = await _guard(() async {
      final res = await _api.search(q);
      return _parse(res.data, FriendSearchUser.tryParseList);
    });
    // ERR_VALIDATION của search = query quá ngắn
    return result.mapFailure(
      (f) => f is ServerFailure && f.code == 'ERR_VALIDATION' ? _tooShort : f,
    );
  }

  @override
  Future<ApiResult<FriendRelationship>> relationship(String userId) async {
    final id = userId.trim();
    if (id.isEmpty) return const Result.failure(_notFound);
    return _guard(() async {
      final res = await _api.relationship(id);
      return _parse(res.data, FriendRelationship.tryParse);
    });
  }

  @override
  Future<ApiResult<FriendPage<FriendBlock>>> listBlocks({int page = 1}) =>
      _guard(() async {
        final res = await _api.listBlocks(page: page, limit: friendPageSize);
        return _parse(
          res.data,
          (d) => FriendPage.tryParse(d, 'blocks', FriendBlock.tryParse),
        );
      });

  @override
  Future<ApiResult<void>> block(String userId) =>
      _guardVoid(userId, (id) => _api.block({'user_id': id}));

  @override
  Future<ApiResult<void>> unblock(String userId) =>
      _guardVoid(userId, _api.unblock);

  @override
  Future<ApiResult<void>> unfriend(String userId) =>
      _guardVoid(userId, _api.unfriend);

  // Body chuẩn `{data: ...}`; sai format → UnknownFailure
  ApiResult<T> _parse<T>(Object? body, T? Function(Object?) parse) {
    final value = parse(body is Map ? body['data'] : null);
    if (value == null) {
      return const Result.failure(UnknownFailure('Invalid friend data'));
    }
    return Result.success(value);
  }

  Future<ApiResult<void>> _guardVoid(
    String id,
    Future<Object?> Function(String id) call,
  ) async {
    final trimmed = id.trim();
    if (trimmed.isEmpty) return const Result.failure(_notFound);
    return _guard(() async {
      await call(trimmed);
      return const Result.success(null);
    });
  }

  Future<ApiResult<T>> _guard<T>(Future<ApiResult<T>> Function() run) async {
    try {
      return await run();
    } on DioException catch (e) {
      // AuthInterceptor có thể đã gắn Failure vào error
      final mapped = e.error;
      final failure = mapped is Failure ? mapped : DioErrorMapper.map(e);
      return Result.failure(
        _withRetryAfter(_withRateLimit(failure), e.response?.data),
      );
    } catch (_) {
      return const Result.failure(UnknownFailure());
    }
  }

  // Giữ `retry_after` (cooldown/429) để UI báo thời gian chờ
  Failure _withRetryAfter(Failure failure, Object? body) {
    final raw = body is Map ? body['retry_after'] : null;
    if (failure is! ServerFailure || raw is! num || raw <= 0) return failure;
    return ServerFailure(
      message: failure.message,
      code: failure.code,
      statusCode: failure.statusCode,
      errors: [
        ...?failure.errors,
        ValidationError(field: friendRetryAfterField, message: '${raw.ceil()}'),
      ],
    );
  }

  // 429 của RateLimiter không có `code` → gắn code riêng để UI báo rõ
  Failure _withRateLimit(Failure failure) {
    if (failure is ServerFailure &&
        failure.statusCode == 429 &&
        failure.code == null) {
      return ServerFailure(
        message: failure.message,
        code: friendRateLimitedCode,
        statusCode: 429,
      );
    }
    return failure;
  }
}
