@Timeout(Duration(seconds: 60))
library;

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/student/bloc/achievement/achievement_bloc.dart';
import 'package:study/features/student/bloc/achievement/achievement_event.dart';
import 'package:study/features/student/bloc/achievement/achievement_state.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/features/student/repository/student_repository.dart';

class _Auth extends Mock implements AuthRepository {}

class _Student extends Mock implements StudentRepository {}

void main() {
  group('AchievementBloc', () {
    late _Auth auth;
    late _Student repository;
    setUp(() {
      auth = _Auth();
      repository = _Student();
      when(auth.getSavedUser).thenAnswer((_) async => null);
      when(
        repository.getStats,
      ).thenAnswer((_) async => const Result.success(StudentStatsModel()));
      when(
        repository.getBadges,
      ).thenAnswer((_) async => const Result.success([]));
      when(
        repository.getCertificates,
      ).thenAnswer((_) async => const Result.success([]));
    });
    blocTest<AchievementBloc, AchievementState>(
      'should surface stats failure without loading contributions',
      setUp: () => when(
        repository.getStats,
      ).thenAnswer((_) async => const Result.failure(NetworkFailure())),
      build: () => AchievementBloc(repository, auth),
      act: (bloc) => bloc.add(const AchievementStarted()),
      expect: () => [isA<AchievementInProgress>(), isA<AchievementFailure>()],
      verify: (_) {
        verify(repository.getStats).called(1);
        verify(repository.getBadges).called(1);
        verify(repository.getCertificates).called(1);
        verifyNever(() => repository.getContributions(any()));
      },
    );
    blocTest<AchievementBloc, AchievementState>(
      'should switch tabs without refetching achievements',
      build: () => AchievementBloc(repository, auth),
      seed: () => const AchievementSuccess(
        stats: StudentStatsModel(),
        badges: [
          BadgeModel(id: 'earned', name: 'Earned', isEarned: true),
          BadgeModel(id: 'locked', name: 'Locked'),
        ],
      ),
      act: (bloc) =>
          bloc.add(const AchievementTabChanged(AchievementTab.certificates)),
      expect: () => [
        isA<AchievementSuccess>()
            .having((s) => s.selectedTab, 'tab', AchievementTab.certificates)
            .having((s) => s.earnedBadges.map((b) => b.id), 'earned', [
              'earned',
            ])
            .having((s) => s.lockedBadges.map((b) => b.id), 'locked', [
              'locked',
            ]),
      ],
      verify: (_) => verifyNever(repository.getBadges),
    );
    test(
      'should expose badge API failure instead of showing an empty collection',
      () async {
        when(
          repository.getBadges,
        ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
        final bloc = AchievementBloc(repository, auth);
        addTearDown(bloc.close);
        final done = bloc.stream.firstWhere(
          (s) => s is AchievementSuccess || s is AchievementFailure,
        );
        bloc.add(const AchievementStarted());
        // Lỗi riêng phần huy hiệu: các phần khác vẫn hiển thị, không giả rỗng
        expect(
          await done,
          isA<AchievementSuccess>()
              .having((s) => s.badgesFailure, 'badgesFailure', isNotNull)
              .having((s) => s.stats, 'stats', const StudentStatsModel()),
        );
      },
    );
  });
}
