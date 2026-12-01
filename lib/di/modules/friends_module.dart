import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:study/core/realtime/realtime_client.dart';
import 'package:study/features/student/data/friends/friends_api_client.dart';
import 'package:study/features/student/data/friends/friends_realtime.dart';
import 'package:study/features/student/data/friends/friends_repository.dart';

/// Bạn bè học sinh (B1–B5)
@module
abstract class FriendsModule {
  @factoryMethod
  FriendsApiClient provideFriendsApiClient(Dio dio) => FriendsApiClient(dio);

  @lazySingleton
  FriendsRepository provideFriendsRepository(FriendsApiClient api) =>
      FriendsRepositoryImpl(api);

  // Chỉ lắng nghe RealtimeClient dùng chung, không giữ state
  @lazySingleton
  FriendsRealtime provideFriendsRealtime(RealtimeClient client) =>
      FriendsRealtime(client);
}
