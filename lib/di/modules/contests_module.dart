import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/data/auth_storage.dart';
import 'package:study/features/student/bloc/contests/contest_certificate_cubit.dart';
import 'package:study/features/student/bloc/contests/contest_detail_cubit.dart';
import 'package:study/features/student/bloc/contests/contest_leaderboard_cubit.dart';
import 'package:study/features/student/bloc/contests/contest_list_cubit.dart';
import 'package:study/features/student/bloc/contests/contest_play_cubit.dart';
import 'package:study/features/student/bloc/contests/contest_result_cubit.dart';
import 'package:study/features/student/data/contests/contest_api_client.dart';
import 'package:study/features/student/data/contests/contest_draft_storage.dart';
import 'package:study/features/student/data/contests/contest_repository.dart';
import 'package:study/features/student/data/contests/contest_repository_impl.dart';

/// Cuộc thi phía học sinh (C3)
@module
abstract class ContestsModule {
  @factoryMethod
  ContestApiClient provideContestApiClient(Dio dio) => ContestApiClient(dio);

  // Nháp theo userId hiện tại → tài khoản khác không đọc được
  @lazySingleton
  ContestDraftStorage provideContestDraftStorage(AuthStorage auth) =>
      ContestDraftStorage(
        // SharedPreferences đăng ký async thủ công ở di_initializer
        diContainer.get<SharedPreferences>(),
        userId: () async => (await auth.getUser())?.id,
      );

  @lazySingleton
  ContestRepository provideContestRepository(
    ContestApiClient api,
    ContestDraftStorage drafts,
  ) => ContestRepositoryImpl(api, drafts);

  @factoryMethod
  ContestListCubit provideContestListCubit(ContestRepository repo) =>
      ContestListCubit(repo);

  @factoryMethod
  ContestDetailCubit provideContestDetailCubit(ContestRepository repo) =>
      ContestDetailCubit(repo);

  @factoryMethod
  ContestPlayCubit provideContestPlayCubit(ContestRepository repo) =>
      ContestPlayCubit(repo);

  @factoryMethod
  ContestResultCubit provideContestResultCubit(ContestRepository repo) =>
      ContestResultCubit(repo);

  @factoryMethod
  ContestLeaderboardCubit provideContestLeaderboardCubit(
    ContestRepository repo,
  ) => ContestLeaderboardCubit(repo);

  @factoryMethod
  ContestCertificateCubit provideContestCertificateCubit(
    ContestRepository repo,
  ) => ContestCertificateCubit(repo);
}
