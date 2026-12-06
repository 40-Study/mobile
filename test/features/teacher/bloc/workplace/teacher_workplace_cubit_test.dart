import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/teacher/bloc/workplace/teacher_workplace_cubit.dart';
import 'package:study/features/teacher/repository/teacher_workplace_repository.dart';
import 'package:study/features/teacher/repository/teacher_workplace_repository_preview.dart';

class _Repository extends Mock implements TeacherWorkplaceRepository {}

const _first = OrganizationModel(id: 'first', name: 'First');
const _second = OrganizationModel(id: 'second', name: 'Second');
const _scope = TeacherWorkplaceScope(
  savedOrg: _first,
  organizations: [_first, _second],
);
const _ready = TeacherWorkplaceState(
  initialized: true,
  scopeLoaded: true,
  activeOrg: _first,
  organizations: [_first, _second],
);

void main() {
  late _Repository repository;

  setUpAll(() => registerFallbackValue(const AuthResponse()));
  setUp(() => repository = _Repository());

  group('TeacherWorkplaceCubit', () {
    blocTest<TeacherWorkplaceCubit, TeacherWorkplaceState>(
      'initialize keeps scope and marks it loaded',
      setUp: () => when(
        () => repository.loadScope(),
      ).thenAnswer((_) async => const Result.success(_scope)),
      build: () => TeacherWorkplaceCubit(repository),
      act: (cubit) => cubit.initialize(),
      expect: () => const [_ready],
    );

    blocTest<TeacherWorkplaceCubit, TeacherWorkplaceState>(
      'initialize failure never falls back to personal data',
      setUp: () => when(
        () => repository.loadScope(),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure())),
      build: () => TeacherWorkplaceCubit(repository),
      act: (cubit) => cubit.initialize(),
      expect: () => const [
        TeacherWorkplaceState(initialized: true, failure: NetworkFailure()),
      ],
    );

    blocTest<TeacherWorkplaceCubit, TeacherWorkplaceState>(
      'select is a no-op for the active workplace or before initialize',
      build: () => TeacherWorkplaceCubit(repository),
      seed: () => _ready,
      act: (cubit) async {
        expect(await cubit.select(_first), isNull);
      },
      expect: () => const <TeacherWorkplaceState>[],
      verify: (_) => verifyNever(() => repository.requestSession(any())),
    );

    blocTest<TeacherWorkplaceCubit, TeacherWorkplaceState>(
      'select rejects an organization outside memberships without state change',
      build: () => TeacherWorkplaceCubit(repository),
      seed: () => _ready,
      act: (cubit) async {
        final failure = await cubit.select(
          const OrganizationModel(id: 'x', name: 'X'),
        );
        expect(
          failure,
          const ServerFailure(code: 'teacher.workplaceUnavailable'),
        );
      },
      expect: () => const <TeacherWorkplaceState>[],
    );

    blocTest<TeacherWorkplaceCubit, TeacherWorkplaceState>(
      'select personal rotates session, saves it, then bumps revision',
      setUp: () {
        when(() => repository.requestSession(null)).thenAnswer(
          (_) async => const Result.success(
            AuthResponse(accessToken: 'a', refreshToken: 'r'),
          ),
        );
        when(
          () => repository.saveSession(any()),
        ).thenAnswer((_) async => const Result.success(null));
      },
      build: () => TeacherWorkplaceCubit(repository),
      seed: () => _ready,
      act: (cubit) => cubit.select(null),
      expect: () => [
        _ready.copyWith(busy: true),
        _ready.copyWith(activeOrg: () => null, revision: 1),
      ],
    );

    blocTest<TeacherWorkplaceCubit, TeacherWorkplaceState>(
      'save failure keeps previous scope and reports the failure',
      setUp: () {
        when(() => repository.requestSession(_second)).thenAnswer(
          (_) async => const Result.success(
            AuthResponse(accessToken: 'a', refreshToken: 'r'),
          ),
        );
        when(
          () => repository.saveSession(any()),
        ).thenAnswer((_) async => const Result.failure(CacheFailure()));
      },
      build: () => TeacherWorkplaceCubit(repository),
      seed: () => _ready,
      act: (cubit) async {
        expect(await cubit.select(_second), const CacheFailure());
      },
      expect: () => [
        _ready.copyWith(busy: true),
        _ready.copyWith(failure: () => const CacheFailure()),
      ],
    );

    test('preview repository only exposes the personal workspace', () async {
      final cubit = TeacherWorkplaceCubit(
        const TeacherWorkplacePreviewRepository(),
      );
      addTearDown(cubit.close);
      await cubit.initialize();
      expect(
        cubit.state,
        const TeacherWorkplaceState(initialized: true, scopeLoaded: true),
      );
      expect(await cubit.select(null), isNull);
      expect(cubit.state.revision, 0);
    });
  });
}
