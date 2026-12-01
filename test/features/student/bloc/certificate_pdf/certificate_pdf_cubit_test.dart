import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/course/data/models/certificate_model.dart';
import 'package:study/features/course/repository/course_repository.dart';
import 'package:study/features/student/bloc/certificate_pdf/certificate_pdf_cubit.dart';
import 'package:study/features/student/bloc/certificate_pdf/certificate_pdf_state.dart';

class _Repo extends Mock implements CourseRepository {}

final _now = DateTime.utc(2026, 12, 1, 8);
const _oldUrl = 'https://s3.example/cert.pdf?X-Amz-Signature=old';
const _newUrl = 'https://s3.example/cert.pdf?X-Amz-Signature=new';

CertificateModel _cert({String? url, DateTime? expiresAt}) => CertificateModel(
  id: 'cert-1',
  certificateUrl: url,
  certificateUrlExpiresAt: expiresAt,
);

void main() {
  group('CertificatePdfCubit', () {
    late _Repo repo;

    setUp(() => repo = _Repo());

    CertificatePdfCubit build(CertificateModel cert) =>
        CertificatePdfCubit(repo, cert, now: () => _now);

    blocTest<CertificatePdfCubit, CertificatePdfState>(
      'should use current link when it is https and not expired',
      build: () => build(
        _cert(url: _oldUrl, expiresAt: _now.add(const Duration(minutes: 10))),
      ),
      act: (c) => c.requested(),
      expect: () => [
        isA<CertificatePdfState>()
            .having((s) => s.status, 'status', CertificatePdfStatus.ready)
            .having((s) => s.pdfUri, 'pdfUri', Uri.parse(_oldUrl))
            .having((s) => s.revision, 'revision', 1),
      ],
      verify: (_) => verifyNever(() => repo.getCertificate(any())),
    );

    blocTest<CertificatePdfCubit, CertificatePdfState>(
      'should refetch certificate when link is about to expire',
      build: () {
        when(() => repo.getCertificate('cert-1')).thenAnswer(
          (_) async => _cert(
            url: _newUrl,
            expiresAt: _now.add(const Duration(minutes: 15)),
          ),
        );
        return build(
          _cert(url: _oldUrl, expiresAt: _now.add(const Duration(seconds: 10))),
        );
      },
      act: (c) => c.requested(),
      expect: () => [
        isA<CertificatePdfState>().having(
          (s) => s.status,
          'status',
          CertificatePdfStatus.loading,
        ),
        isA<CertificatePdfState>()
            .having((s) => s.status, 'status', CertificatePdfStatus.ready)
            .having((s) => s.pdfUri, 'pdfUri', Uri.parse(_newUrl))
            .having(
              (s) => s.certificate.certificateUrl,
              'certificate',
              _newUrl,
            ),
      ],
    );

    blocTest<CertificatePdfCubit, CertificatePdfState>(
      'should report preparing when refetched certificate has no url',
      build: () {
        when(
          () => repo.getCertificate('cert-1'),
        ).thenAnswer((_) async => _cert());
        return build(_cert());
      },
      act: (c) => c.requested(),
      skip: 1,
      expect: () => [
        isA<CertificatePdfState>()
            .having((s) => s.status, 'status', CertificatePdfStatus.preparing)
            .having((s) => s.pdfUri, 'pdfUri', isNull),
      ],
    );

    blocTest<CertificatePdfCubit, CertificatePdfState>(
      'should not open non-https url from server',
      build: () {
        when(
          () => repo.getCertificate('cert-1'),
        ).thenAnswer((_) async => _cert(url: 'ftp://s3.example/cert.pdf'));
        return build(_cert(url: 'ftp://s3.example/cert.pdf'));
      },
      act: (c) => c.requested(),
      skip: 1,
      expect: () => [
        isA<CertificatePdfState>().having(
          (s) => s.status,
          'status',
          CertificatePdfStatus.preparing,
        ),
      ],
    );

    blocTest<CertificatePdfCubit, CertificatePdfState>(
      'should map refetch error to failure',
      build: () {
        when(() => repo.getCertificate('cert-1')).thenThrow(
          DioException(
            requestOptions: RequestOptions(path: '/api/certificates/cert-1'),
            type: DioExceptionType.connectionError,
          ),
        );
        return build(_cert());
      },
      act: (c) => c.requested(),
      skip: 1,
      expect: () => [
        isA<CertificatePdfState>()
            .having((s) => s.status, 'status', CertificatePdfStatus.failure)
            .having((s) => s.failure, 'failure', isA<NetworkFailure>()),
      ],
    );

    blocTest<CertificatePdfCubit, CertificatePdfState>(
      'should refetch only once when tapped twice',
      build: () {
        final completer = Completer<CertificateModel>();
        when(
          () => repo.getCertificate('cert-1'),
        ).thenAnswer((_) => completer.future);
        return build(_cert());
      },
      act: (c) => c
        ..requested()
        ..requested(),
      verify: (_) => verify(() => repo.getCertificate('cert-1')).called(1),
    );

    blocTest<CertificatePdfCubit, CertificatePdfState>(
      'should not open twice on quick double tap',
      build: () => build(
        _cert(url: _oldUrl, expiresAt: _now.add(const Duration(minutes: 10))),
      ),
      act: (c) => c
        ..requested()
        ..requested(),
      expect: () => [
        isA<CertificatePdfState>().having((s) => s.revision, 'revision', 1),
      ],
    );

    test('should allow reopening after the throttle gap', () async {
      var now = _now;
      final cubit = CertificatePdfCubit(
        repo,
        _cert(url: _oldUrl, expiresAt: _now.add(const Duration(minutes: 10))),
        now: () => now,
      );
      await cubit.requested();
      now = now.add(const Duration(seconds: 3));
      await cubit.requested();
      expect(cubit.state.revision, 2);
      await cubit.close();
    });

    test('toString should not leak presigned url', () {
      final state = CertificatePdfState(
        certificate: _cert(url: _oldUrl),
        pdfUri: Uri.parse(_oldUrl),
      );
      expect(state.toString(), isNot(contains('Signature')));
    });
  });
}
