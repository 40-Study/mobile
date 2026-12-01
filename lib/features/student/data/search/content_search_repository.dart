import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/features/student/data/search/content_search_api_client.dart';
import 'package:study/features/student/data/search/content_search_models.dart';

/// Tìm bài học/quiz; không cache để luôn theo server.
abstract class ContentSearchRepository {
  /// Keyword rỗng/quá 100 ký tự → `ServerFailure(400, ERR_VALIDATION)` mà không gọi API.
  Future<ApiResult<SearchHitPage<LessonSearchHit>>> searchLessons(
    String keyword, {
    int page = 1,
  });

  Future<ApiResult<SearchHitPage<QuizSearchHit>>> searchQuizzes(
    String keyword, {
    int page = 1,
  });
}

class ContentSearchRepositoryImpl implements ContentSearchRepository {
  ContentSearchRepositoryImpl(this._api);

  final ContentSearchApiClient _api;

  static const invalidKeyword = ServerFailure(
    statusCode: 400,
    code: 'ERR_VALIDATION',
  );

  @override
  Future<ApiResult<SearchHitPage<LessonSearchHit>>> searchLessons(
    String keyword, {
    int page = 1,
  }) => _run(
    keyword,
    (kw) => _api.searchLessons(
      keyword: kw,
      page: page,
      pageSize: contentSearchPageSize,
    ),
    LessonSearchHit.tryParse,
  );

  @override
  Future<ApiResult<SearchHitPage<QuizSearchHit>>> searchQuizzes(
    String keyword, {
    int page = 1,
  }) => _run(
    keyword,
    (kw) => _api.searchQuizzes(
      keyword: kw,
      page: page,
      pageSize: contentSearchPageSize,
    ),
    QuizSearchHit.tryParse,
  );

  Future<ApiResult<SearchHitPage<T>>> _run<T>(
    String keyword,
    Future<HttpResponse<dynamic>> Function(String keyword) call,
    T? Function(Object?) parseItem,
  ) async {
    final kw = keyword.trim();
    // Chặn trước để không tốn request chắc chắn 400
    if (kw.isEmpty || kw.runes.length > searchKeywordMaxLength) {
      return const Result.failure(invalidKeyword);
    }
    try {
      final res = await call(kw);
      final body = res.data;
      final page = SearchHitPage.tryParse<T>(
        body is Map ? body['data'] : null,
        parseItem,
      );
      if (page == null) {
        return const Result.failure(UnknownFailure('Invalid search page'));
      }
      return Result.success(page);
    } on DioException catch (e) {
      // AuthInterceptor có thể đã gắn Failure vào error
      final mapped = e.error;
      return Result.failure(mapped is Failure ? mapped : DioErrorMapper.map(e));
    } catch (e) {
      return const Result.failure(UnknownFailure());
    }
  }
}
