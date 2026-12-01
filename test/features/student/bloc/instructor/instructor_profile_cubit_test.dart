import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/instructor/instructor_profile_cubit.dart';
import 'package:study/features/student/data/models/public_teacher_profile.dart';
import 'package:study/features/student/repository/teacher_profile_repository.dart';

import '../../fixtures/public_teacher_profile_fixture.dart';

class _Repo extends Mock implements TeacherProfileRepository {}

final _profile = PublicTeacherProfile.tryParse(teacher1Json())!;
const _other = PublicTeacherProfile(id: 'other', userName: 'other');

void main() {
  group('InstructorProfileCubit', () {
    late _Repo repo;

    setUp(() => repo = _Repo());

    test('initial state should be initial', () {
      expect(
        InstructorProfileCubit(repo).state,
        const InstructorProfileState(),
      );
    });

    blocTest<InstructorProfileCubit, InstructorProfileState>(
      'should emit loading then success with profile',
      setUp: () => when(
        () => repo.getPublicProfile(teacher1Id),
      ).thenAnswer((_) async => Result.success(_profile)),
      build: () => InstructorProfileCubit(repo),
      act: (c) => c.load(teacher1Id),
      expect: () => [
        const InstructorProfileState(status: InstructorProfileStatus.loading),
        InstructorProfileState(
          status: InstructorProfileStatus.success,
          profile: _profile,
        ),
      ],
    );

    blocTest<InstructorProfileCubit, InstructorProfileState>(
      'should emit failure then succeed on retry',
      setUp: () {
        var calls = 0;
        when(() => repo.getPublicProfile(teacher1Id)).thenAnswer(
          (_) async => calls++ == 0
              ? const Result.failure(NetworkFailure())
              : Result.success(_profile),
        );
      },
      build: () => InstructorProfileCubit(repo),
      act: (c) async {
        await c.load(teacher1Id);
        await c.retry();
      },
      expect: () => [
        const InstructorProfileState(status: InstructorProfileStatus.loading),
        const InstructorProfileState(
          status: InstructorProfileStatus.failure,
          failure: NetworkFailure(),
        ),
        const InstructorProfileState(status: InstructorProfileStatus.loading),
        InstructorProfileState(
          status: InstructorProfileStatus.success,
          profile: _profile,
        ),
      ],
      verify: (_) => verify(() => repo.getPublicProfile(teacher1Id)).called(2),
    );

    blocTest<InstructorProfileCubit, InstructorProfileState>(
      'retry should do nothing before first load',
      build: () => InstructorProfileCubit(repo),
      act: (c) => c.retry(),
      expect: () => <InstructorProfileState>[],
      verify: (_) => verifyNever(() => repo.getPublicProfile(any())),
    );

    blocTest<InstructorProfileCubit, InstructorProfileState>(
      'should drop stale response when a newer load finishes first',
      setUp: () {
        final slow = Completer<ApiResult<PublicTeacherProfile>>();
        when(
          () => repo.getPublicProfile(teacher1Id),
        ).thenAnswer((_) => slow.future);
        when(
          () => repo.getPublicProfile('other'),
        ).thenAnswer((_) async => const Result.success(_other));
        // Response cũ về sau cùng
        Future<void>.delayed(
          const Duration(milliseconds: 20),
          () => slow.complete(Result.success(_profile)),
        );
      },
      build: () => InstructorProfileCubit(repo),
      act: (c) async {
        unawaited(c.load(teacher1Id));
        await c.load('other');
      },
      wait: const Duration(milliseconds: 50),
      expect: () => [
        const InstructorProfileState(status: InstructorProfileStatus.loading),
        const InstructorProfileState(
          status: InstructorProfileStatus.success,
          profile: _other,
        ),
      ],
    );
  });
}
