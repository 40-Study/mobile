import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/public_profile/public_profile_cubit.dart';
import 'package:study/features/student/data/public_profile/public_profile_models.dart';
import 'package:study/features/student/data/public_profile/public_profile_repository.dart';

import 'fixtures.dart';

class _Repository extends Mock implements PublicProfileRepository {}

void main() {
  final profile = StudentPublicProfile.tryParse(publicProfileJson())!;
  final certificate = CertificateVerification.tryParse(certificateJson())!;
  late _Repository repository;
  setUp(() => repository = _Repository());

  group('PublicProfileCubit', () {
    blocTest<PublicProfileCubit, PublicLookupState<StudentPublicProfile>>(
      'should load profile after network failure and retry',
      build: () {
        var calls = 0;
        when(() => repository.getProfile('1')).thenAnswer(
          (_) async => calls++ == 0
              ? const Result.failure(NetworkFailure())
              : Result.success(profile),
        );
        return PublicProfileCubit(repository);
      },
      act: (cubit) async {
        await cubit.load('1');
        await cubit.load('1');
      },
      expect: () => [
        const PublicLookupState<StudentPublicProfile>(
          status: PublicLookupStatus.loading,
        ),
        const PublicLookupState<StudentPublicProfile>(
          status: PublicLookupStatus.failure,
          failure: NetworkFailure(),
        ),
        const PublicLookupState<StudentPublicProfile>(
          status: PublicLookupStatus.loading,
        ),
        PublicLookupState<StudentPublicProfile>(
          status: PublicLookupStatus.success,
          data: profile,
        ),
      ],
    );

    blocTest<PublicProfileCubit, PublicLookupState<StudentPublicProfile>>(
      'should drop older profile response',
      build: () => PublicProfileCubit(repository),
      act: (cubit) async {
        final older = Completer<ApiResult<StudentPublicProfile>>();
        when(
          () => repository.getProfile('old'),
        ).thenAnswer((_) => older.future);
        when(() => repository.getProfile('new')).thenAnswer(
          (_) async => const Result.failure(ServerFailure(statusCode: 404)),
        );
        final pending = cubit.load('old');
        await cubit.load('new');
        older.complete(Result.success(profile));
        await pending;
      },
      expect: () => [
        const PublicLookupState<StudentPublicProfile>(
          status: PublicLookupStatus.loading,
        ),
        const PublicLookupState<StudentPublicProfile>(
          status: PublicLookupStatus.failure,
          failure: ServerFailure(statusCode: 404),
        ),
      ],
    );

    test('should avoid emitting after close', () async {
      final pending = Completer<ApiResult<StudentPublicProfile>>();
      when(() => repository.getProfile('1')).thenAnswer((_) => pending.future);
      final cubit = PublicProfileCubit(repository);
      final load = cubit.load('1');
      await cubit.close();
      pending.complete(Result.success(profile));
      await load;
      expect(cubit.state.status, PublicLookupStatus.loading);
    });
  });

  group('CertificateVerifyCubit', () {
    blocTest<
      CertificateVerifyCubit,
      PublicLookupState<CertificateVerification>
    >(
      'should reject blank and invisible input without HTTP',
      build: () => CertificateVerifyCubit(repository),
      act: (cubit) => cubit.verify(' \u200b\ufeff\u00a0 '),
      expect: () => [
        const PublicLookupState<CertificateVerification>(
          status: PublicLookupStatus.invalidInput,
        ),
      ],
      verify: (_) => verifyNever(() => repository.verifyCertificate(any())),
    );

    blocTest<
      CertificateVerifyCubit,
      PublicLookupState<CertificateVerification>
    >(
      'should normalize input and suppress duplicate verification',
      build: () => CertificateVerifyCubit(repository),
      act: (cubit) async {
        final pending = Completer<ApiResult<CertificateVerification>>();
        when(
          () => repository.verifyCertificate('CERT-001'),
        ).thenAnswer((_) => pending.future);
        final first = cubit.verify(' \u200bCERT-001\ufeff ');
        await cubit.verify('CERT-001');
        pending.complete(Result.success(certificate));
        await first;
      },
      expect: () => [
        const PublicLookupState<CertificateVerification>(
          status: PublicLookupStatus.loading,
        ),
        PublicLookupState<CertificateVerification>(
          status: PublicLookupStatus.success,
          data: certificate,
        ),
      ],
      verify: (_) =>
          verify(() => repository.verifyCertificate('CERT-001')).called(1),
    );

    blocTest<
      CertificateVerifyCubit,
      PublicLookupState<CertificateVerification>
    >(
      'should discard response after input changed',
      build: () => CertificateVerifyCubit(repository),
      act: (cubit) async {
        final pending = Completer<ApiResult<CertificateVerification>>();
        when(
          () => repository.verifyCertificate('CERT-001'),
        ).thenAnswer((_) => pending.future);
        final first = cubit.verify('CERT-001');
        cubit.clear();
        pending.complete(Result.success(certificate));
        await first;
      },
      expect: () => [
        const PublicLookupState<CertificateVerification>(
          status: PublicLookupStatus.loading,
        ),
        const PublicLookupState<CertificateVerification>(),
      ],
    );

    blocTest<
      CertificateVerifyCubit,
      PublicLookupState<CertificateVerification>
    >(
      'should retry verification after unauthorized failure',
      build: () {
        var calls = 0;
        when(() => repository.verifyCertificate('CERT-001')).thenAnswer(
          (_) async => calls++ == 0
              ? const Result.failure(UnauthorizedFailure())
              : Result.success(certificate),
        );
        return CertificateVerifyCubit(repository);
      },
      act: (cubit) async {
        await cubit.verify('CERT-001');
        await cubit.verify('CERT-001');
      },
      expect: () => [
        const PublicLookupState<CertificateVerification>(
          status: PublicLookupStatus.loading,
        ),
        const PublicLookupState<CertificateVerification>(
          status: PublicLookupStatus.failure,
          failure: UnauthorizedFailure(),
        ),
        const PublicLookupState<CertificateVerification>(
          status: PublicLookupStatus.loading,
        ),
        PublicLookupState<CertificateVerification>(
          status: PublicLookupStatus.success,
          data: certificate,
        ),
      ],
    );

    test('should redact names and certificate numbers from state logs', () {
      final state = PublicLookupState<CertificateVerification>(
        status: PublicLookupStatus.success,
        data: certificate,
      );
      expect(state.toString(), isNot(contains('Learner Name')));
      expect(state.toString(), isNot(contains('CERT-001')));
    });

    test('should avoid emitting after close', () async {
      final pending = Completer<ApiResult<CertificateVerification>>();
      when(
        () => repository.verifyCertificate('CERT-001'),
      ).thenAnswer((_) => pending.future);
      final cubit = CertificateVerifyCubit(repository);
      final load = cubit.verify('CERT-001');
      await cubit.close();
      pending.complete(Result.success(certificate));
      await load;
      expect(cubit.state.status, PublicLookupStatus.loading);
    });
  });
}
