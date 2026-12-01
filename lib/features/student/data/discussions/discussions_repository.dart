import 'package:dio/dio.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/features/student/data/discussions/discussion_models.dart';
import 'package:study/features/student/data/discussions/discussions_api_client.dart';

/// Số bài mỗi trang (backend giới hạn 1..50).
const discussionPageSize = 20;

/// Diễn đàn + hỏi đáp theo bài; không cache để vote/comment luôn theo server.
abstract class DiscussionsRepository {
  Future<ApiResult<DiscussionPage>> listPosts({String? category, int page = 1});

  Future<ApiResult<DiscussionPage>> listByLesson(
    String lessonId, {
    int page = 1,
  });

  Future<ApiResult<DiscussionDetail>> getPost(String slug);

  /// [lessonId] có mặt → câu hỏi gắn bài học.
  Future<ApiResult<DiscussionPost>> createPost({
    required String title,
    required String content,
    required String category,
    String? lessonId,
  });

  Future<ApiResult<DiscussionComment>> addComment(
    String slug, {
    required String content,
    String? parentId,
  });

  /// Upvote bài hoặc comment theo id.
  Future<ApiResult<void>> upvote(String id);

  Future<ApiResult<void>> removeVote(String id);

  /// Xoá bài hoặc comment của chính mình.
  Future<ApiResult<void>> delete(String id);
}

class DiscussionsRepositoryImpl implements DiscussionsRepository {
  DiscussionsRepositoryImpl(this._api);

  final DiscussionsApiClient _api;

  static const _notFound = ServerFailure(statusCode: 404);

  @override
  Future<ApiResult<DiscussionPage>> listPosts({
    String? category,
    int page = 1,
  }) => _guard(() async {
    final res = await _api.listPosts(
      category: category,
      page: page,
      pageSize: discussionPageSize,
    );
    return _parse(res.data, DiscussionPage.tryParse);
  });

  @override
  Future<ApiResult<DiscussionPage>> listByLesson(
    String lessonId, {
    int page = 1,
  }) async {
    final id = lessonId.trim();
    if (id.isEmpty) return const Result.failure(_notFound);
    return _guard(() async {
      final res = await _api.listByLesson(
        id,
        page: page,
        limit: discussionPageSize,
      );
      return _parse(res.data, DiscussionPage.tryParse);
    });
  }

  @override
  Future<ApiResult<DiscussionDetail>> getPost(String slug) async {
    final s = slug.trim();
    if (s.isEmpty) return const Result.failure(_notFound);
    return _guard(() async {
      final res = await _api.getPost(s);
      return _parse(res.data, DiscussionDetail.tryParse);
    });
  }

  @override
  Future<ApiResult<DiscussionPost>> createPost({
    required String title,
    required String content,
    required String category,
    String? lessonId,
  }) => _guard(() async {
    final lesson = lessonId?.trim();
    final res = await _api.createPost({
      'title': title.trim(),
      'content': content.trim(),
      'category': category,
      if (lesson != null && lesson.isNotEmpty) 'lesson_id': lesson,
    });
    return _parse(res.data, DiscussionPost.tryParse);
  });

  @override
  Future<ApiResult<DiscussionComment>> addComment(
    String slug, {
    required String content,
    String? parentId,
  }) async {
    final s = slug.trim();
    if (s.isEmpty) return const Result.failure(_notFound);
    return _guard(() async {
      final res = await _api.addComment(s, {
        'content': content.trim(),
        if (parentId != null && parentId.isNotEmpty) 'parent_id': parentId,
      });
      return _parse(res.data, DiscussionComment.tryParse);
    });
  }

  @override
  Future<ApiResult<void>> upvote(String id) =>
      _guardVoid(id, () => _api.vote(id, {'vote_type': discussionUpvote}));

  @override
  Future<ApiResult<void>> removeVote(String id) =>
      _guardVoid(id, () => _api.removeVote(id));

  @override
  Future<ApiResult<void>> delete(String id) =>
      _guardVoid(id, () => _api.deletePost(id));

  // Body chuẩn `{data: ...}`; parse lỗi format → UnknownFailure
  ApiResult<T> _parse<T>(Object? body, T? Function(Object?) parse) {
    final value = parse(body is Map ? body['data'] : null);
    if (value == null) {
      return const Result.failure(UnknownFailure('Invalid discussion data'));
    }
    return Result.success(value);
  }

  Future<ApiResult<void>> _guardVoid(
    String id,
    Future<Object?> Function() call,
  ) async {
    if (id.trim().isEmpty) return const Result.failure(_notFound);
    return _guard(() async {
      await call();
      return const Result.success(null);
    });
  }

  Future<ApiResult<T>> _guard<T>(Future<ApiResult<T>> Function() run) async {
    try {
      return await run();
    } on DioException catch (e) {
      // AuthInterceptor có thể đã gắn Failure vào error
      final mapped = e.error;
      return Result.failure(mapped is Failure ? mapped : DioErrorMapper.map(e));
    } catch (e) {
      return Result.failure(UnknownFailure(e.toString()));
    }
  }
}
