import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/public_profile/public_profile_repository.dart';

import 'fixtures.dart';

class _Adapter implements HttpClientAdapter {
  Object? body;
  int status = 200;
  DioExceptionType? failure;
  late RequestOptions request;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    if (failure case final type?) {
      throw DioException(requestOptions: options, type: type);
    }
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('DioPublicProfileRepository', () {
    late Dio dio;
    late _Adapter adapter;
    late DioPublicProfileRepository repository;

    setUp(() {
      adapter = _Adapter();
      dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'))
        ..httpClientAdapter = adapter;
      repository = DioPublicProfileRepository(dio);
    });
    tearDown(() => dio.close(force: true));

    test('should GET encoded profile path and map real fields', () async {
      adapter.body = {'data': publicProfileJson()};
      final result = await repository.getProfile('student/1?x');
      expect(adapter.request.method, 'GET');
      expect(adapter.request.path, '/api/users/student%2F1%3Fx/public-profile');
      expect(adapter.request.queryParameters, isEmpty);
      final profile = result.valueOrNull!;
      expect(profile.name, 'Learner Name');
      expect(profile.joinedAt, DateTime.utc(2026, 2, 1, 10));
      expect(profile.stats!.level, 4);
      expect(profile.stats!.points, 120);
      expect(profile.stats!.streak, 3);
      expect(profile.stats!.courses, 2);
      expect(profile.achievements.single.title, 'First milestone');
      expect(profile.courses.single.title, 'Algebra');
      expect(profile.activity.single.count, 5);
    });

    test('should discard all restricted data for private profile', () async {
      adapter.body = {'data': publicProfileJson(private: true)};
      final profile = (await repository.getProfile('student-1')).valueOrNull!;
      expect(profile.isPrivate, isTrue);
      expect(profile.name, 'Learner Name');
      expect(profile.stats, isNull);
      expect(profile.joinedAt, isNull);
      expect(profile.achievements, isEmpty);
      expect(profile.courses, isEmpty);
      expect(profile.activity, isEmpty);
    });

    test(
      'should not infer missing privacy flag or invent missing stats',
      () async {
        final json = publicProfileJson()..remove('is_private');
        adapter.body = {'data': json};
        expect(
          (await repository.getProfile('1')).errorOrNull,
          isA<UnknownFailure>(),
        );
        json['is_private'] = false;
        json['stats'] = <String, dynamic>{};
        final stats = (await repository.getProfile('1')).valueOrNull!.stats!;
        expect(stats.level, isNull);
        expect(stats.points, isNull);
        expect(stats.streak, isNull);
        expect(stats.courses, isNull);
      },
    );

    test(
      'should GET encoded certificate path and map valid information',
      () async {
        adapter.body = {'data': certificateJson()};
        final certificate = (await repository.verifyCertificate(
          'CERT/001?x',
        )).valueOrNull!;
        expect(adapter.request.method, 'GET');
        expect(adapter.request.path, '/api/certificates/verify/CERT%2F001%3Fx');
        expect(adapter.request.queryParameters, isEmpty);
        expect(certificate.valid, isTrue);
        expect(certificate.number, 'CERT-001');
        expect(certificate.name, 'Learner Name');
        expect(certificate.course, 'Algebra');
        expect(certificate.issuedAt, DateTime.utc(2026, 4, 1, 10));
      },
    );

    for (final revoked in [false, true]) {
      test(
        'should hide identity for invalid certificate revoked=$revoked',
        () async {
          adapter.body = {
            'data': certificateJson(valid: false, revoked: revoked),
          };
          final certificate = (await repository.verifyCertificate(
            'CERT-001',
          )).valueOrNull!;
          expect(certificate.valid, isFalse);
          expect(certificate.revoked, revoked);
          expect(certificate.name, isNull);
          expect(certificate.course, isNull);
          expect(certificate.issuedAt, isNull);
        },
      );
    }

    for (final certificate in [false, true]) {
      for (final status in [401, 404, 500]) {
        test('should map HTTP $status for certificate=$certificate', () async {
          adapter
            ..status = status
            ..body = {'message': 'backend detail'};
          final failure = certificate
              ? (await repository.verifyCertificate('CERT-001')).errorOrNull
              : (await repository.getProfile('1')).errorOrNull;
          if (status == 401) {
            expect(failure, isA<UnauthorizedFailure>());
          } else {
            expect(
              failure,
              isA<ServerFailure>().having(
                (f) => f.statusCode,
                'status',
                status,
              ),
            );
          }
        });
      }
      test('should map network error for certificate=$certificate', () async {
        adapter.failure = DioExceptionType.connectionError;
        final failure = certificate
            ? (await repository.verifyCertificate('CERT-001')).errorOrNull
            : (await repository.getProfile('1')).errorOrNull;
        expect(failure, isA<NetworkFailure>());
      });
      test(
        'should reject malformed data for certificate=$certificate',
        () async {
          adapter.body = {
            'data': {'valid': 'true'},
          };
          final failure = certificate
              ? (await repository.verifyCertificate('CERT-001')).errorOrNull
              : (await repository.getProfile('1')).errorOrNull;
          expect(failure, isA<UnknownFailure>());
        },
      );
    }
  });
}
