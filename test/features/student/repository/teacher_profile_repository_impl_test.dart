import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/teacher_profile_api_client.dart';
import 'package:study/features/student/repository/teacher_profile_repository_impl.dart';

import '../fixtures/public_teacher_profile_fixture.dart';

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
  group('TeacherProfileRepositoryImpl', () {
    late _FakeAdapter adapter;

    TeacherProfileRepositoryImpl build(
      int status,
      Object? body, {
      bool connectionError = false,
    }) {
      adapter = _FakeAdapter(status, body, connectionError: connectionError);
      final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
        ..httpClientAdapter = adapter;
      return TeacherProfileRepositoryImpl(TeacherProfileApiClient(dio));
    }

    test('should GET public-profile path and map real DTO', () async {
      final repo = build(200, {'message': 'ok', 'data': teacher1Json()});

      final result = await repo.getPublicProfile(teacher1Id);

      expect(adapter.requests.single.method, 'GET');
      expect(
        adapter.requests.single.uri.toString(),
        'https://api.test/api/teachers/$teacher1Id/public-profile',
      );
      final profile = result.valueOrNull!;
      expect(profile.displayName, 'Nguyễn Văn A');
      expect(profile.isVerified, isTrue);
      expect(profile.experienceYears, 8);
      expect(profile.department, isNull);
      expect(profile.stats!.courseCount, 4);
      expect(profile.stats!.averageRating, 4.67);
      expect(profile.courses.first.id, flutterCourseId);
      expect(profile.courses.first.price, 599000);
      expect(profile.courses.first.totalDurationMinutes, 101);
      expect(profile.courses.last.discountPrice, 499000);
    });

    test('should map hidden profile without stats', () async {
      final repo = build(200, {'data': teacher1Json(hidden: true)});

      final profile = (await repo.getPublicProfile(teacher1Id)).valueOrNull!;

      expect(profile.profileHidden, isTrue);
      expect(profile.stats, isNull);
      expect(profile.bio, isNull);
      expect(profile.hasIntro, isFalse);
      expect(profile.courses, hasLength(2));
    });

    test(
      'should parse decimal sent as string and skip broken course',
      () async {
        final json = teacher1Json()
          ..['stats'] = {
            'course_count': 1,
            'student_count': 2,
            'review_count': 3,
            'average_rating': '4.5',
          }
          ..['courses'] = [
            {'id': 'c1', 'title': 'OK', 'price': '120000.00'},
            {'id': '', 'title': 'Broken'},
            'not a map',
          ];
        final repo = build(200, {'data': json});

        final profile = (await repo.getPublicProfile(teacher1Id)).valueOrNull!;

        expect(profile.stats!.averageRating, 4.5);
        expect(profile.courses.single.price, 120000);
      },
    );

    test('should fail without calling API when id is empty', () async {
      final repo = build(200, {'data': teacher1Json()});

      final result = await repo.getPublicProfile('  ');

      expect(adapter.requests, isEmpty);
      expect(result.errorOrNull, isA<ServerFailure>());
      expect((result.errorOrNull! as ServerFailure).statusCode, 404);
    });

    test('should map 404 to ServerFailure', () async {
      final repo = build(404, {'message': 'Teacher not found'});

      final failure = (await repo.getPublicProfile(teacher1Id)).errorOrNull;

      expect(failure, isA<ServerFailure>());
      expect((failure! as ServerFailure).statusCode, 404);
    });

    test('should map 401 to UnauthorizedFailure', () async {
      final repo = build(401, {'message': 'unauthorized'});

      final failure = (await repo.getPublicProfile(teacher1Id)).errorOrNull;

      expect(failure, isA<UnauthorizedFailure>());
    });

    test('should map connection error to NetworkFailure', () async {
      final repo = build(0, null, connectionError: true);

      final failure = (await repo.getPublicProfile(teacher1Id)).errorOrNull;

      expect(failure, isA<NetworkFailure>());
    });

    test('should fail when data is missing', () async {
      final repo = build(200, {'message': 'ok'});

      final failure = (await repo.getPublicProfile(teacher1Id)).errorOrNull;

      expect(failure, isA<UnknownFailure>());
    });
  });
}
