import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/instructor/instructor_profile_cubit.dart';
import 'package:study/features/student/data/models/public_teacher_profile.dart';
import 'package:study/features/student/repository/teacher_profile_repository.dart';

class _Repository extends Mock implements TeacherProfileRepository {}

void main() {
  group('InstructorProfileCubit', () {
    late _Repository repository;
    late Completer<ApiResult<PublicTeacherProfile>> response;
    const first = PublicTeacherProfile(id: 'teacher-a', userName: 'Cô An');
    const second = PublicTeacherProfile(id: 'teacher-b', userName: 'Thầy Bình');

    setUp(() {
      repository = _Repository();
      response = Completer<ApiResult<PublicTeacherProfile>>();
      when(
        () => repository.getPublicProfile('teacher-a'),
      ).thenAnswer((_) => response.future);
    });

    test('should ignore a profile response after close', () async {
      final cubit = InstructorProfileCubit(repository);
      addTearDown(() async {
        if (!cubit.isClosed) await cubit.close();
      });
      final loading = cubit.load('teacher-a');
      expect(cubit.state.status, InstructorProfileStatus.loading);

      await cubit.close();
      response.complete(const Result.success(first));
      await loading;

      expect(cubit.state.status, InstructorProfileStatus.loading);
      expect(cubit.state.profile, isNull);
      verify(() => repository.getPublicProfile('teacher-a')).called(1);
    });

    blocTest<InstructorProfileCubit, InstructorProfileState>(
      'should ignore retry while the profile request is pending',
      build: () => InstructorProfileCubit(repository),
      act: (cubit) async {
        final loading = cubit.load('teacher-a');
        await cubit.retry();
        verify(() => repository.getPublicProfile('teacher-a')).called(1);
        response.complete(const Result.success(first));
        await loading;
      },
      expect: () => [
        const InstructorProfileState(status: InstructorProfileStatus.loading),
        const InstructorProfileState(
          status: InstructorProfileStatus.success,
          profile: first,
        ),
      ],
    );

    blocTest<InstructorProfileCubit, InstructorProfileState>(
      'should clear the previous profile while another instructor loads',
      build: () {
        when(
          () => repository.getPublicProfile('teacher-b'),
        ).thenAnswer((_) => response.future);
        return InstructorProfileCubit(repository);
      },
      seed: () => const InstructorProfileState(
        status: InstructorProfileStatus.success,
        profile: first,
      ),
      act: (cubit) async {
        final loading = cubit.load('teacher-b');
        expect(cubit.state.profile, isNull);
        response.complete(const Result.success(second));
        await loading;
      },
      expect: () => [
        const InstructorProfileState(status: InstructorProfileStatus.loading),
        const InstructorProfileState(
          status: InstructorProfileStatus.success,
          profile: second,
        ),
      ],
      verify: (_) {
        verify(() => repository.getPublicProfile('teacher-b')).called(1);
        verifyNever(() => repository.getPublicProfile('teacher-a'));
      },
    );
  });
}
