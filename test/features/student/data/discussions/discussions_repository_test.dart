import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/discussions/discussions_api_client.dart';
import 'package:study/features/student/data/discussions/discussions_repository.dart';

import 'discussion_fixtures.dart';

/// Fake adapter: ghi lại request, trả response cố định hoặc lỗi kết nối
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.status, this.body, {this.connectionError = false});

  final int status;
  final Object? body;
  final bool connectionError;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (connectionError) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
    }
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('DiscussionsRepositoryImpl', () {
    late _FakeAdapter adapter;

    DiscussionsRepositoryImpl build(
      int status,
      Object? body, {
      bool connectionError = false,
    }) {
      adapter = _FakeAdapter(status, body, connectionError: connectionError);
      final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
        ..httpClientAdapter = adapter;
      return DiscussionsRepositoryImpl(DiscussionsApiClient(dio));
    }

    RequestOptions req() => adapter.requests.single;

    test('should list forum with category/page/page_size query', () async {
      final repo = build(200, {
        'data': pageJson([postJson()], total: 41, page: 2),
      });

      final result = await repo.listPosts(category: 'design', page: 2);

      expect(req().method, 'GET');
      expect(req().uri.path, '/api/discussions');
      expect(req().uri.queryParameters, {
        'category': 'design',
        'page': '2',
        'page_size': '$discussionPageSize',
      });
      final page = result.valueOrNull!;
      expect(page.total, 41);
      expect(page.page, 2);
      final post = page.posts.single;
      expect(post.id, postId);
      expect(post.slug, 'hoi-ve-state');
      expect(post.authorId, authorId);
      expect(post.authorName, 'Nguyễn An');
      expect(post.upvoteCount, 2);
      expect(post.replyCount, 1);
      expect(post.lessonId, lessonId);
      expect(post.userVote, isNull);
    });

    test(
      'should omit category when listing all and skip broken items',
      () async {
        final repo = build(200, {
          'data': pageJson([
            postJson(),
            {'title': 'no id'},
            'junk',
          ], total: 3),
        });

        final result = await repo.listPosts();

        expect(req().uri.queryParameters.containsKey('category'), isFalse);
        expect(result.valueOrNull!.posts, hasLength(1));
      },
    );

    test('should treat null posts as empty list', () async {
      final repo = build(200, {
        'data': {'posts': null, 'total': 0, 'page': 1, 'page_size': 20},
      });

      final result = await repo.listPosts();

      expect(result.valueOrNull!.posts, isEmpty);
    });

    test('should list lesson discussions with limit query', () async {
      final repo = build(200, {
        'message': 'ok',
        'data': pageJson([postJson(userVote: 'upvote')]),
      });

      final result = await repo.listByLesson(lessonId, page: 3);

      expect(req().uri.path, '/api/lessons/$lessonId/discussions');
      expect(req().uri.queryParameters, {
        'page': '3',
        'limit': '$discussionPageSize',
      });
      expect(result.valueOrNull!.posts.single.hasUpvoted, isTrue);
    });

    test('should map 403 not enrolled on lesson list', () async {
      final repo = build(403, {
        'error': 'not enrolled in the course containing this lesson',
      });

      final result = await repo.listByLesson(lessonId);

      expect(
        result.errorOrNull,
        isA<ServerFailure>().having((f) => f.statusCode, 'status', 403),
      );
    });

    test('should not call API when lesson id is blank', () async {
      final repo = build(200, {});

      final result = await repo.listByLesson('  ');

      expect(adapter.requests, isEmpty);
      expect(
        result.errorOrNull,
        isA<ServerFailure>().having((f) => f.statusCode, 'status', 404),
      );
    });

    test('should get detail with nested comments and plain mapping', () async {
      final repo = build(200, {'data': detailJson(userVote: 'upvote')});

      final result = await repo.getPost('hoi-ve-state');

      expect(req().uri.path, '/api/discussions/hoi-ve-state');
      final detail = result.valueOrNull!;
      expect(detail.post.hasUpvoted, isTrue);
      expect(detail.comments.single.id, commentId);
      expect(detail.comments.single.replies.single.id, replyId);
      expect(
        detail.post.createdAt,
        DateTime.utc(2026, 11, 20, 8, 30).toLocal(),
      );
    });

    test('should map 404 on detail', () async {
      final repo = build(404, {'error': 'post not found'});

      final result = await repo.getPost('missing');

      expect(
        result.errorOrNull,
        isA<ServerFailure>().having((f) => f.statusCode, 'status', 404),
      );
    });

    test('should fail on malformed detail body', () async {
      final repo = build(200, {'data': 'oops'});

      final result = await repo.getPost('x');

      expect(result.errorOrNull, isA<UnknownFailure>());
    });

    test(
      'should POST lesson question with trimmed body and lesson_id',
      () async {
        final repo = build(201, {
          'message': 'Post created',
          'data': postJson(),
        });

        final result = await repo.createPost(
          title: '  Hỏi về state ',
          content: ' Vì sao? ',
          category: 'qna',
          lessonId: lessonId,
        );

        expect(req().method, 'POST');
        expect(req().uri.path, '/api/discussions');
        expect(req().data, {
          'title': 'Hỏi về state',
          'content': 'Vì sao?',
          'category': 'qna',
          'lesson_id': lessonId,
        });
        expect(result.valueOrNull!.id, postId);
      },
    );

    test('should not send lesson_id for forum post', () async {
      final repo = build(201, {'data': postJson()});

      await repo.createPost(title: 'Tiêu đề', content: 'x', category: 'design');

      expect((req().data as Map).containsKey('lesson_id'), isFalse);
    });

    test('should POST comment to slug path', () async {
      final repo = build(201, {'data': commentJson()});

      final result = await repo.addComment('hoi-ve-state', content: ' Hay ');

      expect(req().method, 'POST');
      expect(req().uri.path, '/api/discussions/hoi-ve-state/comments');
      expect(req().data, {'content': 'Hay'});
      expect(result.valueOrNull!.id, commentId);
    });

    test('should POST upvote body and DELETE vote', () async {
      var repo = build(200, {'message': 'Vote recorded'});
      expect((await repo.upvote(postId)).isSuccess, isTrue);
      expect(req().method, 'POST');
      expect(req().uri.path, '/api/discussions/$postId/vote');
      expect(req().data, {'vote_type': 'upvote'});

      repo = build(200, {'message': 'Vote removed'});
      expect((await repo.removeVote(postId)).isSuccess, isTrue);
      expect(req().method, 'DELETE');
      expect(req().uri.path, '/api/discussions/$postId/vote');
    });

    test('should DELETE post and map 403 not owner', () async {
      final repo = build(403, {'error': 'forbidden'});

      final result = await repo.delete(postId);

      expect(req().method, 'DELETE');
      expect(req().uri.path, '/api/discussions/$postId');
      expect(
        result.errorOrNull,
        isA<ServerFailure>().having((f) => f.statusCode, 'status', 403),
      );
    });

    test('should map 401 to UnauthorizedFailure', () async {
      final repo = build(401, {'error': 'unauthorized'});

      final result = await repo.addComment('slug', content: 'x');

      expect(result.errorOrNull, isA<UnauthorizedFailure>());
    });

    test('should map connection error to NetworkFailure', () async {
      final repo = build(0, null, connectionError: true);

      final result = await repo.listPosts();

      expect(result.errorOrNull, isA<NetworkFailure>());
    });
  });
}
