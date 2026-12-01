import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:study/features/student/data/groups/groups_api_client.dart';
import 'package:study/features/student/data/groups/groups_repository.dart';

/// Nhóm học tập học sinh (G1–G4)
@module
abstract class GroupsModule {
  @factoryMethod
  GroupsApiClient provideGroupsApiClient(Dio dio) => GroupsApiClient(dio);

  @lazySingleton
  GroupsRepository provideGroupsRepository(GroupsApiClient api) =>
      GroupsRepositoryImpl(api);
}
