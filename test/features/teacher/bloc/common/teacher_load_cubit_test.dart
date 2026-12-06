import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/common/teacher_load_cubit.dart';

abstract class _Loader {
  Future<ApiResult<List<String>>> call();
}

class _MockLoader extends Mock implements _Loader {}

void main() {
  late _MockLoader loader;

  setUp(() => loader = _MockLoader());

  const failure = ServerFailure(code: 'CLASS_ARCHIVED', statusCode: 409);

  group('TeacherLoadCubit', () {
    test('should start in initial loading state', () {
      final cubit = TeacherLoadCubit<List<String>>(loader.call);
      addTearDown(cubit.close);
      expect(cubit.state, const TeacherLoadState<List<String>>());
      expect(cubit.state.isLoading, isTrue);
    });

    blocTest<TeacherLoadCubit<List<String>>, TeacherLoadState<List<String>>>(
      'should emit loading then success',
      setUp: () => when(
        () => loader(),
      ).thenAnswer((_) async => const Result.success(['a'])),
      build: () => TeacherLoadCubit<List<String>>(loader.call),
      act: (cubit) => cubit.load(),
      expect: () => const [
        TeacherLoadState<List<String>>(status: TeacherLoadStatus.loading),
        TeacherLoadState<List<String>>(
          status: TeacherLoadStatus.success,
          data: ['a'],
          hasData: true,
        ),
      ],
    );

    blocTest<TeacherLoadCubit<List<String>>, TeacherLoadState<List<String>>>(
      'should emit loading then failure',
      setUp: () => when(
        () => loader(),
      ).thenAnswer((_) async => const Result.failure(failure)),
      build: () => TeacherLoadCubit<List<String>>(loader.call),
      act: (cubit) => cubit.load(),
      expect: () => const [
        TeacherLoadState<List<String>>(status: TeacherLoadStatus.loading),
        TeacherLoadState<List<String>>(
          status: TeacherLoadStatus.failure,
          failure: failure,
        ),
      ],
    );

    blocTest<TeacherLoadCubit<List<String>>, TeacherLoadState<List<String>>>(
      'should keep data while refreshing',
      setUp: () => when(
        () => loader(),
      ).thenAnswer((_) async => const Result.success(['b'])),
      build: () => TeacherLoadCubit<List<String>>(loader.call),
      seed: () => const TeacherLoadState<List<String>>(
        status: TeacherLoadStatus.success,
        data: ['a'],
        hasData: true,
      ),
      act: (cubit) => cubit.refresh(),
      expect: () => const [
        TeacherLoadState<List<String>>(
          status: TeacherLoadStatus.loading,
          data: ['a'],
          hasData: true,
        ),
        TeacherLoadState<List<String>>(
          status: TeacherLoadStatus.success,
          data: ['b'],
          hasData: true,
        ),
      ],
      verify: (cubit) => expect(cubit.state.isRefreshing, isFalse),
    );

    blocTest<TeacherLoadCubit<List<String>>, TeacherLoadState<List<String>>>(
      'should keep old data when refresh fails',
      setUp: () => when(
        () => loader(),
      ).thenAnswer((_) async => const Result.failure(failure)),
      build: () => TeacherLoadCubit<List<String>>(loader.call),
      seed: () => const TeacherLoadState<List<String>>(
        status: TeacherLoadStatus.success,
        data: ['a'],
        hasData: true,
      ),
      act: (cubit) => cubit.refresh(),
      skip: 1,
      expect: () => const [
        TeacherLoadState<List<String>>(
          status: TeacherLoadStatus.failure,
          data: ['a'],
          hasData: true,
          failure: failure,
        ),
      ],
    );

    blocTest<TeacherLoadCubit<List<String>>, TeacherLoadState<List<String>>>(
      'should clear data on load',
      setUp: () => when(
        () => loader(),
      ).thenAnswer((_) async => const Result.success(['b'])),
      build: () => TeacherLoadCubit<List<String>>(loader.call),
      seed: () => const TeacherLoadState<List<String>>(
        status: TeacherLoadStatus.success,
        data: ['a'],
        hasData: true,
      ),
      act: (cubit) => cubit.load(),
      expect: () => const [
        TeacherLoadState<List<String>>(status: TeacherLoadStatus.loading),
        TeacherLoadState<List<String>>(
          status: TeacherLoadStatus.success,
          data: ['b'],
          hasData: true,
        ),
      ],
    );

    test('should drop stale response when loads overlap', () async {
      final first = Completer<ApiResult<List<String>>>();
      final second = Completer<ApiResult<List<String>>>();
      final calls = [first, second];
      when(() => loader()).thenAnswer((_) => calls.removeAt(0).future);
      final cubit = TeacherLoadCubit<List<String>>(loader.call);
      addTearDown(cubit.close);

      final firstLoad = cubit.load();
      final secondLoad = cubit.refresh();
      second.complete(const Result.success(['new']));
      await secondLoad;
      first.complete(const Result.success(['old']));
      await firstLoad;

      expect(cubit.state.data, ['new']);
      expect(cubit.state.status, TeacherLoadStatus.success);
    });

    test('should ignore response after close', () async {
      final pending = Completer<ApiResult<List<String>>>();
      when(() => loader()).thenAnswer((_) => pending.future);
      final cubit = TeacherLoadCubit<List<String>>(loader.call);
      final load = cubit.load();
      await cubit.close();
      pending.complete(const Result.success(['late']));
      await expectLater(load, completes);
    });
  });
}
