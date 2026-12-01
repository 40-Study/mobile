import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/leaderboard/leaderboard_cubit.dart';
import 'package:study/features/student/data/leaderboard/leaderboard_models.dart';
import 'package:study/features/student/data/leaderboard/leaderboard_repository.dart';

class _Repository extends Mock implements LeaderboardRepository {}

void main() {
  group('LeaderboardCubit', () {
    late _Repository repository;
    const mine = LeaderboardEntry(
      rank: 3,
      points: 20,
      displayName: 'Me',
      isMe: true,
      userId: 'me',
    );
    final board = LeaderboardBoard(entries: [mine], total: 1);
    setUp(() {
      repository = _Repository();
      registerFallbackValue(LeaderboardPeriod.weekly);
      when(() => repository.getClasses()).thenAnswer(
        (_) async => const Result.success([LeaderboardClass('c1', 'Class A')]),
      );
      when(
        () => repository.getBoard(
          period: any(named: 'period'),
          classId: any(named: 'classId'),
        ),
      ).thenAnswer((_) async => Result.success(board));
      when(
        () => repository.getMyRank(any()),
      ).thenAnswer((_) async => const Result.success(mine));
    });

    blocTest<LeaderboardCubit, LeaderboardState>(
      'should load global list and my rank',
      build: () => LeaderboardCubit(repository),
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<LeaderboardState>().having(
          (s) => s.status,
          'status',
          LeaderboardStatus.loading,
        ),
        isA<LeaderboardState>().having((s) => s.myEntry, 'mine', mine).having(
          (s) => s.entries,
          'entries',
          [mine],
        ),
      ],
      verify: (_) => verify(
        () => repository.getMyRank(LeaderboardPeriod.weekly),
      ).called(1),
    );

    blocTest<LeaderboardCubit, LeaderboardState>(
      'should keep class errors separate and expose list failure',
      build: () {
        when(
          () => repository.getClasses(),
        ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
        when(
          () => repository.getBoard(
            period: any(named: 'period'),
            classId: any(named: 'classId'),
          ),
        ).thenAnswer(
          (_) async => const Result.failure(ServerFailure(statusCode: 404)),
        );
        return LeaderboardCubit(repository);
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<LeaderboardState>().having(
          (s) => s.status,
          'loading',
          LeaderboardStatus.loading,
        ),
        isA<LeaderboardState>()
            .having((s) => s.status, 'failure', LeaderboardStatus.failure)
            .having(
              (s) => s.classesFailure,
              'classes error',
              isA<NetworkFailure>(),
            )
            .having((s) => s.failure, 'list error', isA<ServerFailure>()),
      ],
    );

    test(
      'should use is_me for class rank and omit global rank request',
      () async {
        final cubit = LeaderboardCubit(repository);
        addTearDown(cubit.close);
        await cubit.load();
        await cubit.selectClass('c1');
        expect(cubit.state.myEntry, mine);
        verify(
          () => repository.getBoard(
            period: LeaderboardPeriod.weekly,
            classId: 'c1',
          ),
        ).called(1);
        verify(() => repository.getMyRank(any())).called(1);
        await cubit.selectPeriod(LeaderboardPeriod.monthly);
        verify(
          () => repository.getBoard(
            period: LeaderboardPeriod.monthly,
            classId: 'c1',
          ),
        ).called(1);
        expect(cubit.state.period, LeaderboardPeriod.monthly);
      },
    );

    test(
      'should discard stale responses after filter changes and close',
      () async {
        final pending = Completer<ApiResult<LeaderboardBoard>>();
        when(
          () => repository.getBoard(
            period: LeaderboardPeriod.weekly,
            classId: '',
          ),
        ).thenAnswer((_) => pending.future);
        final cubit = LeaderboardCubit(repository);
        final old = cubit.load();
        await Future<void>.delayed(Duration.zero);
        await cubit.selectPeriod(LeaderboardPeriod.monthly);
        pending.complete(const Result.failure(NetworkFailure()));
        await old;
        expect(cubit.state.period, LeaderboardPeriod.monthly);
        expect(cubit.state.status, LeaderboardStatus.success);
        final classes = Completer<ApiResult<List<LeaderboardClass>>>();
        when(() => repository.getClasses()).thenAnswer((_) => classes.future);
        final closing = cubit.load();
        await cubit.close();
        classes.complete(const Result.success([]));
        await closing;
      },
    );

    test(
      'should reset a removed class and keep my-rank errors independent',
      () async {
        final cubit = LeaderboardCubit(repository);
        addTearDown(cubit.close);
        await cubit.load();
        await cubit.selectClass('c1');
        when(
          () => repository.getClasses(),
        ).thenAnswer((_) async => const Result.success([]));
        when(
          () => repository.getMyRank(any()),
        ).thenAnswer((_) async => const Result.failure(UnauthorizedFailure()));
        await cubit.load();
        expect(cubit.state.classId, '');
        expect(cubit.state.status, LeaderboardStatus.success);
        expect(cubit.state.myRankFailure, isA<UnauthorizedFailure>());
        expect(cubit.state.entries, [mine]);
      },
    );
  });
}
