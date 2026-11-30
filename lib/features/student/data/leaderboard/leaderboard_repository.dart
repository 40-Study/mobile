import 'package:dio/dio.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/features/student/data/leaderboard/leaderboard_models.dart';

class LeaderboardRepository {
  LeaderboardRepository(this._dio);

  final Dio _dio;

  Future<ApiResult<LeaderboardBoard>> getBoard({
    required LeaderboardPeriod period,
    String classId = '',
  }) => _request(
    '/api/leaderboard',
    {
      'period': period.query,
      'limit': 100,
      if (classId.isNotEmpty) 'class_id': classId,
    },
    (data) {
      if (data is! Map<String, dynamic> ||
          data['entries'] is! List ||
          data['total'] is! int) {
        throw const FormatException();
      }
      final entries = (data['entries'] as List<dynamic>)
          .map(LeaderboardEntry.tryParse)
          .whereType<LeaderboardEntry>()
          .toList();
      return LeaderboardBoard(entries: entries, total: data['total'] as int);
    },
  );

  Future<ApiResult<List<LeaderboardClass>>> getClasses() =>
      _request('/api/leaderboard/classes', const {}, (data) {
        if (data is! List) throw const FormatException();
        final classes = data
            .map(LeaderboardClass.tryParse)
            .whereType<LeaderboardClass>();
        return List.unmodifiable(
          {for (final item in classes) item.id: item}.values,
        );
      });

  Future<ApiResult<LeaderboardEntry?>> getMyRank(LeaderboardPeriod period) =>
      _request('/api/leaderboard/me', {'period': period.query}, (data) {
        if (data is! Map<String, dynamic> || !data.containsKey('entry')) {
          throw const FormatException();
        }
        if (data['entry'] == null) return null;
        final entry = LeaderboardEntry.tryParse(data['entry']);
        if (entry == null) throw const FormatException();
        return entry;
      });

  Future<ApiResult<T>> _request<T>(
    String path,
    Map<String, dynamic> query,
    T Function(Object?) parse,
  ) async {
    try {
      final response = await _dio.get<dynamic>(path, queryParameters: query);
      final body = response.data;
      if (body is! Map<String, dynamic> || !body.containsKey('data')) {
        return const Result.failure(UnknownFailure());
      }
      return Result.success(parse(body['data']));
    } on DioException catch (error) {
      final mapped = error.error;
      return Result.failure(
        mapped is Failure ? mapped : DioErrorMapper.map(error),
      );
    } on FormatException {
      return const Result.failure(UnknownFailure());
    } on TypeError {
      return const Result.failure(UnknownFailure());
    }
  }
}
