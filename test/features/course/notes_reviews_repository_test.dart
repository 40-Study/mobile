import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/course/data/course_api_client.dart';
import 'package:study/features/course/data/dto/create_review_dto.dart';
import 'package:study/features/course/data/note_api_client.dart';
import 'package:study/features/course/repository/course_repository_impl.dart';
import 'package:study/features/course/repository/note_repository.dart';

class _Adapter implements HttpClientAdapter {
  final calls = <RequestOptions>[];
  FutureOr<(int, Object)> Function(RequestOptions) respond = (_) =>
      (200, <String, Object>{'data': <String, Object>{}});

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls.add(options);
    final (status, data) = await respond(options);
    return ResponseBody.fromString(
      jsonEncode(data),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, Object?> _note({String id = 'n1', int ts = 42}) => {
  'id': id,
  'lesson_id': 'l1',
  'lesson_title': 'Bài 1',
  'section_id': 's1',
  'section_title': 'Chương 1',
  'course_id': 'c1',
  'timestamp_seconds': ts,
  'content': 'Ghi nhớ initState',
  'created_at': '2026-11-30T08:00:00Z',
  'updated_at': '2026-11-30T08:00:00Z',
};

Map<String, Object?> _review({String id = 'r1'}) => {
  'id': id,
  'user_id': 'u1',
  'user_name': 'An',
  'avatar_url': null,
  'course_id': 'c1',
  'rating': 4,
  'comment': 'Hay',
  'created_at': '2026-11-30T08:00:00Z',
  'updated_at': '2026-11-30T08:00:00Z',
  'helpful_count': 3,
  'user_reaction': 'helpful',
};

void main() {
  late _Adapter adapter;
  late Dio dio;

  setUp(() {
    adapter = _Adapter();
    dio = Dio(BaseOptions(baseUrl: 'https://api.example'))
      ..httpClientAdapter = adapter;
  });

  group('NoteRepositoryImpl', () {
    late NoteRepository repository;

    setUp(() => repository = NoteRepositoryImpl(NoteApiClient(dio)));

    test('should GET lesson notes and map DTO fields', () async {
      adapter.respond = (_) => (
        200,
        {
          'message': 'ok',
          'data': [_note()],
        },
      );

      final result = await repository.getLessonNotes('l1');

      expect(adapter.calls.single.method, 'GET');
      expect(adapter.calls.single.path, '/api/lessons/l1/notes');
      final note = result.valueOrNull!.single;
      expect(note.id, 'n1');
      expect(note.timestampSeconds, 42);
      expect(note.content, 'Ghi nhớ initState');
      expect(note.sectionTitle, 'Chương 1');
    });

    test('should POST timestamp_seconds and content', () async {
      adapter.respond = (_) => (201, {'data': _note(id: 'n2', ts: 165)});

      final result = await repository.createNote(
        'l1',
        content: 'abc',
        timestampSeconds: 165,
      );

      final call = adapter.calls.single;
      expect(call.method, 'POST');
      expect(call.path, '/api/lessons/l1/notes');
      expect(call.data, {'timestamp_seconds': 165, 'content': 'abc'});
      expect(result.valueOrNull!.id, 'n2');
    });

    test('should PUT content and DELETE by note id', () async {
      adapter.respond = (o) =>
          (200, {'data': o.method == 'PUT' ? _note() : <String, Object>{}});

      await repository.updateNote('n1', content: 'new');
      final deleted = await repository.deleteNote('n1');

      expect(adapter.calls[0].method, 'PUT');
      expect(adapter.calls[0].path, '/api/notes/n1');
      expect(adapter.calls[0].data, {'content': 'new'});
      expect(adapter.calls[1].method, 'DELETE');
      expect(adapter.calls[1].path, '/api/notes/n1');
      expect(deleted.isSuccess, isTrue);
    });

    test('should map 401, 403 and network errors to Failure', () async {
      adapter.respond = (_) => (401, {'message': 'Unauthorized'});
      expect(
        (await repository.getLessonNotes('l1')).errorOrNull,
        isA<UnauthorizedFailure>(),
      );

      adapter.respond = (_) => (403, {'message': 'not enrolled'});
      expect(
        (await repository.createNote('l1', content: 'x')).errorOrNull,
        isA<ServerFailure>().having((f) => f.statusCode, 'status', 403),
      );

      adapter.respond = (o) => throw DioException.connectionError(
        requestOptions: o,
        reason: 'offline',
      );
      expect(
        (await repository.deleteNote('n1')).errorOrNull,
        isA<NetworkFailure>(),
      );
    });
  });

  group('CourseRepositoryImpl reviews', () {
    late CourseRepositoryImpl repository;

    setUp(() => repository = CourseRepositoryImpl(CourseApiClient(dio)));

    test('should GET paged reviews with user_id and map list DTO', () async {
      adapter.respond = (_) => (
        200,
        {
          'data': {
            'data': [_review()],
            'total': 11,
            'page': 2,
            'page_size': 10,
            'average_rating': 4,
            'rating_counts': {'5': 6, '4': 5},
          },
        },
      );

      final result = await repository.getCourseReviews(
        'c1',
        page: 2,
        userId: 'viewer',
      );

      final call = adapter.calls.single;
      expect(call.path, '/api/courses/c1/reviews');
      expect(call.queryParameters, {
        'page': 2,
        'page_size': 10,
        'user_id': 'viewer',
      });
      final page = result.valueOrNull!;
      expect(page.total, 11);
      expect(page.page, 2);
      expect(page.averageRating, 4.0);
      expect(page.ratingCounts, {5: 6, 4: 5});
      expect(page.reviews.single.helpfulCount, 3);
      expect(page.reviews.single.userReaction, 'helpful');
    });

    test('should omit user_id for guests', () async {
      adapter.respond = (_) => (
        200,
        {
          'data': {'data': <Object>[], 'total': 0},
        },
      );

      await repository.getCourseReviews('c1');

      expect(
        adapter.calls.single.queryParameters.containsKey('user_id'),
        isFalse,
      );
    });

    test('should POST rating/comment and PUT/DELETE by review id', () async {
      adapter.respond = (o) =>
          (o.method == 'DELETE' ? 200 : 201, {'data': _review()});

      await repository.createReview(
        'c1',
        const CreateReviewDto(rating: 5, comment: 'Tốt'),
      );
      await repository.updateReview(
        'r1',
        const CreateReviewDto(rating: 3, comment: ''),
      );
      await repository.deleteReview('r1');

      expect(adapter.calls[0].method, 'POST');
      expect(adapter.calls[0].path, '/api/courses/c1/reviews');
      expect(adapter.calls[0].data, {'rating': 5, 'comment': 'Tốt'});
      expect(adapter.calls[1].method, 'PUT');
      expect(adapter.calls[1].path, '/api/reviews/r1');
      expect(adapter.calls[1].data, {'rating': 3, 'comment': ''});
      expect(adapter.calls[2].method, 'DELETE');
      expect(adapter.calls[2].path, '/api/reviews/r1');
    });

    test('should send reaction_type helpful and DELETE reaction', () async {
      adapter.respond = (_) => (201, {'message': 'ok'});

      await repository.reactToReview('r1');
      await repository.removeReviewReaction('r1');

      expect(adapter.calls[0].method, 'POST');
      expect(adapter.calls[0].path, '/api/reviews/r1/reaction');
      expect(adapter.calls[0].data, {'reaction_type': 'helpful'});
      expect(adapter.calls[1].method, 'DELETE');
      expect(adapter.calls[1].path, '/api/reviews/r1/reaction');
    });

    test('should map 409 already reviewed and 401 to Failure', () async {
      adapter.respond = (_) =>
          (409, {'message': 'you have already reviewed this course'});
      expect(
        (await repository.createReview(
          'c1',
          const CreateReviewDto(rating: 5),
        )).errorOrNull,
        isA<ServerFailure>().having((f) => f.statusCode, 'status', 409),
      );

      adapter.respond = (_) => (401, {'message': 'Unauthorized'});
      expect(
        (await repository.reactToReview('r1')).errorOrNull,
        isA<UnauthorizedFailure>(),
      );
    });
  });
}
