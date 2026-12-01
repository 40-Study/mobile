import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:study/features/student/data/discussions/discussions_api_client.dart';
import 'package:study/features/student/data/discussions/discussions_repository.dart';

/// Diễn đàn + hỏi đáp theo bài (C1)
@module
abstract class DiscussionsModule {
  @factoryMethod
  DiscussionsApiClient provideDiscussionsApiClient(Dio dio) =>
      DiscussionsApiClient(dio);

  @lazySingleton
  DiscussionsRepository provideDiscussionsRepository(
    DiscussionsApiClient api,
  ) => DiscussionsRepositoryImpl(api);
}
