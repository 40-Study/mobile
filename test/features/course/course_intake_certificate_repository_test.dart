import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/course/data/course_api_client.dart';
import 'package:study/features/course/data/models/certificate_model.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/course/data/models/enrollment_model.dart';
import 'package:study/features/course/repository/course_repository_impl.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_state.dart';

import '../../integration/student/support/student_it_harness.dart';

void main() {
  group('CourseRepositoryImpl', () {
    late FakeBackend backend;
    late CourseRepositoryImpl repo;

    setUp(() {
      backend = FakeBackend();
      repo = CourseRepositoryImpl(CourseApiClient(fakeDio(backend)));
    });

    test('should map delivery_mode values and ignore unknown', () async {
      CourseModel parse(Object? mode) => CourseModel.fromJson({
        'id': 'c',
        'title': 't',
        'delivery_mode': mode,
      });
      expect(parse('cohort').deliveryModeKind, CourseDeliveryMode.cohort);
      expect(parse('cohort').isCohort, isTrue);
      expect(
        parse('self_paced').deliveryModeKind,
        CourseDeliveryMode.selfPaced,
      );
      expect(parse('weird').deliveryModeKind, isNull);
      expect(parse(null).isCohort, isFalse);
    });

    test(
      'hasOpenClassSeat should be true only when a class is not full',
      () async {
        backend.reply(
          'GET',
          '/api/courses/:id/open-classes',
          200,
          ok([
            {'id': 'a', 'is_full': true},
          ]),
        );
        expect((await repo.hasOpenClassSeat('c1')).valueOrNull, isFalse);
        expect(
          backend.requests.single.uri.path,
          '/api/courses/c1/open-classes',
        );

        backend.reply(
          'GET',
          '/api/courses/:id/open-classes',
          200,
          ok([
            {'id': 'a', 'is_full': true},
            // max_students null → is_full false
            {'id': 'b', 'is_full': false, 'seats_left': null},
          ]),
        );
        expect((await repo.hasOpenClassSeat('c1')).valueOrNull, isTrue);
      },
    );

    test(
      'should GET/POST/DELETE intake subscription and read subscribed',
      () async {
        const path = '/api/courses/:id/intake-subscription';
        backend
          ..reply('GET', path, 200, ok({'subscribed': true}))
          ..reply('POST', path, 200, ok({'subscribed': true}))
          ..reply('DELETE', path, 200, ok({'subscribed': false}));

        expect((await repo.getIntakeSubscription('c1')).valueOrNull, isTrue);
        expect(
          (await repo.setIntakeSubscription(
            'c1',
            subscribed: true,
          )).valueOrNull,
          isTrue,
        );
        expect(
          (await repo.setIntakeSubscription(
            'c1',
            subscribed: false,
          )).valueOrNull,
          isFalse,
        );
        expect(
          backend.requests.map((r) => '${r.method} ${r.uri.path}').toList(),
          [
            'GET /api/courses/c1/intake-subscription',
            'POST /api/courses/c1/intake-subscription',
            'DELETE /api/courses/c1/intake-subscription',
          ],
        );
      },
    );

    test('hasOpenClassSeat should fail on unexpected shape', () async {
      for (final data in <Object?>[
        null,
        {'items': <Object>[]},
        ['x'],
      ]) {
        backend.reply('GET', '/api/courses/:id/open-classes', 200, ok(data));
        expect(
          (await repo.hasOpenClassSeat('c1')).errorOrNull,
          isA<UnknownFailure>(),
          reason: '$data',
        );
      }
    });

    test('should map intake error code to ServerFailure', () async {
      backend.reply(
        'POST',
        '/api/courses/:id/intake-subscription',
        409,
        err('COURSE_HAS_OPEN_CLASS'),
      );
      final failure = (await repo.setIntakeSubscription(
        'c1',
        subscribed: true,
      )).errorOrNull;
      expect(
        failure,
        isA<ServerFailure>()
            .having((f) => f.statusCode, 'status', 409)
            .having((f) => f.code, 'code', 'COURSE_HAS_OPEN_CLASS'),
      );
    });

    test(
      'should fail when subscribed is missing instead of guessing',
      () async {
        backend.reply(
          'GET',
          '/api/courses/:id/intake-subscription',
          200,
          ok(<String, Object?>{}),
        );
        expect(
          (await repo.getIntakeSubscription('c1')).errorOrNull,
          isA<UnknownFailure>(),
        );
      },
    );

    test('should map certificate presigned url and expiry', () async {
      backend.reply(
        'GET',
        '/api/certificates/:id',
        200,
        ok({
          'id': 'cert-1',
          'certificate_url': 'https://s3.example/c.pdf?sig=1',
          'certificate_url_expires_at': '2026-12-01T08:15:00Z',
        }),
      );
      final cert = await repo.getCertificate('cert-1');
      expect(cert.certificateUrl, 'https://s3.example/c.pdf?sig=1');
      expect(cert.certificateUrlExpiresAt, DateTime.utc(2026, 12, 1, 8, 15));
    });
  });

  group('CertificateModel', () {
    const signed = 'https://s3.example/c.pdf?X-Amz-Signature=secret';
    const a = CertificateModel(
      id: 'cert-1',
      certificateNumber: 'C-1',
      certificateUrl: signed,
    );

    test('toString should not leak presigned url', () {
      expect(a.toString(), isNot(contains('Signature')));
      expect(a.toString(), contains('<redacted>'));
      expect(a.toString(), contains('C-1'));
    });

    test('equality should still compare certificate url', () {
      expect(
        a,
        const CertificateModel(
          id: 'cert-1',
          certificateNumber: 'C-1',
          certificateUrl: signed,
        ),
      );
      expect(a == a.copyWith(certificateUrl: '$signed-2'), isFalse);
    });

    test('CourseDetailState toString should not leak presigned url', () {
      const state = CourseDetailSuccess(
        enrollment: EnrollmentModel(id: 'e1', courseId: 'c1'),
        certificate: a,
      );
      expect(state.toString(), isNot(contains('Signature')));
    });
  });
}
