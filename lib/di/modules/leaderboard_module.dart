import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:study/features/student/bloc/leaderboard/leaderboard_cubit.dart';
import 'package:study/features/student/data/leaderboard/leaderboard_repository.dart';

@module
abstract class LeaderboardModule {
  @lazySingleton
  LeaderboardRepository provideLeaderboardRepository(Dio dio) =>
      LeaderboardRepository(dio);

  @factoryMethod
  LeaderboardCubit provideLeaderboardCubit(LeaderboardRepository repository) =>
      LeaderboardCubit(repository);
}
