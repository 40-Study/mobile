import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/course/repository/course_repository.dart';
import 'package:study/features/student/bloc/course_intake/course_intake_cubit.dart';
import 'package:study/features/student/bloc/course_intake/course_intake_state.dart';

class _Repo extends Mock implements CourseRepository {}

const _cid = 'course-1';

void main() {
  group('CourseIntakeCubit', () {
    late _Repo repo;

    setUp(() {
      repo = _Repo();
    });

    CourseIntakeCubit build() => CourseIntakeCubit(repo, courseId: _cid);

    void openSeat(ApiResult<bool> result) =>
        when(() => repo.hasOpenClassSeat(_cid)).thenAnswer((_) async => result);
    void status(ApiResult<bool> result) => when(
      () => repo.getIntakeSubscription(_cid),
    ).thenAnswer((_) async => result);
    void setTo(bool target, ApiResult<bool> result) => when(
      () => repo.setIntakeSubscription(_cid, subscribed: target),
    ).thenAnswer((_) async => result);

    test('initial state should be initial and not visible', () {
      final cubit = build();
      expect(cubit.state.status, CourseIntakeStatus.initial);
      expect(cubit.state.isVisible, isFalse);
      cubit.close();
    });

    blocTest<CourseIntakeCubit, CourseIntakeState>(
      'load should hide when a class still has seats',
      build: () {
        openSeat(const Result.success(true));
        return build();
      },
      act: (c) => c.load(),
      expect: () => const [
        CourseIntakeState(status: CourseIntakeStatus.loading),
        CourseIntakeState(status: CourseIntakeStatus.hidden),
      ],
      verify: (_) => verifyNever(() => repo.getIntakeSubscription(any())),
    );

    blocTest<CourseIntakeCubit, CourseIntakeState>(
      'load should read subscription when no open class',
      build: () {
        openSeat(const Result.success(false));
        status(const Result.success(true));
        return build();
      },
      act: (c) => c.load(),
      expect: () => const [
        CourseIntakeState(status: CourseIntakeStatus.loading),
        CourseIntakeState(
          status: CourseIntakeStatus.loading,
          noOpenClass: true,
        ),
        CourseIntakeState(
          status: CourseIntakeStatus.success,
          noOpenClass: true,
          subscribed: true,
        ),
      ],
    );

    blocTest<CourseIntakeCubit, CourseIntakeState>(
      'load with knownNoOpenClass should skip open-classes',
      build: () {
        status(const Result.success(false));
        return build();
      },
      act: (c) => c.load(knownNoOpenClass: true),
      expect: () => const [
        CourseIntakeState(
          status: CourseIntakeStatus.loading,
          noOpenClass: true,
        ),
        CourseIntakeState(
          status: CourseIntakeStatus.success,
          noOpenClass: true,
        ),
      ],
      verify: (_) => verifyNever(() => repo.hasOpenClassSeat(any())),
    );

    blocTest<CourseIntakeCubit, CourseIntakeState>(
      'load should hide on 404 unpublished course',
      build: () {
        openSeat(const Result.failure(ServerFailure(statusCode: 404)));
        return build();
      },
      act: (c) => c.load(),
      expect: () => const [
        CourseIntakeState(status: CourseIntakeStatus.loading),
        CourseIntakeState(
          status: CourseIntakeStatus.hidden,
          loadFailure: ServerFailure(statusCode: 404),
        ),
      ],
    );

    blocTest<CourseIntakeCubit, CourseIntakeState>(
      'load should not assume no open class when open-classes fails',
      build: () {
        openSeat(const Result.failure(ServerFailure(statusCode: 500)));
        return build();
      },
      act: (c) => c.load(),
      expect: () => const [
        CourseIntakeState(status: CourseIntakeStatus.loading),
        CourseIntakeState(
          status: CourseIntakeStatus.unknown,
          loadFailure: ServerFailure(statusCode: 500),
        ),
      ],
      verify: (c) {
        expect(c.state.noOpenClass, isFalse);
        expect(c.state.isVisible, isFalse);
        verifyNever(() => repo.getIntakeSubscription(any()));
      },
    );

    blocTest<CourseIntakeCubit, CourseIntakeState>(
      'load should be ignored while toggle is updating',
      build: build,
      seed: () => const CourseIntakeState(
        status: CourseIntakeStatus.updating,
        noOpenClass: true,
      ),
      act: (c) => c.load(),
      expect: () => const <CourseIntakeState>[],
      verify: (_) => verifyNever(() => repo.hasOpenClassSeat(any())),
    );

    blocTest<CourseIntakeCubit, CourseIntakeState>(
      'load should keep failure for other errors',
      build: () {
        openSeat(const Result.success(false));
        status(const Result.failure(NetworkFailure()));
        return build();
      },
      act: (c) => c.load(),
      expect: () => const [
        CourseIntakeState(status: CourseIntakeStatus.loading),
        CourseIntakeState(
          status: CourseIntakeStatus.loading,
          noOpenClass: true,
        ),
        CourseIntakeState(
          status: CourseIntakeStatus.failure,
          noOpenClass: true,
          loadFailure: NetworkFailure(),
        ),
      ],
    );

    blocTest<CourseIntakeCubit, CourseIntakeState>(
      'toggle should be optimistic then confirm server value',
      build: () {
        setTo(true, const Result.success(true));
        return build();
      },
      seed: () => const CourseIntakeState(status: CourseIntakeStatus.success),
      act: (c) => c.toggle(),
      expect: () => const [
        CourseIntakeState(
          status: CourseIntakeStatus.updating,
          subscribed: true,
        ),
        CourseIntakeState(
          status: CourseIntakeStatus.success,
          subscribed: true,
          updateRevision: 1,
        ),
      ],
    );

    blocTest<CourseIntakeCubit, CourseIntakeState>(
      'toggle should call server once when tapped twice',
      build: () {
        final completer = Completer<ApiResult<bool>>();
        when(
          () => repo.setIntakeSubscription(_cid, subscribed: false),
        ).thenAnswer((_) => completer.future);
        return build();
      },
      seed: () => const CourseIntakeState(
        status: CourseIntakeStatus.success,
        subscribed: true,
      ),
      act: (c) => c
        ..toggle()
        ..toggle(),
      verify: (_) => verify(
        () => repo.setIntakeSubscription(_cid, subscribed: false),
      ).called(1),
    );

    blocTest<CourseIntakeCubit, CourseIntakeState>(
      'toggle should rollback and keep failure on generic error',
      build: () {
        setTo(true, const Result.failure(ServerFailure(statusCode: 500)));
        return build();
      },
      seed: () => const CourseIntakeState(status: CourseIntakeStatus.success),
      act: (c) => c.toggle(),
      skip: 1,
      expect: () => const [
        CourseIntakeState(
          status: CourseIntakeStatus.success,
          updateFailure: ServerFailure(statusCode: 500),
          updateRevision: 1,
        ),
      ],
    );

    for (final failure in const [
      ServerFailure(statusCode: 409, code: 'COURSE_HAS_OPEN_CLASS'),
      ServerFailure(statusCode: 409, code: 'ALREADY_ENROLLED'),
      ServerFailure(statusCode: 400, code: 'COURSE_NOT_COHORT'),
      ServerFailure(statusCode: 404),
    ]) {
      blocTest<CourseIntakeCubit, CourseIntakeState>(
        'toggle should hide toggle on ${failure.code ?? failure.statusCode}',
        build: () {
          setTo(true, Result.failure(failure));
          return build();
        },
        seed: () => const CourseIntakeState(
          status: CourseIntakeStatus.success,
          noOpenClass: true,
        ),
        act: (c) => c.toggle(),
        skip: 1,
        expect: () => [
          CourseIntakeState(
            status: CourseIntakeStatus.hidden,
            updateFailure: failure,
            updateRevision: 1,
          ),
        ],
      );
    }

    blocTest<CourseIntakeCubit, CourseIntakeState>(
      'toggle should ignore when state is not success',
      build: build,
      seed: () => const CourseIntakeState(status: CourseIntakeStatus.loading),
      act: (c) => c.toggle(),
      expect: () => const <CourseIntakeState>[],
      verify: (_) => verifyNever(
        () => repo.setIntakeSubscription(
          any(),
          subscribed: any(named: 'subscribed'),
        ),
      ),
    );
  });
}
