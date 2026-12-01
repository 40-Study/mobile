import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/contests/contest_detail_cubit.dart';
import 'package:study/features/student/bloc/contests/contest_leaderboard_cubit.dart';
import 'package:study/features/student/bloc/public_profile/public_profile_cubit.dart';
import 'package:study/features/student/data/contests/contest_models.dart';
import 'package:study/features/student/data/public_profile/public_profile_models.dart';
import 'package:study/features/student/data/public_profile/public_profile_repository.dart';
import 'package:study/features/student/presentation/contests/open_contests.dart';
import 'package:study/features/student/presentation/contests/student_contest_leaderboard_screen.dart';
import 'package:study/features/student/presentation/public_profile/public_profile_screen.dart';

import '../../bloc/contests/fake_contest_repository.dart';
import '../../fixtures/contest_fixture.dart';
import '../../public_profile/fixtures.dart';

class _ProfileRepository extends Mock implements PublicProfileRepository {}

const _nilId = '00000000-0000-0000-0000-000000000000';
const _otherId = '22222222-2222-2222-2222-222222222222';

Widget _app(Widget home) => MaterialApp(
  locale: const Locale('vi'),
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: home,
);

Map<String, dynamic> _row(int rank, String name, Object? userId) => {
  'rank': rank,
  'user_id': userId,
  'user_name': name,
  'score': 10,
  'total_points': 30,
  'percentage': 33.3,
  'time_spent_seconds': 60,
  'is_me': false,
};

void main() {
  group('ContestLeaderboardEntry', () {
    test('should read user_id and treat null or nil UUID as anonymous', () {
      final visible = ContestLeaderboardEntry.tryParse(_row(1, 'A', _otherId))!;
      final hidden = ContestLeaderboardEntry.tryParse(_row(2, 'B', null))!;
      final nil = ContestLeaderboardEntry.tryParse(_row(3, 'C', _nilId))!;
      expect(visible.userId, _otherId);
      expect(hidden.userId, isNull);
      expect(nil.userId, isNull);
    });
  });

  group('ContestDetailCubit', () {
    test('should load by id and keep detail when refreshing by id', () async {
      final repo = FakeContestRepository()
        ..detailResult = Result.success(
          ContestDetail.tryParse(contestDetailJson())!,
        );
      final cubit = ContestDetailCubit(repo);
      addTearDown(cubit.close);
      await cubit.load(contestId);
      expect(repo.detailKeys, [contestId]);
      final states = <ContestDetailState>[];
      final sub = cubit.stream.listen(states.add);
      await cubit.refresh();
      await sub.cancel();
      expect(repo.detailKeys, [contestId, contestId]);
      // Loading khi refresh vẫn giữ detail cũ (khớp theo id)
      expect(states.first.status, ContestDetailStatus.loading);
      expect(states.first.detail, isNotNull);
    });
  });

  group('Contest backend sync screens', () {
    late FakeContestRepository repo;
    late _ProfileRepository profileRepo;

    setUp(() {
      repo = FakeContestRepository();
      profileRepo = _ProfileRepository();
      GetIt.instance
        ..registerFactory(() => ContestDetailCubit(repo))
        ..registerFactory(() => PublicProfileCubit(profileRepo));
    });
    tearDown(() => GetIt.instance.reset());

    testWidgets('should open contest detail by UUID', (tester) async {
      repo.detailResult = Result.success(
        ContestDetail.tryParse(contestDetailJson())!,
      );
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => openContest(context, ' $contestId '),
              child: const Text('go'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      expect(repo.detailKeys, [contestId]);
      expect(
        find.text(ContestDetail.tryParse(contestDetailJson())!.summary.title),
        findsOneWidget,
      );
    });

    testWidgets('should open public profile from row with user_id only', (
      tester,
    ) async {
      when(() => profileRepo.getProfile(_otherId)).thenAnswer(
        (_) async =>
            Result.success(StudentPublicProfile.tryParse(publicProfileJson())!),
      );
      repo.leaderboardValue = Result.success(
        ContestLeaderboardPage(
          page: ContestPage.tryParse(
            pageJson([
              _row(1, 'Người công khai', _otherId),
              _row(2, 'Học viên ẩn danh', null),
            ]),
            ContestLeaderboardEntry.tryParse,
          )!,
          finalized: true,
        ),
      );
      final cubit = ContestLeaderboardCubit(repo);
      addTearDown(cubit.close);
      unawaited(cubit.load(contestId));
      await tester.pumpWidget(
        _app(
          BlocProvider.value(
            value: cubit,
            child: StudentContestLeaderboardScreen(
              contest: ContestSummary.tryParse(contestSummaryJson())!,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final anonymous = tester.widget<ListTile>(
        find.ancestor(
          of: find.text('Học viên ẩn danh'),
          matching: find.byType(ListTile),
        ),
      );
      expect(anonymous.onTap, isNull);

      await tester.tap(find.text('Người công khai'));
      await tester.pumpAndSettle();
      expect(find.byType(PublicProfileScreen), findsOneWidget);
      verify(() => profileRepo.getProfile(_otherId)).called(1);
    });
  });
}
