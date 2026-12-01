import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:study/features/student/data/search/content_search_api_client.dart';
import 'package:study/features/student/data/search/content_search_repository.dart';

/// Tìm bài học/quiz cạnh tìm khoá học (§20c)
@module
abstract class ContentSearchModule {
  @factoryMethod
  ContentSearchApiClient provideContentSearchApiClient(Dio dio) =>
      ContentSearchApiClient(dio);

  @lazySingleton
  ContentSearchRepository provideContentSearchRepository(
    ContentSearchApiClient api,
  ) => ContentSearchRepositoryImpl(api);
}
